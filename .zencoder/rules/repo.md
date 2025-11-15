---
description: Repository Information Overview
alwaysApply: true
---

# Repository Information Overview

## Repository Summary

Yaman Hybrid Workshop Management System is a comprehensive, modern workshop and vehicle service management solution built using microservices architecture. The system integrates advanced technologies including Flutter for cross-platform frontend, FastAPI for backend services, and PostgreSQL for persistent data storage. It features intelligent service management, work order tracking, AI-assisted support, and real-time communication capabilities.

## Repository Structure

The repository is organized into three main components:

### Main Repository Components

- **Frontend**: Flutter/Dart cross-platform mobile and web application providing user interface for the workshop management system
- **Backend**: Collection of independent Python/FastAPI microservices handling business logic, authentication, data management, and AI features
- **Database**: PostgreSQL initialization scripts, migrations, and schema definitions for the complete system

## Projects

### Flutter Frontend Application

**Configuration File**: rontend/yaman_hybrid_flutter_app/pubspec.yaml

#### Language & Runtime

**Language**: Dart
**Dart SDK Version**: >=3.9.0 <4.0.0
**Build System**: Flutter build system
**Package Manager**: Pub (Dart package manager)

#### Project Structure

The Flutter application uses Clean Architecture with feature-based structure:
- lib/core/: Constants, theme, and utilities
- lib/features/: Feature modules (auth, dashboard, users, work_orders, chat, ai_assistant, reports)
- lib/shared/: Reusable widgets, models, and services
- lib/l10n/: Internationalization (Arabic as main locale)
- ssets/: Images, icons, animations, and fonts

#### Dependencies

**Main Dependencies**:
- cupertino_icons: ^1.0.2 (iOS-style icons)
- http: ^1.2.1 & dio: ^5.4.0 (HTTP networking)
- google_fonts: ^6.1.0 (Typography)
- flutter_svg: ^2.0.9 (SVG rendering)
- cached_network_image: ^3.3.0 (Image caching)
- provider: ^6.1.1 & riverpod: ^2.4.9 (State management)
- go_router: ^12.1.3 (Navigation and routing)
- shared_preferences: ^2.2.2 & hive: ^2.2.3 (Local storage)
- intl: ^0.20.2 (Internationalization)
- jwt_decoder: ^2.0.1 (JWT authentication)
- web_socket_channel: ^2.4.0 (Real-time chat)
- local_auth: ^2.1.8 (Biometric authentication)
- connectivity_plus: ^5.0.0 (Network connectivity)

**Development Dependencies**:
- flutter_test (Built-in testing framework)
- flutter_lints: ^3.0.0 (Code analysis)
- hive_generator: ^2.0.1 (Code generation for Hive)
- build_runner: ^2.4.7 (Build system)
- mockito: ^5.4.4 (Testing mocks)

#### Build & Installation

`ash
# Get dependencies
flutter pub get

# Build runner for code generation
dart run build_runner build

# Build for different platforms
flutter build apk           # Android APK
flutter build ios           # iOS application
flutter build web           # Web version
flutter build windows       # Windows desktop
flutter build linux         # Linux desktop
flutter build macos         # macOS desktop

# Run in development
flutter run
`

#### Testing

**Framework**: flutter_test
**Test Location**: 	est/ directory
**Naming Convention**: Files ending with _test.dart
**Run Command**:
`ash
flutter test
flutter test --coverage    # With coverage report
`

### Backend Microservices

The backend consists of 8 independent FastAPI services running on Python 3.11+, coordinated through Docker Compose:

#### Shared Backend Configuration

**Language**: Python 3.11+
**Build System**: Docker with docker-compose orchestration
**Package Manager**: pip
**Web Framework**: FastAPI 0.104+
**ASGI Server**: Uvicorn 0.24.0+

**Database**: PostgreSQL 13 (postgres:13-alpine)
**Cache Layer**: Redis 7 (redis:7-alpine)
**API Gateway**: Nginx (nginx:alpine)

#### Core Dependencies (All Services)

`
fastapi==0.104.1
uvicorn[standard]==0.24.0
sqlalchemy==2.0.23
psycopg2-binary==2.9.9
pydantic==2.5.0
python-jose[cryptography]==3.3.0
passlib[bcrypt]==1.7.4
httpx==0.25.2
python-dotenv==1.0.0
pytest==7.4.3
pytest-asyncio==0.21.1
`

#### Individual Microservices

##### 1. User Management Service (Port 8001)
**Directory**: ackend/services/user_management/
**Functionality**: Authentication, user profiles, role management, permissions
**Main File**: main.py
**Entry Point**: uvicorn main:app --host 0.0.0.0 --port 8001
**Additional Deps**: email-validator==2.1.0

##### 2. Service Catalog Service (Port 8002)
**Directory**: ackend/services/service_catalog/
**Functionality**: Service catalog management, service definitions, pricing
**Main File**: main.py
**Entry Point**: uvicorn main:app --host 0.0.0.0 --port 8002

##### 3. Work Order Management Service (Port 8003)
**Directory**: ackend/services/work_order_management/
**Functionality**: Work order creation, tracking, phase management, task scheduling
**Main File**: main.py (27KB - complex logic including phase_1_2_handler.py)
**Entry Point**: uvicorn main:app --host 0.0.0.0 --port 8003

##### 4. Chat Service (Port 8004)
**Directory**: ackend/services/chat/
**Functionality**: Real-time messaging between users, chat history
**Main File**: main.py
**Entry Point**: uvicorn main:app --host 0.0.0.0 --port 8004

##### 5. AI Chatbot Service (Port 8005)
**Directory**: ackend/services/ai_chatbot/
**Functionality**: AI-powered chat assistance, intelligent responses
**Main File**: main.py
**Entry Point**: uvicorn main:app --host 0.0.0.0 --port 8005
**Additional Deps**: openai==1.3.0

##### 6. Reporting Service (Port 8006)
**Directory**: ackend/services/reporting/
**Functionality**: Report generation, analytics, data insights
**Main File**: main.py
**Entry Point**: uvicorn main:app --host 0.0.0.0 --port 8006

##### 7. Inspection Service
**Directory**: ackend/services/inspection_service/
**Functionality**: Vehicle inspection management, defect tracking
**Main File**: main.py (16KB)

##### 8. Quotes Service
**Directory**: ackend/services/quotes_service/
**Functionality**: Quote generation, pricing calculations
**Main File**: main.py (18KB)

#### Docker Configuration

**Docker Compose Files**:
- ackend/docker-compose.yml - Main orchestration file
- ackend/docker-compose.override.yml - Development overrides

**Services Configuration**:
- Each service runs in a separate container with isolated volume mounting
- All services connected through yaman_network bridge network
- Health checks implemented for database and cache services
- Automatic service restart on failure

**Image Building**:
`ash
docker-compose build              # Build all services
docker-compose up -d              # Start all services
docker-compose down               # Stop all services
`

**Database**:
- PostgreSQL container with initialization from scripts in database/init-scripts/
- Persistent volume: postgres_data
- Port mapping: 5433:5432
- Init scripts: 01-init-database.sql, 02-ai-integration-schema.sql, 03-work-orders.sql, 04-chat-system.sql, 05-workflow-enhancements.sql

#### Build & Installation

`ash
# Setup (Windows)
backend\setup-windows.bat

# Setup (Linux)
bash backend/setup-linux.sh

# Build and start services
docker-compose build
docker-compose up -d

# Check logs
docker-compose logs -f [service_name]

# Stop services
docker-compose down
`

#### Testing

**Framework**: pytest with pytest-asyncio, pytest-cov
**Test Location**: Test files typically in service directories
**Naming Convention**: 	est_*.py or *_test.py
**Run Command**:
`ash
pytest                           # Run all tests
pytest --cov                     # With coverage report
pytest -v                        # Verbose output
`

### Database Component

**Type**: PostgreSQL SQL initialization scripts and schemas

#### Specification & Tools

**Database System**: PostgreSQL 13+
**Version**: Schema version aligned with backend services
**Required Tools**: psql (PostgreSQL client), Docker

#### Key Resources

**Main Files**:
- database/init-scripts/01-init-database.sql - Core database initialization
- database/init-scripts/01-enhanced-database-schema.sql - Enhanced schema definitions
- database/init-scripts/02-ai-integration-schema.sql - AI/chatbot tables
- database/init-scripts/02-service-catalog.sql - Service catalog schema
- database/init-scripts/03-work-orders.sql - Work order management tables
- database/init-scripts/04-chat-system.sql - Chat system tables
- database/init-scripts/05-workflow-enhancements.sql - Workflow enhancements

**Configuration Structure**:
- Hierarchical schema organization for different system components
- Foreign key relationships between tables
- Indexes for performance optimization

#### Usage & Operations

**Key Commands**:
`ash
# Backup database
bash database/backups/backup-script.sh

# Restore database
bash database/backups/restore-script.sh

# Database container access
docker exec -it yaman_postgres psql -U [user] -d [database]
`

**Integration Points**:
- All backend services connect via DATABASE_URL environment variable
- Connection pooling managed by SQLAlchemy ORM
- Redis integration for caching layer
