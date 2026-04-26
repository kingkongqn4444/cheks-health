# Phase 4: Lab Results & Admin (Month 4-5)

## Context
- [Plan Overview](plan.md)
- [Phase 2: Core Features](phase-02-core-features.md)
- Depends on: Phase 2 (bookings working)
- Parallel with: Phase 3 (Payments & Real-time)

## Overview
- **Priority:** High
- **Status:** Pending
- **Description:** Lab result upload/viewing/analysis, admin web dashboard (Next.js), technician scheduling, rating system

## Requirements

### Functional
- Technician uploads lab result PDF/images per booking
- User views results: PDF viewer, parsed values, trend comparison
- Rule-based result analysis with recommendations (Vietnamese)
- Admin dashboard: manage users, technicians, bookings, packages, metrics
- Technician scheduling: availability, zone assignment, workload balancing
- Post-booking rating system (1-5 stars + comment)

### Non-Functional
- PDF upload max 10MB, images max 5MB
- Admin dashboard loads < 2s
- Result analysis runs synchronously (rule-based, not ML)
- Rating visible after booking status = completed

## Architecture

### Database Schema (Phase 4 additions)
```sql
-- Lab results
CREATE TABLE lab_results (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id UUID NOT NULL REFERENCES bookings(id),
  uploaded_by UUID NOT NULL REFERENCES users(id), -- technician
  file_url TEXT NOT NULL,             -- S3 pre-signed URL
  file_type VARCHAR(10),              -- pdf, jpg, png
  file_size_bytes INT,
  parsed_values JSONB,                -- extracted metric values if applicable
  analysis JSONB,                     -- { summary_vi, recommendations_vi[], flags[] }
  status VARCHAR(20) DEFAULT 'uploaded', -- uploaded, analyzed, reviewed
  created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_lab_results_booking ON lab_results(booking_id);

-- Ratings
CREATE TABLE ratings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id UUID UNIQUE NOT NULL REFERENCES bookings(id),
  user_id UUID NOT NULL REFERENCES users(id),
  technician_id UUID NOT NULL REFERENCES users(id),
  score INT NOT NULL CHECK (score >= 1 AND score <= 5),
  comment TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_ratings_technician ON ratings(technician_id);

-- Technician profiles (extends users)
CREATE TABLE technician_profiles (
  user_id UUID PRIMARY KEY REFERENCES users(id),
  employee_id VARCHAR(20) UNIQUE,
  zones TEXT[],                       -- service zones: ['quan_1', 'quan_3', 'binh_thanh']
  specializations TEXT[],
  max_bookings_per_day INT DEFAULT 8,
  average_rating DECIMAL(2,1) DEFAULT 0,
  total_ratings INT DEFAULT 0,
  is_available BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Technician schedule/availability
CREATE TABLE technician_schedules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  technician_id UUID NOT NULL REFERENCES users(id),
  date DATE NOT NULL,
  time_slots JSONB NOT NULL,          -- ["08:00-09:00", "09:00-10:00", ...]
  is_day_off BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(technician_id, date)
);
CREATE INDEX idx_tech_schedule ON technician_schedules(technician_id, date);
```

### Admin Dashboard Architecture
```
admin/                              # Next.js 14 (App Router)
├── src/
│   ├── app/
│   │   ├── layout.tsx
│   │   ├── page.tsx                # Dashboard overview
│   │   ├── bookings/
│   │   │   ├── page.tsx            # Booking list + filters
│   │   │   └── [id]/page.tsx       # Booking detail
│   │   ├── technicians/
│   │   │   ├── page.tsx            # Technician list
│   │   │   ├── [id]/page.tsx       # Profile + schedule + ratings
│   │   │   └── schedule/page.tsx   # Scheduling calendar
│   │   ├── users/
│   │   │   └── page.tsx            # User list + search
│   │   ├── packages/
│   │   │   └── page.tsx            # Service package CRUD
│   │   ├── lab-results/
│   │   │   └── page.tsx            # Results review queue
│   │   └── analytics/
│   │       └── page.tsx            # Booking/revenue stats
│   ├── components/                 # Shared UI components
│   ├── lib/
│   │   ├── api.ts                  # Backend API client
│   │   └── auth.ts                 # Admin JWT auth
│   └── types/
├── package.json
└── next.config.ts
```

### Result Analysis (Rule-Based)
```
Input: parsed lab result values (from technician/admin manual entry)

For each metric in result:
1. Look up metric_evaluations thresholds
2. Compare value → assign evaluation (good/warning/danger)
3. Generate Vietnamese recommendation:
   - danger: "Chỉ số [X] ở mức nguy hiểm. Cần khám bác sĩ ngay."
   - warning: "Chỉ số [X] cần theo dõi thêm. Nên kiểm tra lại sau 2 tuần."
   - good: "Chỉ số [X] bình thường."
4. Flag if any metric is danger → "Cần khám thêm"
5. Store analysis in lab_results.analysis JSONB
```

## Related Code Files

### Backend (Create)
- `backend/src/modules/lab-results/lab-results.module.ts`
- `backend/src/modules/lab-results/lab-results.controller.ts`
- `backend/src/modules/lab-results/lab-results.service.ts`
- `backend/src/modules/lab-results/result-analysis.service.ts`
- `backend/src/modules/rating/rating.module.ts`
- `backend/src/modules/rating/rating.controller.ts`
- `backend/src/modules/rating/rating.service.ts`
- `backend/src/modules/admin/admin.module.ts`
- `backend/src/modules/admin/admin-*.controller.ts` — Per-entity admin endpoints
- `backend/src/modules/admin/technician-scheduling.service.ts`

### Flutter (Create)
- `user_app/lib/features/lab-results/` — Result viewing screens
- `user_app/lib/features/rating/` — Post-booking rating flow
- `technician_app/lib/features/results/` — Upload results flow

### Admin Dashboard (Create)
- `admin/` — Entire Next.js project

## Implementation Steps

### 1. Lab Results Backend (Week 1)
1. S3 pre-signed URL generation for upload/download
2. `POST /technician/bookings/:id/results` — upload result (multipart)
3. `GET /lab-results/booking/:bookingId` — get results for booking
4. `GET /lab-results/me` — user's all lab results (paginated)
5. `result-analysis.service.ts` — parse values, evaluate, generate recommendations
6. Auto-trigger analysis after upload, store in JSONB
7. Notify user when result is ready (FCM + in-app)

### 2. Lab Results Flutter (Week 1-2)
1. Technician app: result upload screen (camera/file picker → S3)
2. Technician app: manual value entry form for key metrics
3. User app: lab results list (grouped by booking)
4. User app: result detail — PDF viewer (syncfusion/flutter_pdfview) + analysis summary
5. User app: trend comparison — same test over time chart
6. User app: recommendations section with color-coded flags

### 3. Rating System (Week 2)
1. `POST /ratings` — create rating (only if booking completed, no existing rating)
2. `GET /ratings/technician/:id` — technician's ratings (admin)
3. Update `technician_profiles.average_rating` via trigger or service
4. Flutter: rating prompt after booking completion (1-5 stars + comment)
5. Flutter: rating display on booking history

### 4. Admin Dashboard — Setup + Core (Week 2-3)
1. Init Next.js 14 project with Tailwind + shadcn/ui
2. Admin auth: JWT login (admin role), middleware guard
3. Dashboard overview: today's bookings, revenue, active technicians
4. User management: list, search, view profile, deactivate
5. Booking management: list with filters (status, date, technician), detail view

### 5. Admin Dashboard — Technicians & Packages (Week 3-4)
1. Technician management: list, profile, zone assignment, availability toggle
2. Scheduling calendar: view/edit technician availability per day
3. Auto-assignment logic: match booking zone → available technician → least loaded
4. Service package CRUD: create/edit/deactivate packages and tests
5. Lab results review queue: view uploaded results, verify analysis

### 6. Admin Analytics (Week 4)
1. Booking stats: daily/weekly/monthly counts, completion rate
2. Revenue stats: by method, by period
3. Technician performance: bookings/day, avg rating, completion rate
4. Simple charts using recharts or chart.js

## Todo List

- [ ] S3 pre-signed URL service for upload/download
- [ ] Lab result upload API (technician)
- [ ] Result analysis service (rule-based, Vietnamese)
- [ ] Lab results viewing (Flutter user app: PDF + analysis)
- [ ] Technician app: upload results + manual value entry
- [ ] Rating system (backend + Flutter)
- [ ] Technician profile + scheduling tables
- [ ] Admin dashboard: Next.js setup, auth, layout
- [ ] Admin: user management
- [ ] Admin: booking management with filters
- [ ] Admin: technician management + scheduling calendar
- [ ] Admin: service package CRUD
- [ ] Admin: lab results review queue
- [ ] Admin: analytics dashboard (bookings, revenue, performance)
- [ ] Auto-assignment algorithm for technicians

## Success Criteria

- Technician uploads PDF → user sees result with analysis within minutes
- Analysis correctly flags danger/warning metrics with Vietnamese recommendations
- Admin can manage all entities, view analytics
- Technician scheduling prevents overload (max bookings/day)
- Rating flows after completed bookings, avg rating updates

## Risk Assessment

| Risk | Mitigation |
|------|------------|
| PDF parsing for auto-extraction | V1: manual value entry by technician. Auto-extraction is Phase 6 (AI) |
| Admin dashboard scope creep | MVP: CRUD + basic analytics. No custom reports V1 |
| Technician scheduling complexity | Start with manual schedule, auto-assignment by zone only |
| Large PDF upload on slow networks | Pre-signed URL direct to S3, chunked upload, progress indicator |

## Security Considerations

- Admin endpoints: role=admin guard on all routes
- Lab results: only patient (owner) + assigned technician + admin can view
- S3 pre-signed URLs: 15min expiry, per-user path isolation
- Rating: one per booking, only booking owner can rate
- Admin audit log: track who changed what

## Next Steps
→ Phase 5: Polish & Launch (with Phase 3 complete)
