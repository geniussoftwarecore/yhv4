# دليل البدء السريع - Windows

## للمستخدمين المتقدمين

إذا كان لديك خبرة مسبقة مع Docker و Flutter، يمكنك اتباع هذه الخطوات السريعة:

### المتطلبات الأساسية ✅

- [x] Windows 10/11 مع WSL 2
- [x] Docker Desktop
- [x] Flutter SDK
- [x] Git for Windows

### خطوات التشغيل السريع ⚡

```cmd
# 1. استنساخ المشروع
git clone <repository-url> yaman_workshop_system
cd yaman_workshop_system

# 2. إعداد Backend
cd backend
copy .env.example .env
# تحرير ملف .env حسب الحاجة

# 3. تشغيل الخدمات الخلفية
docker-compose up --build -d

# 4. تشغيل Frontend (في طرفية جديدة)
cd ..\frontend\yaman_hybrid_flutter_app
flutter pub get
flutter run -d chrome
```

### التحقق من التشغيل ✓

```cmd
# حالة الحاويات
docker-compose ps

# السجلات
docker-compose logs -f

# اختبار API
curl http://localhost:8001/docs
```

### نقاط الوصول 🌐

| الخدمة | العنوان | الوصف |
|--------|---------|-------|
| Frontend | http://localhost:5173 | الواجهة الأمامية |
| API Docs | http://localhost:8001/docs | وثائق API |
| Database | localhost:5432 | PostgreSQL |
| Monitoring | http://localhost:9090 | Prometheus |
| Dashboard | http://localhost:3001 | Grafana |

### بيانات الدخول 🔑

- **البريد الإلكتروني**: admin@yaman-workshop.com
- **كلمة المرور**: admin123

### أوامر مفيدة 🛠️

```cmd
# إيقاف الخدمات
docker-compose down

# إعادة التشغيل
docker-compose restart

# تنظيف النظام
docker system prune

# تحديث التبعيات
flutter pub upgrade
```

---

## للمبتدئين

إذا كنت جديداً على Docker أو Flutter، يرجى اتباع **الدليل الشامل** في ملف `windows_user_guide.md` للحصول على شرح مفصل لكل خطوة.

---

**نصيحة**: احتفظ بهذا الدليل مرجعاً سريعاً للاستخدام اليومي!
