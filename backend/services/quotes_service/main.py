"""
خدمة إدارة العروض - نظام إدارة ورش يمن الهجين
تدير عملية إنشاء العروض والتفاوض مع العملاء والتوقيع الإلكتروني
"""

from fastapi import FastAPI, Depends, HTTPException, BackgroundTasks
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPBearer
from sqlalchemy.orm import Session
from typing import List, Optional
import os
from datetime import datetime, timedelta
import uuid
import json

from database import get_db, engine
from models import *
from schemas import *
from crud import *
from auth import verify_token, get_current_user
from email_service import send_quote_email
from whatsapp_service import send_quote_whatsapp
from pdf_generator import generate_quote_pdf
from signature_service import create_signature_request, verify_signature

# إنشاء التطبيق
app = FastAPI(
    title="Quotes Service API",
    description="خدمة إدارة العروض لنظام إدارة ورش يمن الهجين",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# إعداد CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# إعداد المصادقة
security = HTTPBearer()

# ===================================================================
# نقاط النهاية للعروض
# ===================================================================

@app.post("/quotes/", response_model=QuoteResponse)
async def create_quote(
    quote_data: QuoteCreate,
    background_tasks: BackgroundTasks,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """إنشاء عرض سعر جديد من الفحص"""
    
    # التحقق من صلاحيات المستخدم
    if current_user.role.name not in ['sales', 'admin', 'manager']:
        raise HTTPException(status_code=403, detail="غير مخول لإنشاء عروض")
    
    # التحقق من وجود الفحص
    inspection = get_inspection_by_id(db, quote_data.inspection_id)
    if not inspection:
        raise HTTPException(status_code=404, detail="الفحص غير موجود")
    
    # التحقق من حالة الفحص
    if inspection.status != 'transferred_to_sales':
        raise HTTPException(status_code=400, detail="الفحص لم يتم تحويله للمبيعات بعد")
    
    # التحقق من عدم وجود عرض سابق
    existing_quote = get_quote_by_inspection_id(db, quote_data.inspection_id)
    if existing_quote:
        raise HTTPException(status_code=400, detail="يوجد عرض سابق لهذا الفحص")
    
    # إنشاء رقم عرض فريد
    quote_number = f"QUO-{datetime.now().strftime('%Y%m%d')}-{str(uuid.uuid4())[:8].upper()}"
    
    # حساب إجمالي العرض
    subtotal = sum(service.total_price or 0 for service in inspection.services)
    tax_rate = get_system_setting(db, 'tax_rate', 0.15)
    tax_amount = subtotal * tax_rate
    total_amount = subtotal + tax_amount - (quote_data.discount_amount or 0)
    
    # إنشاء العرض
    db_quote = create_quote_record(
        db=db,
        quote_data=quote_data,
        quote_number=quote_number,
        sales_person_id=current_user.id,
        subtotal=subtotal,
        tax_amount=tax_amount,
        total_amount=total_amount
    )
    
    # إنشاء عناصر العرض من خدمات الفحص
    for service in inspection.services:
        create_quote_item(
            db=db,
            quote_id=db_quote.id,
            service_id=service.service_id,
            description=service.service.description,
            quantity=service.quantity,
            unit_price=service.unit_price or service.service.base_price,
            total_price=service.total_price or (service.quantity * service.service.base_price)
        )
    
    # إرسال العرض للعميل في الخلفية
    background_tasks.add_task(send_quote_to_customer, db_quote.id, db)
    
    return db_quote

@app.get("/quotes/", response_model=List[QuoteResponse])
async def get_quotes(
    skip: int = 0,
    limit: int = 100,
    status: Optional[str] = None,
    customer_id: Optional[int] = None,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """الحصول على قائمة العروض"""
    
    filters = {}
    if status:
        filters['status'] = status
    if customer_id:
        filters['customer_id'] = customer_id
    
    # موظفو المبيعات يرون عروضهم فقط
    if current_user.role.name == 'sales':
        filters['sales_person_id'] = current_user.id
    
    quotes = get_quotes_list(db, skip=skip, limit=limit, filters=filters)
    return quotes

@app.get("/quotes/{quote_id}", response_model=QuoteDetailResponse)
async def get_quote(
    quote_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """الحصول على تفاصيل عرض محدد"""
    
    quote = get_quote_by_id(db, quote_id)
    if not quote:
        raise HTTPException(status_code=404, detail="العرض غير موجود")
    
    # التحقق من الصلاحيات
    if (current_user.role.name == 'sales' and 
        quote.sales_person_id != current_user.id):
        raise HTTPException(status_code=403, detail="غير مخول لعرض هذا العرض")
    
    return quote

@app.put("/quotes/{quote_id}", response_model=QuoteResponse)
async def update_quote(
    quote_id: int,
    quote_update: QuoteUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """تحديث عرض موجود"""
    
    quote = get_quote_by_id(db, quote_id)
    if not quote:
        raise HTTPException(status_code=404, detail="العرض غير موجود")
    
    # التحقق من الصلاحيات
    if (current_user.role.name == 'sales' and 
        quote.sales_person_id != current_user.id):
        raise HTTPException(status_code=403, detail="غير مخول لتعديل هذا العرض")
    
    # التحقق من حالة العرض
    if quote.status in ['approved', 'expired']:
        raise HTTPException(status_code=400, detail="لا يمكن تعديل عرض تم اعتماده أو انتهت صلاحيته")
    
    updated_quote = update_quote_record(db, quote_id, quote_update)
    return updated_quote

@app.post("/quotes/{quote_id}/send")
async def send_quote(
    quote_id: int,
    send_options: QuoteSendOptions,
    background_tasks: BackgroundTasks,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """إرسال العرض للعميل عبر البريد الإلكتروني والواتساب"""
    
    quote = get_quote_by_id(db, quote_id)
    if not quote:
        raise HTTPException(status_code=404, detail="العرض غير موجود")
    
    # التحقق من الصلاحيات
    if (current_user.role.name == 'sales' and 
        quote.sales_person_id != current_user.id):
        raise HTTPException(status_code=403, detail="غير مخول لإرسال هذا العرض")
    
    # التحقق من حالة العرض
    if quote.status != 'draft':
        raise HTTPException(status_code=400, detail="يمكن إرسال العروض في حالة المسودة فقط")
    
    # تحديث حالة العرض
    update_quote_status(db, quote_id, 'sent')
    
    # إرسال العرض في الخلفية
    if send_options.send_email:
        background_tasks.add_task(send_quote_email_task, quote_id, db)
    
    if send_options.send_whatsapp:
        background_tasks.add_task(send_quote_whatsapp_task, quote_id, db)
    
    return {"message": "تم إرسال العرض بنجاح"}

@app.post("/quotes/{quote_id}/signature-request")
async def create_signature_request_endpoint(
    quote_id: int,
    signature_request: SignatureRequestCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """إنشاء طلب توقيع إلكتروني للعرض"""
    
    quote = get_quote_by_id(db, quote_id)
    if not quote:
        raise HTTPException(status_code=404, detail="العرض غير موجود")
    
    # التحقق من الصلاحيات
    if (current_user.role.name == 'sales' and 
        quote.sales_person_id != current_user.id):
        raise HTTPException(status_code=403, detail="غير مخول لطلب توقيع هذا العرض")
    
    # التحقق من حالة العرض
    if quote.status != 'sent':
        raise HTTPException(status_code=400, detail="يجب إرسال العرض أولاً")
    
    # إنشاء طلب التوقيع
    signature_request_data = create_signature_request(
        db=db,
        document_type='quote',
        document_id=quote_id,
        signer_id=quote.customer.user_id,
        signer_name=f"{quote.customer.user.first_name} {quote.customer.user.last_name}",
        signer_email=quote.customer.user.email
    )
    
    return signature_request_data

@app.post("/quotes/{quote_id}/sign")
async def sign_quote(
    quote_id: int,
    signature_data: SignatureData,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """توقيع العرض إلكترونياً من قبل العميل"""
    
    quote = get_quote_by_id(db, quote_id)
    if not quote:
        raise HTTPException(status_code=404, detail="العرض غير موجود")
    
    # التحقق من أن المستخدم هو العميل
    if quote.customer.user_id != current_user.id:
        raise HTTPException(status_code=403, detail="غير مخول لتوقيع هذا العرض")
    
    # التحقق من حالة العرض
    if quote.status != 'sent':
        raise HTTPException(status_code=400, detail="العرض غير متاح للتوقيع")
    
    # التحقق من صحة التوقيع
    is_valid = verify_signature(signature_data.signature, signature_data.verification_code)
    if not is_valid:
        raise HTTPException(status_code=400, detail="التوقيع غير صحيح")
    
    # حفظ التوقيع
    save_electronic_signature(
        db=db,
        document_type='quote',
        document_id=quote_id,
        signer_id=current_user.id,
        signature_data=signature_data.signature,
        verification_code=signature_data.verification_code
    )
    
    # تحديث حالة العرض
    update_quote_status(db, quote_id, 'approved')
    quote.signed_at = datetime.now()
    db.commit()
    
    # إنشاء أمر عمل تلقائياً
    work_order = create_work_order_from_quote(db, quote_id)
    
    # إرسال إشعار للمبيعات
    await send_notification(
        user_id=quote.sales_person_id,
        title="تم توقيع العرض",
        message=f"تم توقيع العرض رقم {quote.quote_number} وإنشاء أمر عمل",
        notification_type="quote_signed",
        data={"quote_id": quote_id, "work_order_id": work_order.id}
    )
    
    return {"message": "تم توقيع العرض بنجاح", "work_order_id": work_order.id}

@app.get("/quotes/{quote_id}/pdf")
async def generate_quote_pdf_endpoint(
    quote_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """إنشاء ملف PDF للعرض"""
    
    quote = get_quote_by_id(db, quote_id)
    if not quote:
        raise HTTPException(status_code=404, detail="العرض غير موجود")
    
    # إنشاء PDF
    pdf_path = generate_quote_pdf(quote)
    
    return {"pdf_url": pdf_path}

# ===================================================================
# نقاط النهاية لعناصر العرض
# ===================================================================

@app.post("/quotes/{quote_id}/items")
async def add_quote_item(
    quote_id: int,
    item_data: QuoteItemCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """إضافة عنصر للعرض"""
    
    quote = get_quote_by_id(db, quote_id)
    if not quote:
        raise HTTPException(status_code=404, detail="العرض غير موجود")
    
    # التحقق من الصلاحيات
    if (current_user.role.name == 'sales' and 
        quote.sales_person_id != current_user.id):
        raise HTTPException(status_code=403, detail="غير مخول لتعديل هذا العرض")
    
    # التحقق من حالة العرض
    if quote.status in ['approved', 'expired']:
        raise HTTPException(status_code=400, detail="لا يمكن تعديل عرض تم اعتماده أو انتهت صلاحيته")
    
    quote_item = create_quote_item(db, quote_id, item_data)
    
    # إعادة حساب إجمالي العرض
    recalculate_quote_total(db, quote_id)
    
    return {"message": "تم إضافة العنصر بنجاح", "item": quote_item}

@app.put("/quotes/{quote_id}/items/{item_id}")
async def update_quote_item(
    quote_id: int,
    item_id: int,
    item_update: QuoteItemUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """تحديث عنصر في العرض"""
    
    quote = get_quote_by_id(db, quote_id)
    if not quote:
        raise HTTPException(status_code=404, detail="العرض غير موجود")
    
    # التحقق من الصلاحيات
    if (current_user.role.name == 'sales' and 
        quote.sales_person_id != current_user.id):
        raise HTTPException(status_code=403, detail="غير مخول لتعديل هذا العرض")
    
    updated_item = update_quote_item_record(db, item_id, item_update)
    if not updated_item:
        raise HTTPException(status_code=404, detail="العنصر غير موجود")
    
    # إعادة حساب إجمالي العرض
    recalculate_quote_total(db, quote_id)
    
    return {"message": "تم تحديث العنصر بنجاح", "item": updated_item}

@app.delete("/quotes/{quote_id}/items/{item_id}")
async def delete_quote_item(
    quote_id: int,
    item_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """حذف عنصر من العرض"""
    
    quote = get_quote_by_id(db, quote_id)
    if not quote:
        raise HTTPException(status_code=404, detail="العرض غير موجود")
    
    # التحقق من الصلاحيات
    if (current_user.role.name == 'sales' and 
        quote.sales_person_id != current_user.id):
        raise HTTPException(status_code=403, detail="غير مخول لتعديل هذا العرض")
    
    success = delete_quote_item_record(db, item_id)
    if not success:
        raise HTTPException(status_code=404, detail="العنصر غير موجود")
    
    # إعادة حساب إجمالي العرض
    recalculate_quote_total(db, quote_id)
    
    return {"message": "تم حذف العنصر بنجاح"}

# ===================================================================
# نقاط النهاية للإحصائيات
# ===================================================================

@app.get("/quotes/stats/summary")
async def get_quotes_summary(
    start_date: Optional[str] = None,
    end_date: Optional[str] = None,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """الحصول على ملخص إحصائيات العروض"""
    
    # تحويل التواريخ
    start_dt = datetime.fromisoformat(start_date) if start_date else None
    end_dt = datetime.fromisoformat(end_date) if end_date else None
    
    stats = get_quotes_statistics(db, start_dt, end_dt, current_user)
    return stats

# ===================================================================
# المهام الخلفية
# ===================================================================

async def send_quote_to_customer(quote_id: int, db: Session):
    """إرسال العرض للعميل عبر البريد الإلكتروني والواتساب"""
    try:
        quote = get_quote_by_id(db, quote_id)
        if quote:
            # إرسال بريد إلكتروني
            await send_quote_email(quote)
            
            # إرسال واتساب
            await send_quote_whatsapp(quote)
            
            # تحديث حالة العرض
            update_quote_status(db, quote_id, 'sent')
            
    except Exception as e:
        print(f"خطأ في إرسال العرض: {e}")

async def send_quote_email_task(quote_id: int, db: Session):
    """مهمة إرسال البريد الإلكتروني"""
    try:
        quote = get_quote_by_id(db, quote_id)
        if quote:
            await send_quote_email(quote)
    except Exception as e:
        print(f"خطأ في إرسال البريد الإلكتروني: {e}")

async def send_quote_whatsapp_task(quote_id: int, db: Session):
    """مهمة إرسال الواتساب"""
    try:
        quote = get_quote_by_id(db, quote_id)
        if quote:
            await send_quote_whatsapp(quote)
    except Exception as e:
        print(f"خطأ في إرسال الواتساب: {e}")

# ===================================================================
# معالج الأخطاء
# ===================================================================

@app.exception_handler(HTTPException)
async def http_exception_handler(request, exc):
    return JSONResponse(
        status_code=exc.status_code,
        content={"detail": exc.detail, "status_code": exc.status_code}
    )

@app.exception_handler(Exception)
async def general_exception_handler(request, exc):
    return JSONResponse(
        status_code=500,
        content={"detail": "خطأ داخلي في الخادم", "status_code": 500}
    )

# ===================================================================
# بدء التطبيق
# ===================================================================

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8003)
