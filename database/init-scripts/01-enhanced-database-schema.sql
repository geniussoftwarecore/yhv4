-- ===================================================================
-- مخطط قاعدة البيانات المحسن لنظام إدارة ورش يمن الهجين
-- يدعم سير العمل الكامل من الفحص الأولي إلى التسليم
-- ===================================================================

-- إنشاء قاعدة البيانات الرئيسية
CREATE DATABASE IF NOT EXISTS yaman_workshop_db;
USE yaman_workshop_db;

-- ===================================================================
-- جداول المستخدمين والأدوار
-- ===================================================================

-- جدول الأدوار المحسن
CREATE TABLE IF NOT EXISTS roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL,
    display_name VARCHAR(100) NOT NULL,
    description TEXT,
    permissions JSONB DEFAULT '{}',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- إدراج الأدوار الأساسية
INSERT INTO roles (name, display_name, description, permissions) VALUES
('admin', 'مدير النظام', 'إدارة كاملة للنظام', '{"all": true}'),
('manager', 'مدير المركز', 'إشراف على جميع العمليات', '{"manage_users": true, "view_reports": true, "manage_workflow": true}'),
('supervisor', 'مشرف', 'فحص الجودة واعتماد التسليم', '{"quality_check": true, "approve_delivery": true, "view_work_orders": true}'),
('sales', 'مبيعات', 'إدارة العملاء والعروض', '{"manage_customers": true, "create_quotes": true, "manage_work_orders": true}'),
('engineer', 'مهندس', 'تنفيذ الإصلاحات', '{"view_assigned_tasks": true, "update_service_status": true, "upload_images": true}'),
('inspector', 'فاحص', 'الفحص الأولي للمركبات', '{"create_inspections": true, "assign_services": true}'),
('customer', 'عميل', 'متابعة حالة المركبة', '{"view_own_orders": true, "chat_with_sales": true, "sign_agreements": true}')
ON CONFLICT (name) DO NOTHING;

-- جدول المستخدمين المحسن
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    role_id INTEGER REFERENCES roles(id),
    specialization VARCHAR(100), -- للمهندسين: كهرباء، ميكانيكا، إلخ
    employee_id VARCHAR(50) UNIQUE, -- رقم الموظف
    is_active BOOLEAN DEFAULT true,
    last_login TIMESTAMP,
    profile_image VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================================================
-- جداول العملاء والمركبات
-- ===================================================================

-- جدول العملاء المحسن
CREATE TABLE IF NOT EXISTS customers (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    customer_code VARCHAR(20) UNIQUE NOT NULL,
    company_name VARCHAR(255),
    tax_number VARCHAR(50),
    address TEXT,
    city VARCHAR(100),
    country VARCHAR(100) DEFAULT 'Yemen',
    emergency_contact VARCHAR(20),
    preferred_language VARCHAR(10) DEFAULT 'ar',
    customer_type VARCHAR(20) DEFAULT 'individual', -- individual, corporate
    credit_limit DECIMAL(15,2) DEFAULT 0,
    is_vip BOOLEAN DEFAULT false,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول ماركات المركبات
CREATE TABLE IF NOT EXISTS vehicle_brands (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    logo_url VARCHAR(255),
    country_origin VARCHAR(100),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول موديلات المركبات
CREATE TABLE IF NOT EXISTS vehicle_models (
    id SERIAL PRIMARY KEY,
    brand_id INTEGER REFERENCES vehicle_brands(id),
    name VARCHAR(100) NOT NULL,
    year_from INTEGER,
    year_to INTEGER,
    engine_types JSONB DEFAULT '[]',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول المركبات المحسن
CREATE TABLE IF NOT EXISTS vehicles (
    id SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(id),
    brand_id INTEGER REFERENCES vehicle_brands(id),
    model_id INTEGER REFERENCES vehicle_models(id),
    license_plate VARCHAR(20) NOT NULL,
    vin VARCHAR(50) UNIQUE,
    year INTEGER,
    color VARCHAR(50),
    engine_type VARCHAR(100),
    transmission VARCHAR(50), -- manual, automatic
    fuel_type VARCHAR(50), -- petrol, diesel, hybrid, electric
    mileage INTEGER,
    insurance_company VARCHAR(255),
    insurance_expiry DATE,
    last_service_date DATE,
    notes TEXT,
    images JSONB DEFAULT '[]',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================================================
-- جداول الخدمات والفحص
-- ===================================================================

-- جدول فئات الخدمات
CREATE TABLE IF NOT EXISTS service_categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    icon VARCHAR(100),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول الخدمات المحسن
CREATE TABLE IF NOT EXISTS services (
    id SERIAL PRIMARY KEY,
    category_id INTEGER REFERENCES service_categories(id),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    base_price DECIMAL(10,2),
    estimated_duration INTEGER, -- بالدقائق
    required_specialization VARCHAR(100),
    difficulty_level INTEGER DEFAULT 1, -- 1-5
    warranty_period INTEGER DEFAULT 30, -- بالأيام
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول الفحص الأولي
CREATE TABLE IF NOT EXISTS inspections (
    id SERIAL PRIMARY KEY,
    inspection_code VARCHAR(20) UNIQUE NOT NULL,
    customer_id INTEGER REFERENCES customers(id),
    vehicle_id INTEGER REFERENCES vehicles(id),
    inspector_id INTEGER REFERENCES users(id),
    inspection_type VARCHAR(20) DEFAULT 'standard', -- standard, custom
    status VARCHAR(20) DEFAULT 'in_progress', -- in_progress, completed, transferred_to_sales
    findings TEXT,
    recommendations TEXT,
    priority_level INTEGER DEFAULT 1, -- 1-5
    estimated_cost DECIMAL(15,2),
    estimated_duration INTEGER, -- بالساعات
    attachments JSONB DEFAULT '[]',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP,
    transferred_at TIMESTAMP
);

-- جدول خدمات الفحص (الخدمات المطلوبة من الفحص)
CREATE TABLE IF NOT EXISTS inspection_services (
    id SERIAL PRIMARY KEY,
    inspection_id INTEGER REFERENCES inspections(id) ON DELETE CASCADE,
    service_id INTEGER REFERENCES services(id),
    assigned_engineer_id INTEGER REFERENCES users(id),
    quantity INTEGER DEFAULT 1,
    unit_price DECIMAL(10,2),
    total_price DECIMAL(10,2),
    notes TEXT,
    is_approved BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================================================
-- جداول العروض وأوامر العمل
-- ===================================================================

-- جدول العروض (Quotes)
CREATE TABLE IF NOT EXISTS quotes (
    id SERIAL PRIMARY KEY,
    quote_number VARCHAR(20) UNIQUE NOT NULL,
    inspection_id INTEGER REFERENCES inspections(id),
    customer_id INTEGER REFERENCES customers(id),
    sales_person_id INTEGER REFERENCES users(id),
    status VARCHAR(20) DEFAULT 'draft', -- draft, sent, approved, rejected, expired
    subtotal DECIMAL(15,2),
    tax_amount DECIMAL(15,2),
    discount_amount DECIMAL(15,2) DEFAULT 0,
    total_amount DECIMAL(15,2),
    valid_until DATE,
    terms_conditions TEXT,
    notes TEXT,
    sent_at TIMESTAMP,
    customer_signature JSONB, -- التوقيع الإلكتروني
    signed_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول عناصر العرض
CREATE TABLE IF NOT EXISTS quote_items (
    id SERIAL PRIMARY KEY,
    quote_id INTEGER REFERENCES quotes(id) ON DELETE CASCADE,
    service_id INTEGER REFERENCES services(id),
    description TEXT,
    quantity INTEGER DEFAULT 1,
    unit_price DECIMAL(10,2),
    total_price DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول أوامر العمل المحسن
CREATE TABLE IF NOT EXISTS work_orders (
    id SERIAL PRIMARY KEY,
    work_order_number VARCHAR(20) UNIQUE NOT NULL,
    quote_id INTEGER REFERENCES quotes(id),
    customer_id INTEGER REFERENCES customers(id),
    vehicle_id INTEGER REFERENCES vehicles(id),
    sales_person_id INTEGER REFERENCES users(id),
    supervisor_id INTEGER REFERENCES users(id),
    status VARCHAR(30) DEFAULT 'created', 
    -- created, in_progress, awaiting_parts, completed, quality_check, ready_for_delivery, delivered, cancelled
    priority VARCHAR(20) DEFAULT 'normal', -- low, normal, high, urgent
    start_date TIMESTAMP,
    estimated_completion TIMESTAMP,
    actual_completion TIMESTAMP,
    delivery_date TIMESTAMP,
    total_amount DECIMAL(15,2),
    paid_amount DECIMAL(15,2) DEFAULT 0,
    payment_status VARCHAR(20) DEFAULT 'pending', -- pending, partial, paid, refunded
    customer_notes TEXT,
    internal_notes TEXT,
    quality_check_notes TEXT,
    customer_satisfaction_rating INTEGER, -- 1-5
    customer_feedback TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول خدمات أمر العمل
CREATE TABLE IF NOT EXISTS work_order_services (
    id SERIAL PRIMARY KEY,
    work_order_id INTEGER REFERENCES work_orders(id) ON DELETE CASCADE,
    service_id INTEGER REFERENCES services(id),
    assigned_engineer_id INTEGER REFERENCES users(id),
    status VARCHAR(20) DEFAULT 'pending', -- pending, in_progress, completed, on_hold
    quantity INTEGER DEFAULT 1,
    unit_price DECIMAL(10,2),
    total_price DECIMAL(10,2),
    start_time TIMESTAMP,
    end_time TIMESTAMP,
    actual_duration INTEGER, -- بالدقائق
    before_images JSONB DEFAULT '[]',
    after_images JSONB DEFAULT '[]',
    notes TEXT,
    parts_used JSONB DEFAULT '[]',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================================================
-- جداول التواصل والإشعارات
-- ===================================================================

-- جدول المحادثات
CREATE TABLE IF NOT EXISTS conversations (
    id SERIAL PRIMARY KEY,
    type VARCHAR(20) NOT NULL, -- customer_sales, internal_team
    participants JSONB NOT NULL, -- قائمة معرفات المستخدمين
    work_order_id INTEGER REFERENCES work_orders(id),
    title VARCHAR(255),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول الرسائل
CREATE TABLE IF NOT EXISTS messages (
    id SERIAL PRIMARY KEY,
    conversation_id INTEGER REFERENCES conversations(id) ON DELETE CASCADE,
    sender_id INTEGER REFERENCES users(id),
    message_type VARCHAR(20) DEFAULT 'text', -- text, image, file, system
    content TEXT,
    attachments JSONB DEFAULT '[]',
    is_read BOOLEAN DEFAULT false,
    read_by JSONB DEFAULT '{}', -- معرفات المستخدمين الذين قرأوا الرسالة
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول الإشعارات
CREATE TABLE IF NOT EXISTS notifications (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    type VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    data JSONB DEFAULT '{}',
    is_read BOOLEAN DEFAULT false,
    channels JSONB DEFAULT '["app"]', -- app, email, whatsapp, sms
    sent_at TIMESTAMP,
    read_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================================================
-- جداول المخزون وقطع الغيار
-- ===================================================================

-- جدول فئات قطع الغيار
CREATE TABLE IF NOT EXISTS part_categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول قطع الغيار
CREATE TABLE IF NOT EXISTS parts (
    id SERIAL PRIMARY KEY,
    part_number VARCHAR(100) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    category_id INTEGER REFERENCES part_categories(id),
    brand VARCHAR(100),
    description TEXT,
    unit_price DECIMAL(10,2),
    cost_price DECIMAL(10,2),
    current_stock INTEGER DEFAULT 0,
    minimum_stock INTEGER DEFAULT 0,
    maximum_stock INTEGER DEFAULT 100,
    unit VARCHAR(20) DEFAULT 'piece',
    location VARCHAR(100),
    supplier_info JSONB DEFAULT '{}',
    compatible_vehicles JSONB DEFAULT '[]',
    images JSONB DEFAULT '[]',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول حركات المخزون
CREATE TABLE IF NOT EXISTS inventory_movements (
    id SERIAL PRIMARY KEY,
    part_id INTEGER REFERENCES parts(id),
    movement_type VARCHAR(20) NOT NULL, -- in, out, adjustment
    quantity INTEGER NOT NULL,
    unit_cost DECIMAL(10,2),
    reference_type VARCHAR(50), -- work_order, purchase, adjustment
    reference_id INTEGER,
    user_id INTEGER REFERENCES users(id),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================================================
-- جداول التقارير والتحليلات
-- ===================================================================

-- جدول سجل الأنشطة
CREATE TABLE IF NOT EXISTS activity_logs (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    action VARCHAR(100) NOT NULL,
    resource_type VARCHAR(50),
    resource_id INTEGER,
    old_values JSONB,
    new_values JSONB,
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول إعدادات النظام
CREATE TABLE IF NOT EXISTS system_settings (
    id SERIAL PRIMARY KEY,
    key VARCHAR(100) UNIQUE NOT NULL,
    value JSONB,
    description TEXT,
    is_public BOOLEAN DEFAULT false,
    updated_by INTEGER REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================================================
-- الفهارس لتحسين الأداء
-- ===================================================================

-- فهارس المستخدمين
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_role_id ON users(role_id);
CREATE INDEX IF NOT EXISTS idx_users_is_active ON users(is_active);

-- فهارس المركبات
CREATE INDEX IF NOT EXISTS idx_vehicles_customer_id ON vehicles(customer_id);
CREATE INDEX IF NOT EXISTS idx_vehicles_license_plate ON vehicles(license_plate);

-- فهارس أوامر العمل
CREATE INDEX IF NOT EXISTS idx_work_orders_status ON work_orders(status);
CREATE INDEX IF NOT EXISTS idx_work_orders_customer_id ON work_orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_work_orders_created_at ON work_orders(created_at);

-- فهارس الفحص
CREATE INDEX IF NOT EXISTS idx_inspections_status ON inspections(status);
CREATE INDEX IF NOT EXISTS idx_inspections_inspector_id ON inspections(inspector_id);

-- فهارس الإشعارات
CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON notifications(is_read);

-- ===================================================================
-- المشغلات (Triggers) للتحديث التلقائي
-- ===================================================================

-- مشغل تحديث updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- تطبيق المشغل على الجداول المطلوبة
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_customers_updated_at BEFORE UPDATE ON customers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_vehicles_updated_at BEFORE UPDATE ON vehicles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_work_orders_updated_at BEFORE UPDATE ON work_orders FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_inspections_updated_at BEFORE UPDATE ON inspections FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ===================================================================
-- بيانات تجريبية أساسية
-- ===================================================================

-- إدراج ماركات المركبات الشائعة
INSERT INTO vehicle_brands (name, country_origin) VALUES
('Toyota', 'Japan'),
('Honda', 'Japan'),
('Nissan', 'Japan'),
('Hyundai', 'South Korea'),
('Kia', 'South Korea'),
('Mercedes-Benz', 'Germany'),
('BMW', 'Germany'),
('Audi', 'Germany'),
('Ford', 'USA'),
('Chevrolet', 'USA')
ON CONFLICT DO NOTHING;

-- إدراج فئات الخدمات
INSERT INTO service_categories (name, description, icon) VALUES
('صيانة دورية', 'خدمات الصيانة الدورية والفحص الشامل', 'maintenance'),
('إصلاح المحرك', 'إصلاح وصيانة المحرك وأجزاءه', 'engine'),
('النظام الكهربائي', 'إصلاح الأنظمة الكهربائية والإلكترونية', 'electrical'),
('نظام الفرامل', 'صيانة وإصلاح نظام الفرامل', 'brakes'),
('نظام التكييف', 'صيانة وإصلاح نظام التكييف', 'ac'),
('إطارات وعجلات', 'خدمات الإطارات والعجلات', 'tires'),
('هيكل السيارة', 'إصلاح الهيكل والدهان', 'bodywork'),
('نظام العادم', 'صيانة وإصلاح نظام العادم', 'exhaust')
ON CONFLICT DO NOTHING;

-- إدراج بعض الخدمات الأساسية
INSERT INTO services (category_id, name, description, base_price, estimated_duration, required_specialization) VALUES
(1, 'تغيير زيت المحرك', 'تغيير زيت المحرك والفلتر', 25.00, 30, 'ميكانيكا'),
(1, 'فحص شامل للسيارة', 'فحص شامل لجميع أنظمة السيارة', 50.00, 120, 'عام'),
(2, 'إصلاح المحرك', 'إصلاح عطل في المحرك', 200.00, 480, 'ميكانيكا'),
(3, 'فحص النظام الكهربائي', 'تشخيص وإصلاح الأعطال الكهربائية', 75.00, 90, 'كهرباء'),
(4, 'تغيير فحمات الفرامل', 'استبدال فحمات الفرامل الأمامية والخلفية', 80.00, 60, 'ميكانيكا'),
(5, 'صيانة نظام التكييف', 'تنظيف وصيانة نظام التكييف', 60.00, 90, 'تكييف'),
(6, 'ترصيص الإطارات', 'ترصيص وموازنة الإطارات', 40.00, 45, 'إطارات'),
(7, 'دهان جزئي', 'دهان جزء من هيكل السيارة', 150.00, 240, 'دهان')
ON CONFLICT DO NOTHING;

-- إدراج إعدادات النظام الأساسية
INSERT INTO system_settings (key, value, description, is_public) VALUES
('company_name', '"مركز يمن الهجين لصيانة السيارات"', 'اسم الشركة', true),
('company_address', '"صنعاء، اليمن"', 'عنوان الشركة', true),
('company_phone', '"+967-1-234567"', 'هاتف الشركة', true),
('company_email', '"info@yaman-hybrid.com"', 'بريد الشركة الإلكتروني', true),
('default_currency', '"YER"', 'العملة الافتراضية', true),
('tax_rate', '0.15', 'معدل الضريبة', false),
('warranty_period_days', '30', 'فترة الضمان الافتراضية بالأيام', false),
('working_hours_start', '"08:00"', 'بداية ساعات العمل', true),
('working_hours_end', '"18:00"', 'نهاية ساعات العمل', true),
('max_file_size_mb', '10', 'الحد الأقصى لحجم الملف بالميجابايت', false)
ON CONFLICT (key) DO NOTHING;
