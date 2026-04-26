# Phase 1: Foundation (Month 1-2)

## Context
- [Brainstorm Report](../reports/brainstorm-260426-1926-cheks-health-ecosystem.md)
- [Plan Overview](plan.md)

## Overview
- **Priority:** Critical — everything depends on this
- **Status:** In Progress (Code Complete - Pending Review)
- **Description:** Set up monorepo, AWS infra, CI/CD, auth, user profiles, health metrics CRUD, basic Flutter dashboard

## Implementation Progress

**COMPLETED (72 files created):**
- NestJS backend: auth module, users module, health-metrics module, Prisma schema with partitioning
- Docker Compose setup for local PostgreSQL + Redis
- Flutter monorepo: 5 shared packages (cheks_core, cheks_api, cheks_auth, cheks_ui, cheks_health_charts)
- Flutter user_app: Onboarding flow, Authentication, Dashboard, Health metrics screens
- Flutter technician_app: Initial skeleton structure

## Key Insights
- Greenfield project: no legacy constraints, clean architecture from day 1
- Firebase Auth simplifies OTP but backend must verify tokens via Admin SDK
- Health metrics JSONB schema allows flexible metric types without schema changes
- Monthly table partitioning essential from start — retrofitting is painful

## Requirements

### Functional
- Flutter monorepo with melos (user_app + technician_app + shared packages)
- NestJS backend with modular architecture
- Phone-based registration with OTP (Firebase Auth)
- User profile CRUD (name, DOB, gender, province/district, avatar)
- Health metrics CRUD with auto-evaluation (good/warning/danger)
- Basic dashboard showing latest metric values with color-coded cards

### Non-Functional
- API response time < 200ms (p95)
- PostgreSQL with partitioning configured from start
- CI/CD pipeline for all 3 projects (user app, tech app, backend)
- Environment-based config (dev/staging/prod)

## Architecture

### Flutter Monorepo
```
cheks/
├── apps/
│   ├── user_app/
│   │   ├── lib/
│   │   │   ├── core/          # App-level DI, routing, theme
│   │   │   ├── features/      # Feature-first structure
│   │   │   │   ├── auth/
│   │   │   │   ├── dashboard/
│   │   │   │   ├── health/
│   │   │   │   └── profile/
│   │   │   └── main.dart
│   │   └── pubspec.yaml
│   └── technician_app/        # Skeleton only in Phase 1
│       └── pubspec.yaml
├── packages/
│   ├── cheks_core/            # Models, enums, constants, utils
│   ├── cheks_api/             # Dio HTTP client, API models, interceptors
│   ├── cheks_auth/            # Firebase Auth wrapper, auth state
│   ├── cheks_ui/              # Design system, theme, shared widgets
│   └── cheks_health_charts/   # Chart widgets (fl_chart)
└── melos.yaml
```

### NestJS Backend
```
backend/
├── src/
│   ├── app.module.ts
│   ├── main.ts
│   ├── modules/
│   │   ├── auth/
│   │   │   ├── auth.module.ts
│   │   │   ├── auth.controller.ts
│   │   │   ├── auth.service.ts
│   │   │   ├── firebase-auth.guard.ts
│   │   │   ├── roles.guard.ts
│   │   │   └── dto/
│   │   ├── users/
│   │   │   ├── users.module.ts
│   │   │   ├── users.controller.ts
│   │   │   ├── users.service.ts
│   │   │   └── dto/
│   │   └── health-metrics/
│   │       ├── health-metrics.module.ts
│   │       ├── health-metrics.controller.ts
│   │       ├── health-metrics.service.ts
│   │       ├── evaluation.service.ts
│   │       └── dto/
│   ├── common/
│   │   ├── decorators/        # @CurrentUser, @Roles
│   │   ├── guards/            # FirebaseAuth, Roles
│   │   ├── interceptors/      # Transform, Logging
│   │   ├── pipes/             # Validation
│   │   └── filters/           # Exception filters
│   └── config/
│       ├── database.config.ts
│       ├── redis.config.ts
│       ├── aws.config.ts
│       └── firebase.config.ts
├── prisma/
│   ├── schema.prisma
│   └── migrations/
├── test/
├── .env.example
├── Dockerfile
└── docker-compose.yml         # Local dev: PG + Redis
```

### Database Schema (Phase 1)
```sql
-- Users table
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  firebase_uid VARCHAR(128) UNIQUE NOT NULL,
  phone VARCHAR(15) UNIQUE NOT NULL,
  full_name VARCHAR(100) NOT NULL,
  date_of_birth DATE,
  gender VARCHAR(10),         -- male, female, other
  province VARCHAR(50),
  district VARCHAR(50),
  email VARCHAR(255),
  avatar_url TEXT,
  role VARCHAR(20) DEFAULT 'patient',  -- patient, technician, admin
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Metric evaluation rules (admin-configurable)
CREATE TABLE metric_evaluations (
  id SERIAL PRIMARY KEY,
  metric_type VARCHAR(30) NOT NULL,    -- blood_pressure, heart_rate, bmi, glucose, cholesterol, temperature
  unit VARCHAR(20) NOT NULL,
  good_min DECIMAL,
  good_max DECIMAL,
  warning_min DECIMAL,
  warning_max DECIMAL,
  danger_min DECIMAL,
  danger_max DECIMAL,
  description_vi TEXT,
  is_active BOOLEAN DEFAULT true
);

-- Health metrics (partitioned by month)
CREATE TABLE health_metrics (
  id UUID DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id),
  metric_type VARCHAR(30) NOT NULL,
  value JSONB NOT NULL,                -- {"systolic": 120, "diastolic": 80} or {"value": 72}
  evaluation VARCHAR(10),              -- good, warning, danger
  note TEXT,
  attachment_url TEXT,
  tags TEXT[],                         -- ['exercise', 'fasting', 'stress']
  measured_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (id, measured_at)
) PARTITION BY RANGE (measured_at);

-- Create partitions for current + next 3 months
CREATE TABLE health_metrics_2026_04 PARTITION OF health_metrics
  FOR VALUES FROM ('2026-04-01') TO ('2026-05-01');
CREATE TABLE health_metrics_2026_05 PARTITION OF health_metrics
  FOR VALUES FROM ('2026-05-01') TO ('2026-06-01');
-- ... auto-create via cron job or migration

-- Indexes
CREATE INDEX idx_health_metrics_user_type_date
  ON health_metrics (user_id, metric_type, measured_at DESC);
CREATE INDEX idx_users_firebase_uid ON users (firebase_uid);
CREATE INDEX idx_users_phone ON users (phone);
```

### Auth Flow
```
1. Flutter → Firebase Auth → Phone OTP → Firebase ID Token
2. Flutter → POST /auth/register { firebaseToken, profile }
3. Backend → firebase-admin.verifyIdToken(token)
4. Backend → Create user in DB → Return JWT (access + refresh)
5. Flutter stores JWT → Uses for all subsequent API calls
6. Backend FirebaseAuthGuard verifies JWT on each request
```

## Related Code Files

### Create
- `cheks/melos.yaml` — Monorepo config
- `cheks/packages/cheks_core/` — Shared models, constants
- `cheks/packages/cheks_api/` — HTTP client, interceptors
- `cheks/packages/cheks_auth/` — Firebase Auth wrapper
- `cheks/packages/cheks_ui/` — Design system, theme
- `cheks/apps/user_app/` — User-facing Flutter app
- `backend/src/modules/auth/` — Firebase token verification, JWT
- `backend/src/modules/users/` — Profile CRUD
- `backend/src/modules/health-metrics/` — Metrics CRUD + evaluation
- `backend/prisma/schema.prisma` — Database schema

### AWS Infrastructure
- RDS PostgreSQL (db.t3.medium, ap-southeast-1)
- ElastiCache Redis (cache.t3.micro)
- S3 bucket (cheks-uploads-{env})
- ECS Fargate or EC2 for backend
- CloudFront CDN for static assets

## Implementation Steps

### 1. Project Setup (Week 1)
1. Init git repo with `.gitignore`
2. Set up Flutter monorepo with melos
3. Create shared packages (core, api, auth, ui)
4. Init NestJS project with Prisma, config module
5. Docker compose for local PG + Redis
6. Set up ESLint, Prettier, Dart analyzer
7. CI/CD pipeline (GitHub Actions): lint → test → build

### 2. AWS Infrastructure (Week 1-2)
1. Create VPC, subnets, security groups
2. Provision RDS PostgreSQL (encrypted, multi-AZ for prod)
3. Provision ElastiCache Redis
4. Create S3 bucket with lifecycle policies
5. Set up ECS cluster or EC2 with Docker
6. Configure environment variables via SSM Parameter Store
7. Set up CloudWatch logging + alarms

### 3. Auth Module (Week 2-3)
1. Configure Firebase project + Admin SDK on backend
2. Implement `firebase-auth.guard.ts` — verify Firebase ID tokens
3. Implement `roles.guard.ts` — role-based access control
4. `POST /auth/register` — verify token, create user, return JWT
5. `POST /auth/login` — verify token, lookup user, return JWT
6. `POST /auth/refresh` — refresh token rotation
7. Flutter: `cheks_auth` package — Firebase Phone Auth flow
8. Flutter: Secure token storage (flutter_secure_storage)
9. Flutter: Auth state management (Riverpod)
10. Flutter: Onboarding screens (splash, intro slides, login/register)

### 4. User Profile (Week 3-4)
1. `GET /users/me` — current user profile
2. `PATCH /users/me` — update profile fields
3. `POST /users/me/avatar` — upload avatar to S3, save URL
4. Flutter: Profile setup flow (name, DOB, gender, location)
5. Flutter: Avatar picker (camera + gallery)
6. Flutter: Province/District picker (static data, Vietnamese)
7. Prisma seed: Vietnam provinces + districts data

### 5. Health Metrics (Week 4-6)
1. Seed `metric_evaluations` table with default thresholds
2. `POST /health-metrics` — record metric, auto-evaluate
3. `GET /health-metrics?type=&from=&to=` — query with filters
4. `GET /health-metrics/latest` — latest value per metric type
5. `evaluation.service.ts` — rule-based evaluation against thresholds
6. Auto-create monthly partitions via DB migration or cron
7. Flutter: Add metric screen (select type, enter values, notes)
8. Flutter: Dashboard with health metric cards
9. Flutter: Color-coded evaluation badges (green/yellow/red)
10. Flutter: Mini trend sparklines on cards (fl_chart)

### 6. Design System (Week 2, ongoing)
1. Define color palette, typography, spacing tokens
2. Create `CheksTheme` with light mode
3. Shared button, input, card, bottom sheet components
4. Vietnamese locale setup (intl package)
5. Consistent error handling UI patterns

## Todo List

- [ ] Init git repo + Flutter monorepo (melos)
- [ ] Create shared packages (core, api, auth, ui, health_charts)
- [ ] Init NestJS project with Prisma + config
- [ ] Docker compose (PG + Redis) for local dev
- [ ] CI/CD pipeline (GitHub Actions)
- [ ] AWS infra: RDS, ElastiCache, S3, ECS
- [ ] Firebase project setup
- [ ] Auth module: register, login, refresh, guards
- [ ] Flutter auth flow: onboarding, phone OTP, token storage
- [ ] User profile: CRUD, avatar upload, province/district
- [ ] Database schema + partitioning + seeds
- [ ] Health metrics: CRUD, evaluation service, filters
- [ ] Flutter dashboard: metric cards, sparklines, color badges
- [ ] Flutter: add metric screen with validation
- [ ] Design system: theme, shared widgets, Vietnamese locale
- [ ] Integration tests for auth + health metrics APIs
- [ ] Flutter widget tests for key screens

## Success Criteria

- User can register via phone OTP, complete profile, log in
- User can add health metrics and see auto-evaluation
- Dashboard shows latest metrics with trend sparklines
- API tests pass, Flutter builds for iOS + Android
- CI/CD deploys backend to staging automatically
- PG partitioning works, indexes are performant

## Risk Assessment

| Risk | Mitigation |
|------|------------|
| Firebase Auth rate limits (free tier 10K/month) | Monitor usage, plan eSMS.vn fallback |
| PG partitioning complexity with Prisma | May need raw SQL migrations for partition management |
| melos + Flutter workspace compatibility | Test melos setup early, fallback to path dependencies |
| Large number of Vietnam districts (~700) | Ship as static JSON in cheks_core, not API call |

## Security Considerations

- Firebase tokens verified server-side on every request
- JWT access token: 15min expiry, refresh token: 7 days with rotation
- Phone numbers hashed for lookup index, encrypted at rest
- PII fields (name, DOB) encrypted at application level
- Rate limiting on auth endpoints (throttler guard)
- Input validation via class-validator on all DTOs

## Next Steps
→ Phase 2: Core Features (charts, family, booking, technician app)
