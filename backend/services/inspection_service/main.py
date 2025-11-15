"""
خدمة الفحص الأولي - نظام إدارة ورش يمن الهجين
تدير عملية الفحص الأولي للمركبات وتحديد الخدمات المطلوبة
"""

from fastapi import FastAPI, Depends, HTTPException, UploadFile, File, Form
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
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
from file_handler import save_uploaded_file, delete_file
from notifications import send_notification

# إنشاء التطبيق
app = FastAPI(
    title="Inspection Service API",
    description="خدمة الفحص الأولي لنظام إدارة ورش يمن الهجين",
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
# نقاط النهاية للفحص الأولي
# ===================================================================

@app.post("/inspections/", response_model=InspectionResponse)
async def create_inspection(
    inspection: InspectionCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """إنشاء فحص أولي جديد"""
    
    # التحقق من صلاحيات المستخدم
    if current_user.role.name not in ['inspector', 'admin', 'manager']:
        raise HTTPException(status_code=403, detail="غير مخول لإنشاء فحص")
    
    # التحقق من وجود العميل والمركبة
    customer = get_customer_by_id(db, inspection.customer_id)
    if not customer:
        raise HTTPException(status_code=404, detail="العميل غير موجود")
    
    vehicle = get_vehicle_by_id(db, inspection.vehicle_id)
    if not vehicle:
        raise HTTPException(status_code=404, detail="المركبة غير موجودة")
    
    # إنشاء رقم فحص فريد
    inspection_code = f"INS-{datetime.now().strftime('%Y%m%d')}-{str(uuid.uuid4())[:8].upper()}"
    
    # إنشاء الفحص
    db_inspection = create_inspection_record(
        db=db,
        inspection=inspection,
        inspector_id=current_user.id,
        inspection_code=inspection_code
    )
    
    # إرسال إشعار للمشرف
    await send_notification(
        user_id=None,  # سيتم إرسال لجميع المشرفين
        title="فحص جديد تم إنشاؤه",
        message=f"تم إنشاء فحص جديد برقم {inspection_code}",
        notification_type="inspection_created",
        data={"inspection_id": db_inspection.id}
    )
    
    return db_inspection

@app.get("/inspections/", response_model=List[InspectionResponse])
async def get_inspections(
    skip: int = 0,
    limit: int = 100,
    status: Optional[str] = None,
    customer_id: Optional[int] = None,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """الحصول على قائمة الفحوصات"""
    
    # تطبيق فلترة حسب الدور
    filters = {}
    if status:
        filters['status'] = status
    if customer_id:
        filters['customer_id'] = customer_id
    
    # المفتشون يرون فحوصاتهم فقط
    if current_user.role.name == 'inspector':
        filters['inspector_id'] = current_user.id
    
    inspections = get_inspections_list(db, skip=skip, limit=limit, filters=filters)
    return inspections

@app.get("/inspections/{inspection_id}", response_model=InspectionDetailResponse)
async def get_inspection(
    inspection_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """الحصول على تفاصيل فحص محدد"""
    
    inspection = get_inspection_by_id(db, inspection_id)
    if not inspection:
        raise HTTPException(status_code=404, detail="الفحص غير موجود")
    
    # التحقق من الصلاحيات
    if (current_user.role.name == 'inspector' and 
        inspection.inspector_id != current_user.id):
        raise HTTPException(status_code=403, detail="غير مخول لعرض هذا الفحص")
    
    return inspection

@app.put("/inspections/{inspection_id}", response_model=InspectionResponse)
async def update_inspection(
    inspection_id: int,
    inspection_update: InspectionUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """تحديث فحص موجود"""
    
    inspection = get_inspection_by_id(db, inspection_id)
    if not inspection:
        raise HTTPException(status_code=404, detail="الفحص غير موجود")
    
    # التحقق من الصلاحيات
    if (current_user.role.name == 'inspector' and 
        inspection.inspector_id != current_user.id):
        raise HTTPException(status_code=403, detail="غير مخول لتعديل هذا الفحص")
    
    # التحقق من حالة الفحص
    if inspection.status == 'transferred_to_sales':
        raise HTTPException(status_code=400, detail="لا يمكن تعديل فحص تم تحويله للمبيعات")
    
    updated_inspection = update_inspection_record(db, inspection_id, inspection_update)
    return updated_inspection

@app.post("/inspections/{inspection_id}/services")
async def add_inspection_service(
    inspection_id: int,
    service_data: InspectionServiceCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """إضافة خدمة للفحص"""
    
    inspection = get_inspection_by_id(db, inspection_id)
    if not inspection:
        raise HTTPException(status_code=404, detail="الفحص غير موجود")
    
    # التحقق من الصلاحيات
    if (current_user.role.name == 'inspector' and 
        inspection.inspector_id != current_user.id):
        raise HTTPException(status_code=403, detail="غير مخول لتعديل هذا الفحص")
    
    # التحقق من وجود الخدمة
    service = get_service_by_id(db, service_data.service_id)
    if not service:
        raise HTTPException(status_code=404, detail="الخدمة غير موجودة")
    
    # التحقق من وجود المهندس المخصص
    if service_data.assigned_engineer_id:
        engineer = get_user_by_id(db, service_data.assigned_engineer_id)
        if not engineer or engineer.role.name != 'engineer':
            raise HTTPException(status_code=404, detail="المهندس غير موجود")
        
        # التحقق من تخصص المهندس
        if (service.required_specialization and 
            engineer.specialization != service.required_specialization):
            raise HTTPException(
                status_code=400, 
                detail=f"المهندس غير متخصص في {service.required_specialization}"
            )
    
    inspection_service = add_service_to_inspection(db, inspection_id, service_data)
    
    # تحديث التكلفة المقدرة للفحص
    update_inspection_estimated_cost(db, inspection_id)
    
    return {"message": "تم إضافة الخدمة بنجاح", "service": inspection_service}

@app.delete("/inspections/{inspection_id}/services/{service_id}")
async def remove_inspection_service(
    inspection_id: int,
    service_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """إزالة خدمة من الفحص"""
    
    inspection = get_inspection_by_id(db, inspection_id)
    if not inspection:
        raise HTTPException(status_code=404, detail="الفحص غير موجود")
    
    # التحقق من الصلاحيات
    if (current_user.role.name == 'inspector' and 
        inspection.inspector_id != current_user.id):
        raise HTTPException(status_code=403, detail="غير مخول لتعديل هذا الفحص")
    
    success = remove_service_from_inspection(db, inspection_id, service_id)
    if not success:
        raise HTTPException(status_code=404, detail="الخدمة غير موجودة في هذا الفحص")
    
    # تحديث التكلفة المقدرة
    update_inspection_estimated_cost(db, inspection_id)
    
    return {"message": "تم حذف الخدمة بنجاح"}

@app.post("/inspections/{inspection_id}/upload")
async def upload_inspection_files(
    inspection_id: int,
    files: List[UploadFile] = File(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """رفع ملفات للفحص"""
    
    inspection = get_inspection_by_id(db, inspection_id)
    if not inspection:
        raise HTTPException(status_code=404, detail="الفحص غير موجود")
    
    # التحقق من الصلاحيات
    if (current_user.role.name == 'inspector' and 
        inspection.inspector_id != current_user.id):
        raise HTTPException(status_code=403, detail="غير مخول لتعديل هذا الفحص")
    
    # التحقق من نوع الفحص والحد الأقصى للملفات
    max_files = 1 if inspection.inspection_type == 'standard' else 10
    if len(files) > max_files:
        raise HTTPException(
            status_code=400, 
            detail=f"الحد الأقصى للملفات هو {max_files} لهذا النوع من الفحص"
        )
    
    uploaded_files = []
    for file in files:
        # التحقق من حجم الملف (10MB max)
        if file.size > 10 * 1024 * 1024:
            raise HTTPException(status_code=400, detail=f"حجم الملف {file.filename} كبير جداً")
        
        # حفظ الملف
        file_path = await save_uploaded_file(file, f"inspections/{inspection_id}")
        uploaded_files.append({
            "filename": file.filename,
            "path": file_path,
            "size": file.size,
            "content_type": file.content_type
        })
    
    # تحديث مرفقات الفحص
    add_attachments_to_inspection(db, inspection_id, uploaded_files)
    
    return {"message": "تم رفع الملفات بنجاح", "files": uploaded_files}

@app.post("/inspections/{inspection_id}/transfer-to-sales")
async def transfer_to_sales(
    inspection_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """تحويل الفحص إلى قسم المبيعات"""
    
    inspection = get_inspection_by_id(db, inspection_id)
    if not inspection:
        raise HTTPException(status_code=404, detail="الفحص غير موجود")
    
    # التحقق من الصلاحيات
    if (current_user.role.name == 'inspector' and 
        inspection.inspector_id != current_user.id):
        raise HTTPException(status_code=403, detail="غير مخول لتحويل هذا الفحص")
    
    # التحقق من حالة الفحص
    if inspection.status != 'completed':
        raise HTTPException(status_code=400, detail="يجب إكمال الفحص أولاً")
    
    # التحقق من وجود خدمات
    if not inspection.services:
        raise HTTPException(status_code=400, detail="يجب إضافة خدمات للفحص")
    
    # تحويل الفحص
    transfer_inspection_to_sales(db, inspection_id)
    
    # إرسال إشعار لقسم المبيعات
    sales_users = get_users_by_role(db, 'sales')
    for sales_user in sales_users:
        await send_notification(
            user_id=sales_user.id,
            title="فحص جديد للمراجعة",
            message=f"تم تحويل فحص رقم {inspection.inspection_code} إليك للمراجعة",
            notification_type="inspection_transferred",
            data={"inspection_id": inspection_id}
        )
    
    return {"message": "تم تحويل الفحص إلى قسم المبيعات بنجاح"}

@app.get("/inspections/{inspection_id}/generate-report")
async def generate_inspection_report(
    inspection_id: int,
    format: str = "pdf",
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """إنشاء تقرير الفحص"""
    
    inspection = get_inspection_by_id(db, inspection_id)
    if not inspection:
        raise HTTPException(status_code=404, detail="الفحص غير موجود")
    
    # إنشاء التقرير
    report_data = generate_inspection_report_data(db, inspection_id)
    
    if format == "pdf":
        # إنشاء PDF
        pdf_path = create_inspection_pdf_report(report_data)
        return {"report_url": pdf_path}
    else:
        # إرجاع البيانات JSON
        return report_data

# ===================================================================
# نقاط النهاية للخدمات
# ===================================================================

@app.get("/services/", response_model=List[ServiceResponse])
async def get_services(
    category_id: Optional[int] = None,
    specialization: Optional[str] = None,
    db: Session = Depends(get_db)
):
    """الحصول على قائمة الخدمات"""
    
    filters = {}
    if category_id:
        filters['category_id'] = category_id
    if specialization:
        filters['required_specialization'] = specialization
    
    services = get_services_list(db, filters=filters)
    return services

@app.get("/services/categories/", response_model=List[ServiceCategoryResponse])
async def get_service_categories(db: Session = Depends(get_db)):
    """الحصول على فئات الخدمات"""
    return get_service_categories_list(db)

# ===================================================================
# نقاط النهاية للمهندسين
# ===================================================================

@app.get("/engineers/", response_model=List[EngineerResponse])
async def get_engineers(
    specialization: Optional[str] = None,
    db: Session = Depends(get_db)
):
    """الحصول على قائمة المهندسين"""
    
    filters = {'role': 'engineer'}
    if specialization:
        filters['specialization'] = specialization
    
    engineers = get_engineers_list(db, filters=filters)
    return engineers

@app.get("/engineers/{engineer_id}/workload")
async def get_engineer_workload(
    engineer_id: int,
    db: Session = Depends(get_db)
):
    """الحصول على عبء العمل للمهندس"""
    
    engineer = get_user_by_id(db, engineer_id)
    if not engineer or engineer.role.name != 'engineer':
        raise HTTPException(status_code=404, detail="المهندس غير موجود")
    
    workload = calculate_engineer_workload(db, engineer_id)
    return workload

# ===================================================================
# نقاط النهاية للإحصائيات
# ===================================================================

@app.get("/inspections/stats/summary")
async def get_inspections_summary(
    start_date: Optional[str] = None,
    end_date: Optional[str] = None,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """الحصول على ملخص إحصائيات الفحوصات"""
    
    # تحويل التواريخ
    start_dt = datetime.fromisoformat(start_date) if start_date else None
    end_dt = datetime.fromisoformat(end_date) if end_date else None
    
    stats = get_inspections_statistics(db, start_dt, end_dt, current_user)
    return stats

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
    uvicorn.run(app, host="0.0.0.0", port=8002)
