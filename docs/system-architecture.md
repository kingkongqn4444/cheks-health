# Cheks Health Ecosystem - System Architecture

**Version:** v0.1.0
**Last Updated:** 2026-04-26
**Status:** Phase 1 Implementation (Code Complete)

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                        CLIENT LAYER                             │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌─────────────────────────┐      ┌──────────────────────────┐ │
│  │   Flutter User App      │      │  Flutter Technician App  │ │
│  │  (6 screens + more)     │      │   (Booking tracking)     │ │
│  │                         │      │                          │ │
│  │  ├─ Onboarding         │      │  ├─ Auth                 │ │
│  │  ├─ Authentication     │      │  ├─ Active Bookings      │ │
│  │  ├─ Dashboard          │      │  ├─ Map Tracking         │ │
│  │  ├─ Health Metrics     │      │  ├─ Profile              │ │
│  │  ├─ Profile            │      │  └─ Settings             │ │
│  │  └─ Settings           │      │                          │ │
│  └─────────────────────────┘      └──────────────────────────┘ │
│           │ HTTPS + WebSocket          │                       │
└───────────┼──────────────────────────────┼───────────────────────┘
            │                              │
            ├──────────────────┬───────────┘
            │                  │
            ▼                  ▼
        ┌─────────────────────────────────────────────────────┐
        │         API GATEWAY / LOAD BALANCER                 │
        │         (AWS ALB / CloudFront)                      │
        └──────────────────────┬──────────────────────────────┘
                               │
        ┌──────────────────────┴──────────────────────────┐
        │                                                │
        ▼                                                ▼
┌───────────────────────────────┐       ┌───────────────────────────┐
│     NestJS Backend            │       │   Next.js Admin Dashboard │
│  (Modular Monolith)           │       │  (Post-Phase 1)           │
│                               │       │                           │
│  Modules:                     │       │  Features:                │
│  ├─ Auth (verify Firebase)    │       │  ├─ User Management      │
│  ├─ Users (profile CRUD)      │       │  ├─ Analytics            │
│  ├─ Health-Metrics (CRUD)     │       │  ├─ Threshold Config     │
│  ├─ Family (Phase 2)          │       │  ├─ Lab Results          │
│  ├─ Booking (Phase 2)         │       │  └─ System Monitoring    │
│  ├─ Payment (Phase 3)         │       │                           │
│  ├─ Notification (Phase 2)    │       │                           │
│  ├─ Lab-Results (Phase 4)     │       │                           │
│  └─ Admin (Phase 4)           │       │                           │
│                               │       │                           │
│  Infrastructure:              │       │  Tech: Next.js, React     │
│  ├─ Guards (Auth, Roles)      │       │  ├─ PostgreSQL queries    │
│  ├─ Interceptors             │       │  └─ Admin Auth (JWT)      │
│  ├─ Exception Filters         │       │                           │
│  ├─ Validation (DTOs)         │       │                           │
│  └─ Logging                   │       │                           │
└───────────┬─────────────────────┘       └───────────────────────────┘
            │
    ┌───────┴────────┬─────────────────┬──────────────┐
    │                │                 │              │
    ▼                ▼                 ▼              ▼
┌──────────────┐ ┌──────────────┐ ┌─────────────┐ ┌──────────────┐
│ PostgreSQL   │ │    Redis     │ │  AWS S3     │ │ Firebase Auth│
│  (RDS)       │ │ (ElastiCache)│ │  (Uploads)  │ │   (OTP)      │
│              │ │              │ │             │ │              │
│ Tables:      │ │ ├─ Cache     │ │ Buckets:    │ │ Integration: │
│ ├─ users     │ │ ├─ Sessions  │ │ ├─ avatars  │ │ Phone Auth   │
│ ├─ metric_   │ │ ├─ Queue     │ │ ├─ reports  │ │ OTP          │
│ │ evaluations│ │ └─ RT Socket │ │ └─ labs     │ │ Admin SDK    │
│ ├─ health_   │ │              │ │             │ │              │
│ │ metrics    │ │ Adapter:     │ │ Features:   │ │ Rate limits: │
│ │ (partitioned)                 │ ├─ Lifecycle│ │ 10K/month    │
│ ├─ bookings  │ │ Socket.IO    │ │ ├─ Encryption                │
│ ├─ payments  │ │              │ │ └─ CDN ready                 │
│ └─ labs      │ │              │ │             │ │              │
│              │ │              │ │             │ │              │
│ Partitioning:│ │              │ │             │ │              │
│ health_     │ │              │ │             │ │              │
│ metrics by  │ │              │ │             │ │              │
│ month       │ │              │ │             │ │              │
└──────────────┘ └──────────────┘ └─────────────┘ └──────────────┘
```

---

## Component Details

### 1. Flutter Client Layer

#### User App Structure
```
user_app/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── core/
│   │   ├── di/                      # Dependency injection
│   │   ├── routing/                 # Navigation routes
│   │   └── theme/                   # App theme (inherited from cheks_ui)
│   ├── features/
│   │   ├── auth/
│   │   │   ├── screens/             # Login, register screens
│   │   │   ├── controllers/         # State management (Riverpod)
│   │   │   └── models/              # Local DTOs
│   │   ├── dashboard/
│   │   │   ├── screens/             # Dashboard view
│   │   │   ├── controllers/         # Metric state
│   │   │   └── widgets/             # Metric cards
│   │   ├── health_metrics/
│   │   │   ├── screens/             # Add metric, list, detail
│   │   │   ├── controllers/
│   │   │   └── models/
│   │   ├── profile/
│   │   │   ├── screens/
│   │   │   ├── controllers/
│   │   │   └── models/
│   │   └── onboarding/
│   │       ├── screens/
│   │       └── models/
│   └── pubspec.yaml
```

#### Shared Packages
1. **cheks_core**: Models, enums, utils (shared across both apps)
2. **cheks_api**: HTTP client, API models, interceptors
3. **cheks_auth**: Firebase wrapper, auth state
4. **cheks_ui**: Design system, components, theme
5. **cheks_health_charts**: Chart components, visualizations

#### Key Libraries
- **State Management**: Riverpod (reactive)
- **HTTP Client**: Dio with interceptors
- **Auth**: Firebase Auth (phone OTP)
- **Storage**: flutter_secure_storage (encrypted tokens)
- **Localization**: intl (Vietnamese)
- **Charts**: fl_chart (metric visualization)

---

### 2. NestJS Backend

#### Modular Architecture
```
backend/
├── src/
│   ├── main.ts                      # Application entry
│   ├── app.module.ts                # Root module
│   ├── modules/
│   │   ├── auth/                    # Authentication & authorization
│   │   │   ├── auth.module.ts
│   │   │   ├── auth.controller.ts   # POST /auth/register, /login, /refresh
│   │   │   ├── auth.service.ts
│   │   │   ├── firebase-auth.guard.ts
│   │   │   ├── roles.guard.ts
│   │   │   └── dto/
│   │   │       ├── register.dto.ts
│   │   │       └── login.dto.ts
│   │   │
│   │   ├── users/                   # User profile management
│   │   │   ├── users.module.ts
│   │   │   ├── users.controller.ts  # GET /users/me, PATCH, POST avatar
│   │   │   ├── users.service.ts
│   │   │   └── dto/
│   │   │       ├── create-user.dto.ts
│   │   │       └── update-user.dto.ts
│   │   │
│   │   ├── health-metrics/          # Health metrics CRUD
│   │   │   ├── health-metrics.module.ts
│   │   │   ├── health-metrics.controller.ts
│   │   │   │   # POST /health-metrics (record)
│   │   │   │   # GET /health-metrics (query)
│   │   │   │   # GET /health-metrics/latest
│   │   │   ├── health-metrics.service.ts
│   │   │   ├── evaluation.service.ts # Rule-based evaluation
│   │   │   └── dto/
│   │   │       └── create-metric.dto.ts
│   │   │
│   │   ├── family/                  # Phase 2
│   │   ├── booking/                 # Phase 2
│   │   ├── payment/                 # Phase 3
│   │   ├── notification/            # Phase 2
│   │   ├── file-storage/            # S3 integration
│   │   ├── lab-results/             # Phase 4
│   │   └── admin/                   # Phase 4
│   │
│   ├── common/
│   │   ├── decorators/              # @CurrentUser, @Roles
│   │   ├── guards/                  # Auth guards
│   │   ├── interceptors/            # Response transform, logging
│   │   ├── pipes/                   # Validation
│   │   └── filters/                 # Exception handling
│   │
│   ├── config/
│   │   ├── database.config.ts       # TypeORM/Prisma
│   │   ├── redis.config.ts
│   │   ├── aws.config.ts
│   │   ├── firebase.config.ts
│   │   └── jwt.config.ts
│   │
│   └── utils/
│       ├── logger.ts
│       └── error-handler.ts
│
├── prisma/
│   ├── schema.prisma                # Data model
│   ├── seed.ts                      # Database seeding
│   └── migrations/
│       └── init.sql                 # Initial schema
│
├── test/
├── docker-compose.yml               # Local PG + Redis
└── Dockerfile                       # Production image
```

#### Auth Flow (Phase 1)
```
1. Flutter App
   ├─ Show phone input
   ├─ Send to Firebase Auth
   └─ Receive Firebase ID Token + Refresh Token

2. POST /auth/register
   ├─ Body: { firebaseToken, profile: { name, dob, gender, phone } }
   ├─ FirebaseAuthGuard: Verify token with Firebase Admin SDK
   ├─ Extract firebase_uid from token
   ├─ Create user in PostgreSQL
   ├─ Generate JWT (15min access + 7day refresh)
   └─ Return: { accessToken, refreshToken, user: {...} }

3. POST /auth/login
   ├─ Body: { firebaseToken }
   ├─ Verify Firebase token
   ├─ Find user by firebase_uid
   ├─ Regenerate JWT tokens
   └─ Return: { accessToken, refreshToken, user }

4. POST /auth/refresh
   ├─ Body: { refreshToken }
   ├─ Verify refresh token signature
   ├─ Issue new access token
   └─ Return: { accessToken }

5. All Requests (except auth endpoints)
   ├─ Include: Authorization: Bearer {accessToken}
   ├─ FirebaseAuthGuard validates JWT
   ├─ Extract user_id from JWT
   └─ Inject into @CurrentUser() decorator
```

#### Health Metrics Evaluation Flow
```
POST /health-metrics { type: 'blood_pressure', value: {...}, ... }
  │
  ├─ Validate input (DTO validation)
  │
  ├─ evaluation.service.evaluate(type, value)
  │   ├─ Fetch thresholds from metric_evaluations table
  │   ├─ Apply rules: if value < danger_min → 'danger'
  │   │               if value < warning_min → 'warning'
  │   │               else → 'good'
  │   └─ Return: 'good' | 'warning' | 'danger'
  │
  ├─ Save to health_metrics (auto-partitioned)
  │
  └─ Return: { id, metric_type, value, evaluation, measured_at }
```

---

### 3. Database Schema (Phase 1)

#### Users Table
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  firebase_uid VARCHAR(128) UNIQUE NOT NULL,    -- Firebase UID
  phone VARCHAR(15) UNIQUE NOT NULL,            -- Unique phone
  full_name VARCHAR(100) NOT NULL,
  date_of_birth DATE,
  gender VARCHAR(10),                           -- male, female, other
  province VARCHAR(50),                         -- Vietnamese province
  district VARCHAR(50),                         -- Vietnamese district
  email VARCHAR(255),
  avatar_url TEXT,                              -- S3 URL
  role VARCHAR(20) DEFAULT 'patient',           -- patient, technician, admin
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  
  INDEX idx_firebase_uid (firebase_uid),
  INDEX idx_phone (phone)
);
```

#### Metric Evaluations Table
```sql
CREATE TABLE metric_evaluations (
  id SERIAL PRIMARY KEY,
  metric_type VARCHAR(30) UNIQUE NOT NULL,     -- blood_pressure, heart_rate, etc.
  unit VARCHAR(20) NOT NULL,                   -- mmHg, bpm, kg/m², etc.
  good_min DECIMAL(10, 2),
  good_max DECIMAL(10, 2),
  warning_min DECIMAL(10, 2),
  warning_max DECIMAL(10, 2),
  danger_min DECIMAL(10, 2),
  danger_max DECIMAL(10, 2),
  description_vi TEXT,                         -- Vietnamese description
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### Health Metrics Table (Partitioned by Month)
```sql
CREATE TABLE health_metrics (
  id UUID DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  metric_type VARCHAR(30) NOT NULL,            -- Enforced via FK check
  value JSONB NOT NULL,                        -- Flexible schema: {"systolic": 120, "diastolic": 80}
  evaluation VARCHAR(10),                      -- good, warning, danger
  note TEXT,                                   -- User note
  attachment_url TEXT,                         -- S3 URL for images
  tags TEXT[] DEFAULT '{}',                    -- ['exercise', 'fasting']
  measured_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (id, measured_at)
) PARTITION BY RANGE (measured_at);

-- Monthly partitions (auto-created or manually managed)
CREATE TABLE health_metrics_2026_04 PARTITION OF health_metrics
  FOR VALUES FROM ('2026-04-01') TO ('2026-05-01');
CREATE TABLE health_metrics_2026_05 PARTITION OF health_metrics
  FOR VALUES FROM ('2026-05-01') TO ('2026-06-01');
-- ... continue for future months

-- Indexes for fast queries
CREATE INDEX idx_health_metrics_user_type_date
  ON health_metrics (user_id, metric_type, measured_at DESC);
CREATE INDEX idx_health_metrics_evaluation
  ON health_metrics (evaluation) WHERE evaluation IS NOT NULL;
```

#### Indexes Strategy
- **user_id + metric_type + measured_at**: Fastest for "get all metrics for user of type X since date Y"
- **evaluation**: For dashboards filtering danger metrics
- **measured_at**: For time-range queries across all users (admin)

---

### 4. Data Structures (Phase 1)

#### HealthMetricValue (JSONB)
```typescript
// Blood Pressure
{
  "systolic": 120,
  "diastolic": 80,
  "heart_rate": 72
}

// Heart Rate
{
  "value": 72,
  "irregularity_detected": false
}

// BMI
{
  "height_cm": 175,
  "weight_kg": 70,
  "calculated_bmi": 22.86
}

// Glucose
{
  "value": 95,
  "fasting": true,
  "measurement_type": "capillary"
}
```

#### JWT Payload
```typescript
{
  "sub": "user-uuid",
  "firebase_uid": "firebase-uid",
  "phone": "+84978xxx",
  "role": "patient",
  "iat": 1640000000,
  "exp": 1640900000,      // 15 min from issue
  "type": "access"
}
```

---

### 5. API Endpoints (Phase 1)

#### Authentication
```
POST /auth/register
  Body: { firebaseToken, profile: { phone, full_name, dob, gender, province, district } }
  Response: { accessToken, refreshToken, user }

POST /auth/login
  Body: { firebaseToken }
  Response: { accessToken, refreshToken, user }

POST /auth/refresh
  Body: { refreshToken }
  Response: { accessToken }
```

#### Users
```
GET /users/me
  Headers: Authorization: Bearer {token}
  Response: { id, phone, full_name, avatar_url, ... }

PATCH /users/me
  Body: { full_name, date_of_birth, gender, province, district }
  Response: { ...updated user }

POST /users/me/avatar
  Body: FormData(file)
  Response: { avatar_url }
```

#### Health Metrics
```
POST /health-metrics
  Body: { metric_type, value, note?, tags?, attachment_url? }
  Response: { id, metric_type, evaluation, measured_at }

GET /health-metrics?type={metric_type}&from={ISO}&to={ISO}&limit={20}
  Response: [{ id, metric_type, value, evaluation, measured_at }, ...]

GET /health-metrics/latest
  Response: { blood_pressure: {...}, heart_rate: {...}, ... }
```

---

### 6. Security Architecture

#### Token Flow
```
┌─────────────────────┐
│   Flutter App       │
├─────────────────────┤
│ Secure Storage:     │
│ - Access Token      │ ────────────────────┐
│ - Refresh Token     │                      │
│ - User ID           │                      │
└─────────────────────┘                      │
        │                                    │
        │ HTTPS + TLS 1.3                    │
        │                                    ▼
        │          ┌─────────────────────────────────────────┐
        │          │     NestJS Backend                      │
        │          ├─────────────────────────────────────────┤
        │          │ FirebaseAuthGuard                       │
        │          │  ├─ Extract token from header          │
        │          │  ├─ Verify JWT signature               │
        │          │  ├─ Check token expiry                 │
        │          │  ├─ Extract user_id                    │
        │          │  └─ Inject into @CurrentUser()         │
        │          │                                         │
        │          │ RolesGuard (before handler)             │
        │          │  ├─ Check @Roles decorator             │
        │          │  └─ Verify user.role matches           │
        │          │                                         │
        │          │ Handler (business logic)                │
        │          │  └─ Access via currentUser param        │
        │          └─────────────────────────────────────────┘
        │                      │
        │                      │ Database query scoped to user_id
        │                      │
        │                      ▼
        │          ┌─────────────────────┐
        │          │   PostgreSQL        │
        └─────────→│ (Row-level security │
                   │  ready for Phase 2) │
                   └─────────────────────┘
```

#### Validation Layers
```
Request
  ├─ HTTP method check (NestJS router)
  ├─ Route parameter validation (Joi)
  ├─ DTO class validation (class-validator)
  │  └─ @IsNotEmpty, @IsEmail, @Min, @Max, etc.
  ├─ FirebaseAuthGuard (JWT verification)
  ├─ RolesGuard (authorization)
  ├─ Business logic (service layer)
  └─ Database constraints (unique, check, FK)
```

---

### 7. Error Handling

#### Exception Filter
```typescript
// All exceptions caught globally
@Catch()
export class GlobalExceptionFilter implements ExceptionFilter {
  catch(exception: Exception, host: ArgumentsHost) {
    // Transform to standardized error response
    // {
    //   success: false,
    //   error: {
    //     code: 'INVALID_INPUT',
    //     message: 'Validation failed',
    //     details: [...]
    //   }
    // }
  }
}
```

#### Error Codes (Phase 1)
- `INVALID_INPUT`: DTO validation failed
- `UNAUTHORIZED`: Missing or invalid token
- `FORBIDDEN`: Insufficient permissions
- `NOT_FOUND`: Resource not found
- `CONFLICT`: Unique constraint violation (phone, firebase_uid)
- `INTERNAL_SERVER_ERROR`: Unexpected error

---

### 8. Deployment Architecture

```
┌──────────────────────────────────────────────────────┐
│            AWS Region: ap-southeast-1                │
├──────────────────────────────────────────────────────┤
│                                                      │
│  ┌────────────────────────────────────────────────┐ │
│  │  CloudFront CDN (Static Assets + API Caching) │ │
│  └────────────────────┬───────────────────────────┘ │
│                       │                             │
│  ┌────────────────────▼───────────────────────────┐ │
│  │  AWS Application Load Balancer (ALB)           │ │
│  │  ├─ HTTPS (TLS 1.3)                            │ │
│  │  ├─ HTTP/2                                     │ │
│  │  └─ Auto-scaling                               │ │
│  └────────────────────┬───────────────────────────┘ │
│                       │                             │
│  ┌────────────────────▼───────────────────────────┐ │
│  │  ECS Fargate Cluster (Backend Containers)      │ │
│  │  ├─ Task CPU: 512 CPU units                    │ │
│  │  ├─ Task Memory: 1GB                           │ │
│  │  ├─ Min tasks: 2                               │ │
│  │  ├─ Max tasks: 10 (auto-scale on CPU >70%)     │ │
│  │  └─ Task subnet: Private                       │ │
│  └────────────────────┬───────────────────────────┘ │
│                       │                             │
│  ┌────────────────────┴───────────────────────────┐ │
│  │                                                │ │
│  ▼                    ▼                           ▼ │
│ ┌──────────┐    ┌──────────┐     ┌──────────────┐ │
│ │   RDS    │    │  Redis   │     │  S3 Bucket   │ │
│ │ PostgreSQL   │ (ElastiCache   │  (Uploads)    │ │
│ │ db.t3.medium │ cache.t3.micro │                │ │
│ │ Multi-AZ     │ 1GB RAM        │  Lifecycle:   │ │
│ │ Encrypted    │ Replication    │  ├─ Avatars  │ │
│ │ Automated    │ Cluster mode   │  ├─ Reports  │ │
│ │ backups      │                │  └─ Labs     │ │
│ └──────────┘    └──────────┘     └──────────────┘ │
│                                                    │
│  ┌────────────────────────────────────────────────┐ │
│  │  CloudWatch Logging + Monitoring                │ │
│  │  ├─ Application logs                            │ │
│  │  ├─ Container logs                              │ │
│  │  ├─ Performance metrics                         │ │
│  │  └─ Alerts (CPU, memory, error rate)            │ │
│  └────────────────────────────────────────────────┘ │
│                                                      │
└──────────────────────────────────────────────────────┘
```

---

## Data Flow Diagram

```
User registers via phone OTP
  │
  ├─ Flutter sends phone to Firebase Auth
  │  └─ Firebase sends OTP via SMS
  │
  ├─ User enters OTP
  │  └─ Firebase verifies and returns ID Token
  │
  ├─ Flutter calls POST /auth/register with ID Token
  │
  ├─ Backend FirebaseAuthGuard verifies token
  │  └─ Extract firebase_uid from token
  │
  ├─ Backend creates user in PostgreSQL
  │  └─ Generate JWT tokens
  │
  ├─ Flutter receives JWT tokens
  │  └─ Store securely in flutter_secure_storage
  │
  └─ User navigates to dashboard
     │
     ├─ Flutter calls GET /health-metrics/latest
     │  └─ Attach JWT in Authorization header
     │
     ├─ Backend validates JWT
     │  └─ Extract user_id
     │
     ├─ Query health_metrics table scoped to user_id
     │  └─ Database returns latest metrics per type
     │
     └─ Flutter renders dashboard with cards
        └─ Color-coded by evaluation (good/warning/danger)
```

---

## Scaling Strategy

### Phase 1 (Current)
- Single NestJS instance in Fargate
- PostgreSQL db.t3.medium (single AZ for dev)
- Redis cache.t3.micro

### Phase 2-3
- Auto-scaling Fargate (2-5 tasks)
- RDS Multi-AZ for production
- Redis Cluster mode

### Phase 4+
- Read replicas for heavy read queries
- ElastiCache cluster expansion
- Database sharding by user_id (if needed)
- Separate read/write databases

---

## Monitoring & Observability

### Metrics Tracked
- API response time (p50, p95, p99)
- Error rate and types
- Database query time
- Cache hit ratio
- Active concurrent users
- Memory and CPU usage

### Alerts
- Error rate > 1%
- Response time p95 > 500ms
- Database connection pool exhausted
- Redis memory > 80%
- S3 upload failures

---

## Disaster Recovery

### Backup Strategy
- PostgreSQL: Automated daily snapshots (7-day retention)
- S3: Versioning enabled
- Secrets: AWS Secrets Manager with automatic rotation

### RTO/RPO Targets
- RTO: 1 hour (restore from latest snapshot)
- RPO: 1 hour (hourly snapshots)

---

## Future Enhancements (Phase 2+)

- WebSocket for real-time updates
- Message queue (SQS) for async jobs
- Service mesh (Istio) for microservice transition
- Kubernetes migration from Fargate
- Multi-region replication for high availability
