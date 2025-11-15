"""
نماذج قاعدة البيانات لخدمة الفحص الأولي
"""

from sqlalchemy import Column, Integer, String, Text, DateTime, Boolean, DECIMAL, ForeignKey, JSON
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from datetime import datetime

Base = declarative_base()

class Role(Base):
    __tablename__ = "roles"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(50), unique=True, nullable=False)
    display_name = Column(String(100), nullable=False)
    description = Column(Text)
    permissions = Column(JSON, default={})
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, default=func.now())
    updated_at = Column(DateTime, default=func.now(), onupdate=func.now())
    
    # العلاقات
    users = relationship("User", back_populates="role")

class User(Base):
    __tablename__ = "users"
    
    id = Column(Integer, primary_key=True, index=True)
    email = Column(String(255), unique=True, nullable=False, index=True)
    password_hash = Column(String(255), nullable=False)
    first_name = Column(String(100), nullable=False)
    last_name = Column(String(100), nullable=False)
    phone = Column(String(20))
    role_id = Column(Integer, ForeignKey("roles.id"))
    specialization = Column(String(100))  # للمهندسين
    employee_id = Column(String(50), unique=True)
    is_active = Column(Boolean, default=True)
    last_login = Column(DateTime)
    profile_image = Column(String(255))
    created_at = Column(DateTime, default=func.now())
    updated_at = Column(DateTime, default=func.now(), onupdate=func.now())
    
    # العلاقات
    role = relationship("Role", back_populates="users")
    inspections = relationship("Inspection", back_populates="inspector")
    assigned_services = relationship("InspectionService", back_populates="assigned_engineer")

class Customer(Base):
    __tablename__ = "customers"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    customer_code = Column(String(20), unique=True, nullable=False)
    company_name = Column(String(255))
    tax_number = Column(String(50))
    address = Column(Text)
    city = Column(String(100))
    country = Column(String(100), default="Yemen")
    emergency_contact = Column(String(20))
    preferred_language = Column(String(10), default="ar")
    customer_type = Column(String(20), default="individual")
    credit_limit = Column(DECIMAL(15, 2), default=0)
    is_vip = Column(Boolean, default=False)
    notes = Column(Text)
    created_at = Column(DateTime, default=func.now())
    updated_at = Column(DateTime, default=func.now(), onupdate=func.now())
    
    # العلاقات
    user = relationship("User")
    vehicles = relationship("Vehicle", back_populates="customer")
    inspections = relationship("Inspection", back_populates="customer")

class VehicleBrand(Base):
    __tablename__ = "vehicle_brands"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(100), nullable=False)
    logo_url = Column(String(255))
    country_origin = Column(String(100))
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, default=func.now())
    
    # العلاقات
    models = relationship("VehicleModel", back_populates="brand")
    vehicles = relationship("Vehicle", back_populates="brand")

class VehicleModel(Base):
    __tablename__ = "vehicle_models"
    
    id = Column(Integer, primary_key=True, index=True)
    brand_id = Column(Integer, ForeignKey("vehicle_brands.id"))
    name = Column(String(100), nullable=False)
    year_from = Column(Integer)
    year_to = Column(Integer)
    engine_types = Column(JSON, default=[])
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, default=func.now())
    
    # العلاقات
    brand = relationship("VehicleBrand", back_populates="models")
    vehicles = relationship("Vehicle", back_populates="model")

class Vehicle(Base):
    __tablename__ = "vehicles"
    
    id = Column(Integer, primary_key=True, index=True)
    customer_id = Column(Integer, ForeignKey("customers.id"))
    brand_id = Column(Integer, ForeignKey("vehicle_brands.id"))
    model_id = Column(Integer, ForeignKey("vehicle_models.id"))
    license_plate = Column(String(20), nullable=False)
    vin = Column(String(50), unique=True)
    year = Column(Integer)
    color = Column(String(50))
    engine_type = Column(String(100))
    transmission = Column(String(50))
    fuel_type = Column(String(50))
    mileage = Column(Integer)
    insurance_company = Column(String(255))
    insurance_expiry = Column(DateTime)
    last_service_date = Column(DateTime)
    notes = Column(Text)
    images = Column(JSON, default=[])
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, default=func.now())
    updated_at = Column(DateTime, default=func.now(), onupdate=func.now())
    
    # العلاقات
    customer = relationship("Customer", back_populates="vehicles")
    brand = relationship("VehicleBrand", back_populates="vehicles")
    model = relationship("VehicleModel", back_populates="vehicles")
    inspections = relationship("Inspection", back_populates="vehicle")

class ServiceCategory(Base):
    __tablename__ = "service_categories"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(100), nullable=False)
    description = Column(Text)
    icon = Column(String(100))
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, default=func.now())
    
    # العلاقات
    services = relationship("Service", back_populates="category")

class Service(Base):
    __tablename__ = "services"
    
    id = Column(Integer, primary_key=True, index=True)
    category_id = Column(Integer, ForeignKey("service_categories.id"))
    name = Column(String(255), nullable=False)
    description = Column(Text)
    base_price = Column(DECIMAL(10, 2))
    estimated_duration = Column(Integer)  # بالدقائق
    required_specialization = Column(String(100))
    difficulty_level = Column(Integer, default=1)
    warranty_period = Column(Integer, default=30)  # بالأيام
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, default=func.now())
    updated_at = Column(DateTime, default=func.now(), onupdate=func.now())
    
    # العلاقات
    category = relationship("ServiceCategory", back_populates="services")
    inspection_services = relationship("InspectionService", back_populates="service")

class Inspection(Base):
    __tablename__ = "inspections"
    
    id = Column(Integer, primary_key=True, index=True)
    inspection_code = Column(String(20), unique=True, nullable=False)
    customer_id = Column(Integer, ForeignKey("customers.id"))
    vehicle_id = Column(Integer, ForeignKey("vehicles.id"))
    inspector_id = Column(Integer, ForeignKey("users.id"))
    inspection_type = Column(String(20), default="standard")  # standard, custom
    status = Column(String(20), default="in_progress")  # in_progress, completed, transferred_to_sales
    findings = Column(Text)
    recommendations = Column(Text)
    priority_level = Column(Integer, default=1)  # 1-5
    estimated_cost = Column(DECIMAL(15, 2))
    estimated_duration = Column(Integer)  # بالساعات
    attachments = Column(JSON, default=[])
    created_at = Column(DateTime, default=func.now())
    updated_at = Column(DateTime, default=func.now(), onupdate=func.now())
    completed_at = Column(DateTime)
    transferred_at = Column(DateTime)
    
    # العلاقات
    customer = relationship("Customer", back_populates="inspections")
    vehicle = relationship("Vehicle", back_populates="inspections")
    inspector = relationship("User", back_populates="inspections")
    services = relationship("InspectionService", back_populates="inspection")

class InspectionService(Base):
    __tablename__ = "inspection_services"
    
    id = Column(Integer, primary_key=True, index=True)
    inspection_id = Column(Integer, ForeignKey("inspections.id"))
    service_id = Column(Integer, ForeignKey("services.id"))
    assigned_engineer_id = Column(Integer, ForeignKey("users.id"))
    quantity = Column(Integer, default=1)
    unit_price = Column(DECIMAL(10, 2))
    total_price = Column(DECIMAL(10, 2))
    notes = Column(Text)
    is_approved = Column(Boolean, default=False)
    created_at = Column(DateTime, default=func.now())
    
    # العلاقات
    inspection = relationship("Inspection", back_populates="services")
    service = relationship("Service", back_populates="inspection_services")
    assigned_engineer = relationship("User", back_populates="assigned_services")

class ActivityLog(Base):
    __tablename__ = "activity_logs"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    action = Column(String(100), nullable=False)
    resource_type = Column(String(50))
    resource_id = Column(Integer)
    old_values = Column(JSON)
    new_values = Column(JSON)
    ip_address = Column(String(45))
    user_agent = Column(Text)
    created_at = Column(DateTime, default=func.now())
    
    # العلاقات
    user = relationship("User")
