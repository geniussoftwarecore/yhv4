@echo off
:: ====================================================================
:: سكريبت تشغيل نظام إدارة ورش يمن الهجين - Windows
:: الإصدار 2.0 - نوفمبر 2024
:: ====================================================================

title نظام إدارة ورش يمن الهجين - إعداد تلقائي

echo.
echo ====================================================================
echo                نظام إدارة ورش يمن الهجين
echo                     الإصدار 2.0
echo ====================================================================
echo.

:: التحقق من صلاحيات المسؤول
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [خطأ] يجب تشغيل هذا السكريبت كمسؤول
    echo انقر بالزر الأيمن على الملف واختر "Run as administrator"
    pause
    exit /b 1
)

echo [معلومات] بدء عملية الإعداد التلقائي...
echo.

:: التحقق من وجود Docker
echo [1/6] التحقق من Docker...
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [خطأ] Docker غير مثبت أو غير متاح
    echo يرجى تثبيت Docker Desktop من: https://www.docker.com/products/docker-desktop
    pause
    exit /b 1
) else (
    echo [✓] Docker متاح
)

:: التحقق من وجود Docker Compose
echo [2/6] التحقق من Docker Compose...
docker-compose --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [خطأ] Docker Compose غير متاح
    pause
    exit /b 1
) else (
    echo [✓] Docker Compose متاح
)

:: التحقق من وجود Flutter
echo [3/6] التحقق من Flutter...
flutter --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [تحذير] Flutter غير مثبت أو غير متاح
    echo سيتم تشغيل الخدمات الخلفية فقط
    set FLUTTER_AVAILABLE=0
) else (
    echo [✓] Flutter متاح
    set FLUTTER_AVAILABLE=1
)

:: إنشاء ملف .env إذا لم يكن موجوداً
echo [4/6] إعداد متغيرات البيئة...
if not exist ".env" (
    if exist ".env.example" (
        copy ".env.example" ".env" >nul
        echo [✓] تم إنشاء ملف .env من المثال
    ) else (
        echo [تحذير] ملف .env.example غير موجود
        echo سيتم إنشاء ملف .env أساسي
        (
            echo POSTGRES_DB=yaman_workshop_db
            echo POSTGRES_USER=yaman_user
            echo POSTGRES_PASSWORD=yaman_password_2024
            echo JWT_SECRET_KEY=your_super_secret_jwt_key_here_12345
            echo SIGNATURE_ENCRYPTION_KEY=your_super_secret_signature_key_54321
            echo SMTP_HOST=smtp.gmail.com
            echo SMTP_PORT=587
            echo SMTP_USERNAME=your_email@gmail.com
            echo SMTP_PASSWORD=your_google_app_password
            echo FROM_EMAIL=noreply@yaman-workshop.com
            echo OPENAI_API_KEY=your_openai_api_key
        ) > .env
        echo [✓] تم إنشاء ملف .env أساسي
    )
) else (
    echo [✓] ملف .env موجود
)

:: إيقاف الحاويات السابقة (إن وجدت)
echo [5/6] إيقاف الحاويات السابقة...
docker-compose down >nul 2>&1

:: بناء وتشغيل الحاويات
echo [6/6] بناء وتشغيل الخدمات الخلفية...
echo هذا قد يستغرق بعض الوقت في المرة الأولى...
docker-compose up --build -d

if %errorlevel% neq 0 (
    echo [خطأ] فشل في تشغيل الخدمات الخلفية
    echo يرجى مراجعة الأخطاء أعلاه
    pause
    exit /b 1
)

echo.
echo [✓] تم تشغيل الخدمات الخلفية بنجاح!
echo.

:: عرض حالة الخدمات
echo ====================================================================
echo                        حالة الخدمات
echo ====================================================================
docker-compose ps

echo.
echo ====================================================================
echo                      معلومات الوصول
echo ====================================================================
echo.
echo الخدمات الخلفية:
echo   - API Gateway: http://localhost
echo   - وثائق API: http://localhost:8001/docs
echo   - قاعدة البيانات: localhost:5432
echo   - مراقبة النظام: http://localhost:9090
echo   - لوحة المراقبة: http://localhost:3001
echo.
echo بيانات الدخول الافتراضية:
echo   - البريد الإلكتروني: admin@yaman-workshop.com
echo   - كلمة المرور: admin123
echo.

:: تشغيل Flutter إذا كان متاحاً
if %FLUTTER_AVAILABLE%==1 (
    echo هل تريد تشغيل الواجهة الأمامية الآن؟ (y/n)
    set /p choice=
    if /i "%choice%"=="y" (
        echo.
        echo تشغيل الواجهة الأمامية...
        echo سيتم فتح نافذة جديدة للواجهة الأمامية
        start cmd /k "cd frontend\yaman_hybrid_flutter_app && flutter pub get && flutter run -d chrome"
    )
) else (
    echo.
    echo [معلومات] لتشغيل الواجهة الأمامية لاحقاً:
    echo 1. افتح طرفية جديدة
    echo 2. cd frontend\yaman_hybrid_flutter_app
    echo 3. flutter pub get
    echo 4. flutter run -d chrome
)

echo.
echo ====================================================================
echo                    أوامر مفيدة للصيانة
echo ====================================================================
echo.
echo لعرض سجلات الخدمات:
echo   docker-compose logs -f
echo.
echo لإيقاف الخدمات:
echo   docker-compose down
echo.
echo لإعادة تشغيل الخدمات:
echo   docker-compose restart
echo.
echo لعرض حالة الخدمات:
echo   docker-compose ps
echo.

echo [✓] تم الانتهاء من الإعداد بنجاح!
echo يمكنك الآن استخدام النظام
echo.
pause
