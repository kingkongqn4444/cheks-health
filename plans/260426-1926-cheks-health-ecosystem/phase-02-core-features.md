# Phase 2: Core Features (Month 2-3)

## Context
- [Plan Overview](plan.md)
- [Phase 1: Foundation](phase-01-foundation.md)
- Depends on: Phase 1 complete (auth, users, health metrics working)

## Overview
- **Priority:** Critical
- **Status:** Pending
- **Description:** Health metric charts, family member management, service package catalog, booking flow, technician app MVP

## Requirements

### Functional
- Line charts for health metrics (7/30/90 day views) with tag filtering
- Family member CRUD: add/edit/remove members, switch profile context
- Service package catalog: packages with individual tests, pricing
- Booking flow: select package → address → time slot → confirm
- Technician app MVP: view assigned bookings, update status

### Non-Functional
- Chart rendering < 100ms for 90 days of data
- Booking time slots prevent double-booking per technician
- Family member limit: 10 per account
- Offline-capable technician app (queue status updates)

## Architecture

### Database Schema (Phase 2 additions)
```sql
-- Family members
CREATE TABLE family_members (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  full_name VARCHAR(100) NOT NULL,
  relationship VARCHAR(30),       -- spouse, child, parent, sibling, other
  date_of_birth DATE,
  gender VARCHAR(10),
  height_cm DECIMAL(5,1),
  weight_kg DECIMAL(5,1),
  medical_conditions TEXT[],      -- ['diabetes', 'hypertension']
  allergies TEXT[],
  medications TEXT[],
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_family_owner ON family_members(owner_id);

-- Health metrics: add family_member_id (nullable = self)
ALTER TABLE health_metrics ADD COLUMN family_member_id UUID REFERENCES family_members(id);
CREATE INDEX idx_health_metrics_family ON health_metrics(family_member_id, metric_type, measured_at DESC);

-- Service packages
CREATE TABLE service_packages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name_vi VARCHAR(100) NOT NULL,
  description_vi TEXT,
  category VARCHAR(30),           -- general, quick, advanced
  price DECIMAL(12,0) NOT NULL,   -- VND (no decimals)
  duration_minutes INT DEFAULT 30,
  is_active BOOLEAN DEFAULT true,
  sort_order INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Individual tests in a package
CREATE TABLE package_tests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  package_id UUID NOT NULL REFERENCES service_packages(id) ON DELETE CASCADE,
  test_name_vi VARCHAR(100) NOT NULL,
  description_vi TEXT,
  sort_order INT DEFAULT 0
);
CREATE INDEX idx_package_tests_pkg ON package_tests(package_id);

-- User saved addresses
CREATE TABLE addresses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  label VARCHAR(50),              -- 'Nhà riêng', 'Văn phòng'
  address_line TEXT NOT NULL,
  province VARCHAR(50),
  district VARCHAR(50),
  ward VARCHAR(50),
  latitude DECIMAL(10,7),
  longitude DECIMAL(10,7),
  is_default BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_addresses_user ON addresses(user_id);

-- Bookings
CREATE TABLE bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id),
  family_member_id UUID REFERENCES family_members(id), -- null = self
  package_id UUID NOT NULL REFERENCES service_packages(id),
  technician_id UUID REFERENCES users(id),
  address_id UUID REFERENCES addresses(id),
  address_snapshot JSONB NOT NULL,  -- denormalized address at booking time
  scheduled_date DATE NOT NULL,
  time_slot VARCHAR(20) NOT NULL,   -- '08:00-09:00', '09:00-10:00'
  status VARCHAR(20) DEFAULT 'pending',  -- pending, confirmed, arriving, sampling, completed, cancelled
  note_for_technician TEXT,
  total_price DECIMAL(12,0) NOT NULL,
  cancelled_at TIMESTAMPTZ,
  cancel_reason TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_bookings_user ON bookings(user_id, created_at DESC);
CREATE INDEX idx_bookings_technician ON bookings(technician_id, scheduled_date);
CREATE INDEX idx_bookings_status ON bookings(status, scheduled_date);

-- Booking status log
CREATE TABLE booking_status_logs (
  id UUID DEFAULT gen_random_uuid(),
  booking_id UUID NOT NULL REFERENCES bookings(id),
  status VARCHAR(20) NOT NULL,
  changed_by UUID REFERENCES users(id),
  note TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);
```

### Booking Flow
```
User App:
1. Browse packages → Select package → View tests + price
2. Select who: self or family member
3. Select address: saved / new
4. Select date → available time slots (filtered by technician availability)
5. Add note for technician
6. Confirm → booking created (status: pending)
7. → Redirect to payment (Phase 3, for now skip to confirmed)

Backend:
- Check technician availability for date+slot+zone
- Assign nearest available technician (or queue for manual assignment)
- Create booking + status log entry
- Send notification to assigned technician

Technician App:
- View today's bookings list
- Accept/view booking details
- Update status: arriving → sampling → completed
- Each status change → log entry + user notification
```

## Related Code Files

### Backend (Create/Modify)
- `backend/src/modules/family/` — Family member CRUD
- `backend/src/modules/booking/` — Booking flow, time slots, status
- `backend/src/modules/booking/service-packages.controller.ts` — Package catalog
- `backend/src/modules/health-metrics/` — Add chart aggregation endpoints, family support
- `backend/prisma/schema.prisma` — Add new tables

### Flutter User App (Create)
- `user_app/lib/features/health/screens/metric-detail-screen.dart` — Charts, history
- `user_app/lib/features/family/` — Family member management
- `user_app/lib/features/booking/` — Booking flow screens
- `packages/cheks_health_charts/` — Line chart widget with period selector

### Flutter Technician App (Create)
- `technician_app/lib/features/bookings/` — Booking list, detail, status update
- `technician_app/lib/core/` — App shell, routing, DI

## Implementation Steps

### 1. Health Metric Charts (Week 1-2)
1. `GET /health-metrics/chart?type=&period=7|30|90&userId=&familyMemberId=` — aggregated chart data
2. `GET /health-metrics/history?type=&page=&limit=` — paginated history list
3. `cheks_health_charts` package: line chart with period toggle (fl_chart)
4. Metric detail screen: chart + evaluation markers + history list
5. Tag-based filtering UI (chips: exercise, fasting, stress, sleep)

### 2. Family Management (Week 2-3)
1. `POST /family-members` — create member (max 10 per user)
2. `GET /family-members` — list all family members
3. `PATCH /family-members/:id` — update member
4. `DELETE /family-members/:id` — soft delete or cascade
5. Health metrics endpoints: accept `familyMemberId` param
6. Flutter: family member list screen
7. Flutter: add/edit family member form
8. Flutter: profile switcher in dashboard header
9. Flutter: medical info section (conditions, allergies, medications)

### 3. Service Package Catalog (Week 3)
1. Seed service packages + tests (Tổng quát, Nhanh, Chuyên sâu)
2. `GET /service-packages` — list active packages with tests
3. `GET /service-packages/:id` — package detail with included tests
4. Flutter: package browse screen (cards with price, test count)
5. Flutter: package detail screen (test list, description, CTA)

### 4. Booking Flow (Week 3-4)
1. `POST /bookings` — create booking with validation
2. `GET /bookings` — user's booking history (paginated)
3. `GET /bookings/:id` — booking detail with status log
4. `GET /bookings/available-slots?date=&zone=` — available time slots
5. `PATCH /bookings/:id/cancel` — cancel with reason
6. Address CRUD: `POST/GET/PATCH/DELETE /addresses`
7. Time slot availability: check technician schedules, prevent double-booking
8. Flutter: booking wizard (package → person → address → time → confirm)
9. Flutter: booking history list
10. Flutter: booking detail with status timeline

### 5. Technician App MVP (Week 4-5)
1. Technician auth (same Firebase flow, role=technician)
2. `GET /technician/bookings?date=` — today's assigned bookings
3. `PATCH /technician/bookings/:id/status` — update status
4. Flutter tech app: booking list grouped by time
5. Flutter tech app: booking detail (address, patient info, package)
6. Flutter tech app: status update buttons (arriving → sampling → completed)
7. Offline queue: store status updates locally, sync when online (Hive/Isar)

## Todo List

- [ ] Health metrics chart aggregation API endpoint
- [ ] Health metric detail screen with line charts (fl_chart)
- [ ] Tag-based metric filtering
- [ ] Family member CRUD (backend + Flutter)
- [ ] Profile switcher: view/add metrics for family members
- [ ] Service packages seed data + API endpoints
- [ ] Package browse + detail screens (Flutter)
- [ ] Address CRUD (backend + Flutter)
- [ ] Booking creation API with slot availability check
- [ ] Booking wizard UI (Flutter user app)
- [ ] Booking history + detail screens
- [ ] Technician app: auth + routing + booking list
- [ ] Technician app: status update flow with offline queue
- [ ] Integration tests for booking + family APIs

## Success Criteria

- Charts render smoothly for 90 days of data
- Family members can be added; metrics tracked per member
- Booking flow completes end-to-end (package → confirm)
- Technician app shows assigned bookings, status updates reach user
- Time slot availability prevents double-booking

## Risk Assessment

| Risk | Mitigation |
|------|------------|
| fl_chart performance with large datasets | Downsample to max 90 points, use continuous aggregates |
| Offline sync conflicts (technician) | Last-write-wins with server timestamp, conflict log |
| Time zone issues (Vietnam = UTC+7) | Store all timestamps as TIMESTAMPTZ, convert on client |
| Booking cancellation race conditions | Optimistic locking via updated_at check |

## Security Considerations

- Family member data: only owner can CRUD
- Technician sees only assigned booking patient info (minimal)
- Booking address encrypted at rest
- Rate limit booking creation (max 5/hour per user)

## Next Steps
→ Phase 3: Payments & Real-time (VietQR, MoMo, WebSocket tracking)
→ Phase 4: Lab Results & Admin (can start in parallel)
