# Brainstorm: Cheks - Health Ecosystem Architecture

**Date:** 2026-04-26
**Status:** Agreed
**Product:** Cheks - Personal & Family Health Management App

---

## Problem Statement

Build a comprehensive health management platform for the Vietnam market that enables:
- Health metrics tracking (blood pressure, heart rate, glucose, BMI, cholesterol, temperature)
- At-home lab testing/sample collection booking with in-house technicians
- Family health profile management
- Real-time booking status tracking
- Health alerts and recommendations

**Target:** Vietnam market only (MVP). 6+ month timeline for complete product.

---

## Agreed Tech Stack

| Layer | Technology | Rationale |
|-------|-----------|-----------|
| **Mobile (User)** | Flutter | Single codebase iOS+Android, strong charting/UI |
| **Mobile (Technician)** | Flutter (separate app) | Dedicated UX for field workers, offline support |
| **Backend** | NestJS (modular monolith) | TypeScript, modular architecture, WebSocket built-in |
| **Database** | PostgreSQL (single DB) | Relational + JSONB for flexible metric schemas |
| **Cache** | Redis | Session cache, WebSocket adapter, rate limiting |
| **Real-time** | WebSocket (Socket.IO) | Bi-directional status tracking, NestJS gateway |
| **Auth/OTP** | Firebase Auth (Phone) | Free tier, handles OTP logic, phone verification |
| **Payment** | VietQR (SePay) + MoMo + COD | Covers 90%+ Vietnam users, VietQR is free |
| **File Storage** | AWS S3 | Lab results PDF, profile photos, metric attachments |
| **Hosting** | AWS (ap-southeast-1 Singapore) | Closest region to Vietnam, mature services |
| **Compliance** | Vietnam PDPA | Encryption, consent management, data localization |

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────┐
│                    Client Layer                       │
│  ┌─────────────┐  ┌──────────────┐  ┌────────────┐  │
│  │ Cheks App   │  │ Technician   │  │ Admin Web  │  │
│  │ (Flutter)   │  │ App (Flutter)│  │ (React/Next│  │
│  └──────┬──────┘  └──────┬───────┘  └─────┬──────┘  │
└─────────┼────────────────┼─────────────────┼─────────┘
          │                │                 │
          ▼                ▼                 ▼
┌─────────────────────────────────────────────────────┐
│              NestJS Modular Monolith                  │
│  ┌──────┐ ┌────────┐ ┌───────┐ ┌──────┐ ┌───────┐  │
│  │ Auth │ │ Health │ │Booking│ │Notif │ │Payment│  │
│  │Module│ │Metrics │ │Module │ │Module│ │Module │  │
│  └──────┘ └────────┘ └───────┘ └──────┘ └───────┘  │
│  ┌──────┐ ┌────────┐ ┌───────┐                      │
│  │Family│ │ File   │ │ Admin │                      │
│  │Module│ │Storage │ │Module │                      │
│  └──────┘ └────────┘ └───────┘                      │
│  ┌─────────────────────────────────────────────┐    │
│  │  WebSocket Gateway (Socket.IO + Redis)      │    │
│  └─────────────────────────────────────────────┘    │
└──────────────┬──────────────┬───────────────────────┘
               │              │
    ┌──────────▼──┐    ┌──────▼──────┐    ┌──────────┐
    │ PostgreSQL  │    │   Redis     │    │  AWS S3   │
    │ (RDS)       │    │(ElastiCache)│    │  Bucket   │
    └─────────────┘    └─────────────┘    └──────────┘
               │
    ┌──────────▼──────────┐
    │  External Services   │
    │  ├── Firebase Auth   │
    │  ├── SePay (VietQR)  │
    │  ├── MoMo API        │
    │  └── FCM (Push)      │
    └─────────────────────┘
```

---

## Key Design Decisions

### 1. Modular Monolith over Microservices
- Single NestJS app, modules separated by domain (auth, health, booking, etc.)
- Shared PostgreSQL, Redis, S3
- Enforce module boundaries via NestJS module system + barrel exports
- Can extract hot modules (e.g., notifications) to separate service later if needed
- **Why:** Faster dev, easier debugging, cheaper infra. Premature microservices kills small teams.

### 2. PostgreSQL Only (No TimescaleDB/MongoDB)
- **Changed from initial plan:** AWS RDS doesn't support TimescaleDB natively
- Use table partitioning by month for health_metrics table
- JSONB column for flexible metric values (different metrics have different fields)
- Proper composite indexes: `(user_id, metric_type, measured_at DESC)`
- At Vietnam-market scale, regular PG handles this easily
- **Why:** Single DB, managed RDS, no extra infrastructure complexity.

### 3. Firebase Auth for Phone OTP
- Handles OTP sending, verification, rate limiting automatically
- Free tier: 10K verifications/month (sufficient for early stage)
- Backend verifies Firebase ID tokens via Admin SDK
- **Trade-off:** Google dependency, but saves building SMS infrastructure
- **Fallback plan:** Can migrate to custom OTP + eSMS.vn later if needed

### 4. Two Separate Flutter Apps
- **User App:** Health tracking, booking, family management
- **Technician App:** Booking queue, status updates, result uploads, navigation
- Share code via Dart packages in monorepo structure
- **Why:** Different UX needs, technicians need offline-first, keeps each app lean

### 5. WebSocket for Real-time + FCM for Background
- Socket.IO for in-app real-time status (technician tracking, live updates)
- Firebase Cloud Messaging for push notifications when app is backgrounded
- Redis adapter for Socket.IO to handle multiple server instances
- **Why:** Best of both worlds — true real-time when active, reliable push when inactive

---

## Flutter Monorepo Structure

```
cheks/
├── apps/
│   ├── user_app/          # Patient-facing app
│   └── technician_app/    # Technician-facing app
├── packages/
│   ├── core/              # Shared models, utils, constants
│   ├── api_client/        # HTTP + WebSocket client, API models
│   ├── auth/              # Firebase Auth wrapper, token management
│   ├── ui_kit/            # Shared widgets, theme, design system
│   └── health_charts/     # Chart components for health metrics
├── melos.yaml             # Monorepo management
└── pubspec.yaml
```

---

## NestJS Module Structure

```
backend/
├── src/
│   ├── modules/
│   │   ├── auth/           # Firebase token verification, JWT, guards
│   │   ├── users/          # Profile, settings, avatar upload
│   │   ├── family/         # Family member CRUD, profile switching
│   │   ├── health-metrics/ # Metric recording, history, evaluation
│   │   ├── booking/        # Service packages, scheduling, status
│   │   ├── payment/        # VietQR, MoMo, COD handling
│   │   ├── notification/   # FCM push, in-app, WebSocket events
│   │   ├── file-storage/   # S3 upload/download, signed URLs
│   │   ├── lab-results/    # PDF storage, result analysis
│   │   └── admin/          # Dashboard API, technician management
│   ├── gateway/
│   │   └── ws.gateway.ts   # Socket.IO gateway for real-time
│   ├── common/             # Guards, interceptors, decorators, pipes
│   └── config/             # Environment, database, Redis, AWS config
├── prisma/                 # Prisma schema + migrations
└── test/
```

---

## Database Schema (High-Level)

**Core tables:**
- `users` — profile, phone, role (patient/technician/admin)
- `family_members` — linked to owner user, own health profile
- `health_metrics` — partitioned by month, JSONB value, tags array
- `metric_evaluations` — rules for good/warning/danger thresholds per metric type
- `service_packages` — lab test packages with pricing
- `package_tests` — individual tests within a package
- `bookings` — scheduling, status, address, assigned technician
- `booking_status_logs` — status history with timestamps
- `payments` — method, amount, status, transaction reference
- `lab_results` — PDF/image URLs, parsed values, booking reference
- `notifications` — type, content, read status, user reference
- `addresses` — saved addresses per user
- `devices` — FCM tokens per user for push notifications

**Partitioning strategy:**
- `health_metrics`: Range partition by `measured_at` (monthly)
- `notifications`: Range partition by `created_at` (monthly)
- `booking_status_logs`: Range partition by `created_at` (monthly)

---

## Payment Flow

```
User selects payment:
├── VietQR (Bank Transfer)
│   1. Backend creates order → calls SePay API → gets QR code
│   2. User scans QR with banking app
│   3. SePay webhook → backend confirms payment
│   4. Booking status → "Confirmed"
│
├── MoMo E-Wallet
│   1. Backend creates MoMo payment request
│   2. User redirected to MoMo app → confirms
│   3. MoMo callback → backend confirms payment
│   4. Booking status → "Confirmed"
│
└── COD (Cash on Delivery)
    1. Booking created with status "Pending Payment"
    2. Technician collects cash on arrival
    3. Technician marks payment received in tech app
    4. Booking status → "Paid"
```

---

## Health Metric Evaluation Logic

```
Rule-based evaluation (stored in DB, admin-configurable):

Blood Pressure (systolic/diastolic mmHg):
  Good:    90-120 / 60-80
  Warning: 120-140 / 80-90
  Danger:  >140 / >90 or <90 / <60

Heart Rate (bpm):
  Good:    60-100
  Warning: 50-60 or 100-110
  Danger:  <50 or >110

BMI (kg/m²):
  Good:    18.5-24.9
  Warning: 25-29.9 or 17-18.4
  Danger:  ≥30 or <17

Blood Glucose (mg/dL, fasting):
  Good:    70-100
  Warning: 100-125
  Danger:  ≥126 or <70
```

Store thresholds in `metric_evaluations` table → admin can adjust without code deploy.

---

## Security & Compliance (Vietnam PDPA)

- **Encryption at rest:** AWS RDS encryption, S3 server-side encryption
- **Encryption in transit:** TLS 1.3 everywhere
- **Sensitive data:** Hash phone numbers for lookup, encrypt PII fields (name, DOB, medical info) at application level
- **Consent:** Track user consent for data collection, display privacy policy on registration
- **Data access logs:** Audit trail for all health data access
- **Role-based access:** Patient sees own + family data only, technician sees assigned booking data only, admin full access
- **Token security:** Firebase Auth tokens + short-lived JWT for API access, refresh token rotation
- **File security:** S3 pre-signed URLs with expiration for lab results

---

## Missing from PRD (Must Add)

1. **Admin Dashboard (Web)** — Manage technicians, bookings, service packages, users, analytics. Essential for operations.
2. **Technician Scheduling** — Assignment algorithm, availability management, zone-based routing
3. **Cancellation Policy** — Timeframe, refund rules, penalty for no-shows
4. **Rating System** — Post-booking technician rating for quality control
5. **Data Export** — Users should be able to export their health data (PDPA right)
6. **Account Deletion** — Required by Apple App Store and PDPA

---

## Risk Assessment

| Risk | Impact | Mitigation |
|------|--------|------------|
| Firebase Auth vendor lock-in | Medium | Abstract auth behind interface, can swap to custom OTP later |
| Two Flutter apps maintenance burden | Medium | Shared packages monorepo, melos for management |
| WebSocket scaling with single monolith | Low (early) | Redis adapter, extract to separate service if >10K concurrent |
| SePay/MoMo API instability | High | Implement retry + fallback, maintain COD as backup |
| Health data breach | Critical | Encryption layers, audit logs, regular security audits |
| Technician no-show/poor service | High | Rating system, SLA tracking, automatic reassignment |

---

## Recommended Dev Team Allocation (5+ devs)

| Role | Count | Scope |
|------|-------|-------|
| Flutter Lead | 1 | User app architecture, shared packages |
| Flutter Dev | 1 | Technician app, shared components |
| Backend Lead | 1 | NestJS architecture, auth, health metrics, WebSocket |
| Backend Dev | 1 | Booking, payment, notifications, file storage |
| Full-stack / Admin | 1 | Admin web dashboard (React/Next.js) |
| DevOps (part-time) | 0.5 | AWS infra, CI/CD, monitoring |
| QA (part-time) | 0.5 | Testing, UAT |

---

## Phased Delivery Suggestion

### Phase 1 (Month 1-2): Foundation
- Project setup (monorepo, CI/CD, AWS infra)
- Auth module (Firebase Phone Auth)
- User profile + basic settings
- Health metrics CRUD + evaluation rules
- Basic dashboard UI

### Phase 2 (Month 2-3): Core Features
- Health metric charts (7/30/90 day views)
- Family member management
- Service package catalog
- Booking flow (schedule, address, time slot)
- Technician app MVP (view bookings, update status)

### Phase 3 (Month 3-4): Payments & Real-time
- VietQR integration (SePay)
- MoMo payment integration
- COD flow
- WebSocket real-time tracking
- Push notifications (FCM)

### Phase 4 (Month 4-5): Lab Results & Admin
- Lab result upload/viewing
- Result analysis (rule-based evaluation)
- Admin dashboard MVP
- Technician scheduling/assignment
- Rating system

### Phase 5 (Month 5-6): Polish & Launch
- Notification center (in-app)
- Dark mode
- Performance optimization
- Security audit
- App Store / Play Store submission
- Beta testing

### Phase 6 (Post-launch): Expansion
- AI health analysis
- Apple Health / Google Fit sync
- Wearable integration
- Expanded payment methods

---

## Success Metrics

- **User:** DAU/MAU ratio > 30%, health metric entry frequency
- **Booking:** Booking completion rate > 80%, average rating > 4.5
- **Technical:** API p95 latency < 200ms, crash rate < 0.1%, uptime 99.9%
- **Business:** Monthly bookings growth, payment success rate, technician utilization rate

---

## Next Steps

1. Create detailed implementation plan with phase files
2. Initialize Flutter monorepo + NestJS project
3. Set up AWS infrastructure (RDS, ElastiCache, S3, ECS)
4. Design Figma UI components and screen flows
5. Define OpenAPI spec for all API endpoints
