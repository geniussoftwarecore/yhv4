"""
مخططات Pydantic لخدمة الفحص الأولي
"""

from pydantic import BaseModel, validator
from typing import List, Optional, Dict, Any
from datetime import datetime
from decimal import Decimal

# ===================================================================
# مخططات المستخدمين والأدوار
# ===================================================================

class RoleBase(BaseModel):
    name: str
    display_name: str
    description: Optional[str] = None

class RoleResponse(RoleBase):
    id: int
    permissions: Dict[str, Any] = {}
    is_active: bool
    
    class Config:
        from_attributes = True

class UserBase(BaseModel):
    email: str
    first_name: str
    last_name: str
    phone: Optional[str] = None
    specialization: Optional[str] = None

class UserResponse(UserBase):
    id: int
    role: RoleResponse
    employee_id: Optional[str] = None
    is_active: bool
    profile_image: Optional[str] = None
    created_at: datetime
    
    class Config:
        from_attributes = True

class EngineerResponse(BaseModel):
    id: int
    first_name: str
    last_name: str
    specialization: Optional[str] = None
    employee_id: Optional[str] = None
    is_active: bool
    
    class Config:
        from_attributes = True

# ===================================================================
# مخططات العملاء والمركبات
# ===================================================================

class CustomerBase(BaseModel):
    customer_code: str
    company_name: Optional[str] = None
    phone: Optional[str] = None
    address: Optional[str] = None
    city: Optional[str] = None

class CustomerResponse(CustomerBase):
    id: int
    customer_type: str
    is_vip: bool
    created_at: datetime
    
    class Config:
        from_attributes = True

class VehicleBrandResponse(BaseModel):
    id: int
    name: str
    logo_url: Optional[str] = None
    country_origin: Optional[str] = None
    
    class Config:
        from_attributes = True

class VehicleModelResponse(BaseModel):
    id: int
    name: str
    year_from: Optional[int] = None
    year_to: Optional[int] = None
    
    class Config:
        from_attributes = True

class VehicleResponse(BaseModel):
    id: int
    license_plate: str
    brand: VehicleBrandResponse
    model: VehicleModelResponse
    year: Optional[int] = None
    color: Optional[str] = None
    engine_type: Optional[str] = None
    transmission: Optional[str] = None
    fuel_type: Optional[str] = None
    mileage: Optional[int] = None
    
    class Config:
        from_attributes = True

# ===================================================================
# مخططات الخدمات
# ===================================================================

class ServiceCategoryResponse(BaseModel):
    id: int
    name: str
    description: Optional[str] = None
    icon: Optional[str] = None
    is_active: bool
    
    class Config:
        from_attributes = True

class ServiceBase(BaseModel):
    name: str
    description: Optional[str] = None
    base_price: Optional[Decimal] = None
    estimated_duration: Optional[int] = None
    required_specialization: Optional[str] = None

class ServiceResponse(ServiceBase):
    id: int
    category: ServiceCategoryResponse
    difficulty_level: int
    warranty_period: int
    is_active: bool
    
    class Config:
        from_attributes = True

# ===================================================================
# مخططات الفحص
# ===================================================================

class InspectionCreate(BaseModel):
    customer_id: int
    vehicle_id: int
    inspection_type: str = "standard"
    findings: Optional[str] = None
    recommendations: Optional[str] = None
    priority_level: int = 1
    
    @validator('inspection_type')
    def validate_inspection_type(cls, v):
        if v not in ['standard', 'custom']:
            raise ValueError('نوع الفحص يجب أن يكون standard أو custom')
        return v
    
    @validator('priority_level')
    def validate_priority_level(cls, v):
        if v < 1 or v > 5:
            raise ValueError('مستوى الأولوية يجب أن يكون بين 1 و 5')
        return v

class InspectionUpdate(BaseModel):
    findings: Optional[str] = None
    recommendations: Optional[str] = None
    priority_level: Optional[int] = None
    status: Optional[str] = None
    
    @validator('status')
    def validate_status(cls, v):
        if v and v not in ['in_progress', 'completed', 'transferred_to_sales']:
            raise ValueError('حالة غير صحيحة')
        return v

class InspectionServiceCreate(BaseModel):
    service_id: int
    assigned_engineer_id: Optional[int] = None
    quantity: int = 1
    unit_price: Optional[Decimal] = None
    notes: Optional[str] = None
    
    @validator('quantity')
    def validate_quantity(cls, v):
        if v < 1:
            raise ValueError('الكمية يجب أن تكون أكبر من صفر')
        return v

class InspectionServiceResponse(BaseModel):
    id: int
    service: ServiceResponse
    assigned_engineer: Optional[EngineerResponse] = None
    quantity: int
    unit_price: Optional[Decimal] = None
    total_price: Optional[Decimal] = None
    notes: Optional[str] = None
    is_approved: bool
    
    class Config:
        from_attributes = True

class InspectionBase(BaseModel):
    inspection_code: str
    inspection_type: str
    status: str
    findings: Optional[str] = None
    recommendations: Optional[str] = None
    priority_level: int
    estimated_cost: Optional[Decimal] = None
    estimated_duration: Optional[int] = None

class InspectionResponse(InspectionBase):
    id: int
    customer: CustomerResponse
    vehicle: VehicleResponse
    inspector: UserResponse
    attachments: List[Dict[str, Any]] = []
    created_at: datetime
    updated_at: datetime
    completed_at: Optional[datetime] = None
    transferred_at: Optional[datetime] = None
    
    class Config:
        from_attributes = True

class InspectionDetailResponse(InspectionResponse):
    services: List[InspectionServiceResponse] = []
    
    class Config:
        from_attributes = True

# ===================================================================
# مخططات الإحصائيات
# ===================================================================

class InspectionStats(BaseModel):
    total_inspections: int
    completed_inspections: int
    in_progress_inspections: int
    transferred_inspections: int
    average_completion_time: Optional[float] = None
    total_estimated_cost: Optional[Decimal] = None

class EngineerWorkload(BaseModel):
    engineer: EngineerResponse
    assigned_services: int
    completed_services: int
    pending_services: int
    estimated_hours: Optional[float] = None

# ===================================================================
# مخططات الاستجابة العامة
# ===================================================================

class MessageResponse(BaseModel):
    message: str
    success: bool = True

class ErrorResponse(BaseModel):
    detail: str
    status_code: int
    success: bool = False

# ===================================================================
# مخططات الملفات
# ===================================================================

class FileUploadResponse(BaseModel):
    filename: str
    path: str
    size: int
    content_type: str
    uploaded_at: datetime = datetime.now()

class AttachmentResponse(BaseModel):
    filename: str
    path: str
    size: int
    content_type: str
    uploaded_at: datetime

# ===================================================================
# مخططات التقارير
# ===================================================================

class InspectionReportData(BaseModel):
    inspection: InspectionDetailResponse
    customer_info: Dict[str, Any]
    vehicle_info: Dict[str, Any]
    services_summary: Dict[str, Any]
    cost_breakdown: Dict[str, Any]
    generated_at: datetime = datetime.now()

# ===================================================================
# مخططات البحث والفلترة
# ===================================================================

class InspectionFilters(BaseModel):
    status: Optional[str] = None
    customer_id: Optional[int] = None
    inspector_id: Optional[int] = None
    vehicle_id: Optional[int] = None
    priority_level: Optional[int] = None
    inspection_type: Optional[str] = None
    date_from: Optional[datetime] = None
    date_to: Optional[datetime] = None

class ServiceFilters(BaseModel):
    category_id: Optional[int] = None
    specialization: Optional[str] = None
    min_price: Optional[Decimal] = None
    max_price: Optional[Decimal] = None
    difficulty_level: Optional[int] = None

# ===================================================================
# مخططات الإشعارات
# ===================================================================

class NotificationCreate(BaseModel):
    user_id: Optional[int] = None
    title: str
    message: str
    notification_type: str
    data: Dict[str, Any] = {}

class NotificationResponse(BaseModel):
    id: int
    title: str
    message: str
    notification_type: str
    data: Dict[str, Any]
    is_read: bool
    created_at: datetime
    
    class Config:
        from_attributes = True
