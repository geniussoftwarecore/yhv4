-- ===================================================================
-- مخطط قاعدة البيانات لدعم الذكاء الاصطناعي والتوقيع الإلكتروني
-- ===================================================================

-- جدول جلسات الذكاء الاصطناعي
CREATE TABLE IF NOT EXISTS ai_chat_sessions (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    session_id VARCHAR(100) UNIQUE NOT NULL,
    context_type VARCHAR(50), -- work_order, inspection, general
    context_id INTEGER,
    ai_model VARCHAR(50) DEFAULT 'gpt-3.5-turbo',
    language VARCHAR(10) DEFAULT 'ar',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ended_at TIMESTAMP
);

-- جدول رسائل الذكاء الاصطناعي
CREATE TABLE IF NOT EXISTS ai_chat_messages (
    id SERIAL PRIMARY KEY,
    session_id INTEGER REFERENCES ai_chat_sessions(id) ON DELETE CASCADE,
    role VARCHAR(20) NOT NULL, -- user, assistant, system
    content TEXT NOT NULL,
    tokens_used INTEGER,
    response_time_ms INTEGER,
    confidence_score DECIMAL(3,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول قاعدة المعرفة للذكاء الاصطناعي
CREATE TABLE IF NOT EXISTS ai_knowledge_base (
    id SERIAL PRIMARY KEY,
    category VARCHAR(100) NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    keywords JSONB DEFAULT '[]',
    vehicle_brands JSONB DEFAULT '[]',
    service_types JSONB DEFAULT '[]',
    language VARCHAR(10) DEFAULT 'ar',
    confidence_threshold DECIMAL(3,2) DEFAULT 0.8,
    usage_count INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT true,
    created_by INTEGER REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول التوقيعات الإلكترونية
CREATE TABLE IF NOT EXISTS electronic_signatures (
    id SERIAL PRIMARY KEY,
    document_type VARCHAR(50) NOT NULL, -- quote, work_order, delivery
    document_id INTEGER NOT NULL,
    signer_id INTEGER REFERENCES users(id),
    signer_name VARCHAR(255) NOT NULL,
    signer_email VARCHAR(255),
    signature_data TEXT NOT NULL, -- Base64 encoded signature
    signature_method VARCHAR(50) DEFAULT 'canvas', -- canvas, stylus, biometric
    ip_address INET,
    user_agent TEXT,
    location_data JSONB,
    verification_code VARCHAR(10),
    is_verified BOOLEAN DEFAULT false,
    signed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP
);

-- جدول سجل التوقيعات
CREATE TABLE IF NOT EXISTS signature_audit_log (
    id SERIAL PRIMARY KEY,
    signature_id INTEGER REFERENCES electronic_signatures(id),
    action VARCHAR(50) NOT NULL, -- created, verified, revoked
    performed_by INTEGER REFERENCES users(id),
    reason TEXT,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول قوالب الوثائق
CREATE TABLE IF NOT EXISTS document_templates (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    type VARCHAR(50) NOT NULL, -- quote, work_order, invoice, warranty
    template_data JSONB NOT NULL,
    variables JSONB DEFAULT '[]',
    language VARCHAR(10) DEFAULT 'ar',
    is_default BOOLEAN DEFAULT false,
    is_active BOOLEAN DEFAULT true,
    created_by INTEGER REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول تكامل واتساب
CREATE TABLE IF NOT EXISTS whatsapp_integration (
    id SERIAL PRIMARY KEY,
    phone_number VARCHAR(20) NOT NULL,
    customer_id INTEGER REFERENCES customers(id),
    message_type VARCHAR(50) NOT NULL, -- notification, reminder, quote, status_update
    template_name VARCHAR(100),
    message_content TEXT,
    media_urls JSONB DEFAULT '[]',
    status VARCHAR(20) DEFAULT 'pending', -- pending, sent, delivered, read, failed
    whatsapp_message_id VARCHAR(255),
    error_message TEXT,
    sent_at TIMESTAMP,
    delivered_at TIMESTAMP,
    read_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول تكامل البريد الإلكتروني
CREATE TABLE IF NOT EXISTS email_integration (
    id SERIAL PRIMARY KEY,
    recipient_email VARCHAR(255) NOT NULL,
    customer_id INTEGER REFERENCES customers(id),
    subject VARCHAR(255) NOT NULL,
    body_html TEXT,
    body_text TEXT,
    attachments JSONB DEFAULT '[]',
    email_type VARCHAR(50) NOT NULL, -- quote, invoice, reminder, notification
    status VARCHAR(20) DEFAULT 'pending', -- pending, sent, delivered, bounced, failed
    email_provider VARCHAR(50) DEFAULT 'gmail',
    message_id VARCHAR(255),
    error_message TEXT,
    sent_at TIMESTAMP,
    opened_at TIMESTAMP,
    clicked_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول الأتمتة والقواعد
CREATE TABLE IF NOT EXISTS automation_rules (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    trigger_event VARCHAR(100) NOT NULL, -- work_order_created, service_completed, etc.
    conditions JSONB NOT NULL,
    actions JSONB NOT NULL,
    is_active BOOLEAN DEFAULT true,
    execution_count INTEGER DEFAULT 0,
    last_executed TIMESTAMP,
    created_by INTEGER REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول سجل تنفيذ الأتمتة
CREATE TABLE IF NOT EXISTS automation_execution_log (
    id SERIAL PRIMARY KEY,
    rule_id INTEGER REFERENCES automation_rules(id),
    trigger_data JSONB,
    execution_result JSONB,
    status VARCHAR(20) DEFAULT 'success', -- success, failed, partial
    error_message TEXT,
    execution_time_ms INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول تقييمات العملاء
CREATE TABLE IF NOT EXISTS customer_reviews (
    id SERIAL PRIMARY KEY,
    work_order_id INTEGER REFERENCES work_orders(id),
    customer_id INTEGER REFERENCES customers(id),
    overall_rating INTEGER CHECK (overall_rating >= 1 AND overall_rating <= 5),
    service_quality_rating INTEGER CHECK (service_quality_rating >= 1 AND service_quality_rating <= 5),
    communication_rating INTEGER CHECK (communication_rating >= 1 AND communication_rating <= 5),
    timeliness_rating INTEGER CHECK (timeliness_rating >= 1 AND timeliness_rating <= 5),
    pricing_rating INTEGER CHECK (pricing_rating >= 1 AND pricing_rating <= 5),
    review_text TEXT,
    would_recommend BOOLEAN,
    is_public BOOLEAN DEFAULT true,
    response_from_management TEXT,
    responded_by INTEGER REFERENCES users(id),
    responded_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- جدول الضمانات
CREATE TABLE IF NOT EXISTS warranties (
    id SERIAL PRIMARY KEY,
    work_order_service_id INTEGER REFERENCES work_order_services(id),
    warranty_number VARCHAR(50) UNIQUE NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    coverage_description TEXT,
    terms_conditions TEXT,
    is_active BOOLEAN DEFAULT true,
    claimed_at TIMESTAMP,
    claim_description TEXT,
    claim_resolution TEXT,
    resolved_by INTEGER REFERENCES users(id),
    resolved_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================================================
-- الفهارس لتحسين الأداء
-- ===================================================================

CREATE INDEX IF NOT EXISTS idx_ai_chat_sessions_user_id ON ai_chat_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_ai_chat_sessions_session_id ON ai_chat_sessions(session_id);
CREATE INDEX IF NOT EXISTS idx_ai_knowledge_base_category ON ai_knowledge_base(category);
CREATE INDEX IF NOT EXISTS idx_electronic_signatures_document ON electronic_signatures(document_type, document_id);
CREATE INDEX IF NOT EXISTS idx_whatsapp_integration_phone ON whatsapp_integration(phone_number);
CREATE INDEX IF NOT EXISTS idx_email_integration_recipient ON email_integration(recipient_email);
CREATE INDEX IF NOT EXISTS idx_automation_rules_trigger ON automation_rules(trigger_event);
CREATE INDEX IF NOT EXISTS idx_customer_reviews_work_order ON customer_reviews(work_order_id);
CREATE INDEX IF NOT EXISTS idx_warranties_work_order_service ON warranties(work_order_service_id);

-- ===================================================================
-- المشغلات للتحديث التلقائي
-- ===================================================================

CREATE TRIGGER update_ai_knowledge_base_updated_at BEFORE UPDATE ON ai_knowledge_base FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_document_templates_updated_at BEFORE UPDATE ON document_templates FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_automation_rules_updated_at BEFORE UPDATE ON automation_rules FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ===================================================================
-- بيانات تجريبية لقاعدة المعرفة
-- ===================================================================

INSERT INTO ai_knowledge_base (category, title, content, keywords, language) VALUES
('تشخيص الأعطال', 'صوت غريب من المحرك', 'إذا كان هناك صوت طقطقة من المحرك، قد يكون السبب نقص في زيت المحرك أو تآكل في أجزاء المحرك الداخلية. يُنصح بفحص مستوى الزيت أولاً.', '["صوت", "طقطقة", "محرك", "زيت"]', 'ar'),
('تشخيص الأعطال', 'مشكلة في الفرامل', 'إذا كانت الفرامل تصدر صوت صرير أو تحتاج لضغط أكثر، قد تحتاج فحمات الفرامل للاستبدال أو قد يكون هناك تسريب في سائل الفرامل.', '["فرامل", "صرير", "فحمات", "سائل"]', 'ar'),
('صيانة دورية', 'تغيير زيت المحرك', 'يُنصح بتغيير زيت المحرك كل 5000-7500 كيلومتر حسب نوع الزيت المستخدم. الزيت الصناعي يدوم لفترة أطول من الزيت التقليدي.', '["زيت", "تغيير", "صيانة", "كيلومتر"]', 'ar'),
('نصائح عامة', 'فحص الإطارات', 'يجب فحص ضغط الإطارات شهرياً والتأكد من عدم وجود تآكل غير منتظم. الضغط المناسب يحسن من استهلاك الوقود وعمر الإطار.', '["إطارات", "ضغط", "تآكل", "وقود"]', 'ar')
ON CONFLICT DO NOTHING;

-- إدراج قوالب الوثائق الأساسية
INSERT INTO document_templates (name, type, template_data, variables, language) VALUES
('قالب عرض السعر الأساسي', 'quote', 
'{"header": "عرض سعر", "company_info": true, "customer_info": true, "services_table": true, "terms": true, "signature": true}',
'["customer_name", "vehicle_info", "services", "total_amount", "valid_until"]', 'ar'),
('قالب أمر العمل', 'work_order',
'{"header": "أمر عمل", "work_order_number": true, "customer_info": true, "vehicle_info": true, "services_list": true, "engineer_assignment": true}',
'["work_order_number", "customer_name", "vehicle_info", "services", "assigned_engineers"]', 'ar'),
('قالب شهادة الضمان', 'warranty',
'{"header": "شهادة ضمان", "warranty_number": true, "service_details": true, "coverage": true, "terms": true}',
'["warranty_number", "service_name", "start_date", "end_date", "coverage_details"]', 'ar')
ON CONFLICT DO NOTHING;

-- إدراج قواعد الأتمتة الأساسية
INSERT INTO automation_rules (name, description, trigger_event, conditions, actions) VALUES
('إشعار العميل عند إنشاء أمر عمل', 'إرسال إشعار للعميل عند إنشاء أمر عمل جديد', 'work_order_created',
'{"customer_has_phone": true, "customer_has_email": true}',
'[{"type": "send_whatsapp", "template": "work_order_created"}, {"type": "send_email", "template": "work_order_notification"}]'),
('تذكير بانتهاء الضمان', 'تذكير العميل قبل انتهاء فترة الضمان بأسبوع', 'warranty_expiring',
'{"days_before_expiry": 7}',
'[{"type": "send_notification", "message": "ستنتهي فترة الضمان خلال أسبوع"}]'),
('إشعار المشرف عند اكتمال الخدمات', 'إشعار المشرف عند اكتمال جميع خدمات أمر العمل', 'all_services_completed',
'{"work_order_status": "completed"}',
'[{"type": "send_notification", "recipient": "supervisor", "message": "أمر العمل جاهز للفحص النهائي"}]')
ON CONFLICT DO NOTHING;
