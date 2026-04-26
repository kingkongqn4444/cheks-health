# Phase 3: Payments & Real-time (Month 3-4)

## Context
- [Plan Overview](plan.md)
- [Phase 2: Core Features](phase-02-core-features.md)
- Depends on: Phase 2 (booking flow working)
- Parallel with: Phase 4 (Lab Results & Admin)

## Overview
- **Priority:** High
- **Status:** Pending
- **Description:** VietQR (SePay), MoMo, COD payment integration. WebSocket real-time booking tracking. FCM push notifications.

## Requirements

### Functional
- VietQR payment via SePay: generate QR → user scans → webhook confirms
- MoMo e-wallet: redirect flow → callback confirms
- COD: technician marks payment collected
- Real-time booking status updates via WebSocket
- Push notifications for booking status, reminders, alerts

### Non-Functional
- Payment webhook processing < 5s
- WebSocket reconnection with exponential backoff
- Push notification delivery rate > 95%
- Payment status idempotent (handle duplicate webhooks)

## Architecture

### Database Schema (Phase 3 additions)
```sql
-- Payments
CREATE TABLE payments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id UUID NOT NULL REFERENCES bookings(id),
  method VARCHAR(20) NOT NULL,       -- vietqr, momo, cod
  amount DECIMAL(12,0) NOT NULL,     -- VND
  status VARCHAR(20) DEFAULT 'pending', -- pending, processing, completed, failed, refunded
  transaction_ref VARCHAR(100),       -- SePay/MoMo transaction ID
  provider_data JSONB,               -- Raw response from payment provider
  paid_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX idx_payments_booking ON payments(booking_id);
CREATE INDEX idx_payments_ref ON payments(transaction_ref);

-- FCM device tokens
CREATE TABLE devices (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  fcm_token TEXT NOT NULL,
  platform VARCHAR(10),              -- ios, android
  is_active BOOLEAN DEFAULT true,
  last_used_at TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE UNIQUE INDEX idx_devices_token ON devices(fcm_token);
CREATE INDEX idx_devices_user ON devices(user_id);

-- Notifications (partitioned)
CREATE TABLE notifications (
  id UUID DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id),
  type VARCHAR(30) NOT NULL,         -- booking_status, health_alert, reminder, result_ready
  title_vi TEXT NOT NULL,
  body_vi TEXT NOT NULL,
  data JSONB,                        -- deep link info, booking_id, etc.
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);
CREATE INDEX idx_notifications_user ON notifications(user_id, created_at DESC);
```

### Payment Flow Detail
```
VietQR (SePay):
  User → POST /payments/vietqr { bookingId }
  Backend → SePay API: create payment request
  Backend → return { qrCodeUrl, amount, bankInfo }
  User → scans QR with banking app → pays
  SePay → POST /webhooks/sepay { transactionRef, amount, status }
  Backend → verify signature → update payment → update booking status
  Backend → notify user via WebSocket + FCM

MoMo:
  User → POST /payments/momo { bookingId }
  Backend → MoMo API: create payment request
  Backend → return { deeplink, webUrl }
  User → redirected to MoMo app → confirms payment
  MoMo → POST /webhooks/momo { orderId, resultCode }
  Backend → verify signature → update payment → update booking status

COD:
  Booking created with payment method=cod, status=pending
  Technician completes service
  Technician → POST /technician/bookings/:id/collect-payment
  Backend → create payment record (status=completed) → update booking
```

### WebSocket Architecture
```
Flutter App ←──Socket.IO──→ NestJS WS Gateway ←──Redis Pub/Sub──→ Backend Events

Rooms:
- user:{userId}        → personal updates
- booking:{bookingId}  → booking-specific updates
- technician:{techId}  → technician-specific updates

Events (server → client):
- booking:status_changed  { bookingId, status, timestamp }
- booking:technician_eta  { bookingId, etaMinutes }
- payment:confirmed       { bookingId, paymentId }
- notification:new        { notification object }

Events (client → server):
- booking:subscribe       { bookingId }
- booking:unsubscribe     { bookingId }
```

## Related Code Files

### Backend (Create)
- `backend/src/modules/payment/payment.module.ts`
- `backend/src/modules/payment/payment.controller.ts` — Create payment endpoints
- `backend/src/modules/payment/payment.service.ts` — Payment orchestration
- `backend/src/modules/payment/providers/sepay.provider.ts` — SePay VietQR integration
- `backend/src/modules/payment/providers/momo.provider.ts` — MoMo integration
- `backend/src/modules/payment/webhooks.controller.ts` — Webhook receivers
- `backend/src/modules/notification/notification.module.ts`
- `backend/src/modules/notification/notification.service.ts` — FCM + in-app
- `backend/src/modules/notification/fcm.service.ts` — Firebase Cloud Messaging
- `backend/src/gateway/ws.gateway.ts` — Socket.IO gateway
- `backend/src/gateway/ws-auth.guard.ts` — WebSocket auth middleware

### Flutter (Create/Modify)
- `packages/cheks_api/lib/src/ws-client.dart` — Socket.IO client wrapper
- `user_app/lib/features/booking/screens/payment-screen.dart`
- `user_app/lib/features/booking/widgets/vietqr-payment.dart`
- `user_app/lib/features/booking/widgets/booking-status-tracker.dart`
- `user_app/lib/features/notifications/` — Notification center
- `technician_app/lib/features/bookings/widgets/collect-payment.dart`

## Implementation Steps

### 1. Payment Module (Week 1-2)
1. Create payment module with provider pattern (interface + SePay/MoMo/COD implementations)
2. SePay integration: API client, QR generation, webhook handler
3. MoMo integration: API client, redirect URL, IPN callback handler
4. Webhook signature verification for both providers
5. Idempotent webhook processing (check transaction_ref before processing)
6. Payment status state machine: pending → processing → completed/failed
7. Link payment completion to booking status update
8. COD: technician endpoint to mark payment collected

### 2. Flutter Payment UI (Week 2-3)
1. Payment method selection screen (VietQR / MoMo / COD)
2. VietQR: display QR code, amount, bank info, auto-poll or WebSocket for confirmation
3. MoMo: deep link to MoMo app, handle return callback
4. COD: confirmation screen with booking summary
5. Payment success/failure screens
6. Booking detail: show payment status

### 3. WebSocket Gateway (Week 3)
1. NestJS WebSocket gateway with Socket.IO adapter
2. Redis adapter for Socket.IO (multi-instance support)
3. JWT authentication on WebSocket connection handshake
4. Room management: join/leave user and booking rooms
5. Event emission from services (booking status, payment, notifications)
6. Flutter: Socket.IO client with auto-reconnect, exponential backoff
7. Flutter: Riverpod provider for WebSocket state management
8. Technician app: real-time new booking assignment alerts

### 4. Push Notifications (Week 4)
1. FCM service: send to device token, topic, or multicast
2. Device token registration: `POST /devices` (on app launch)
3. Token refresh handling (FCM token rotation)
4. Notification templates (Vietnamese):
   - Booking confirmed: "Lịch hẹn đã được xác nhận"
   - Technician arriving: "Kỹ thuật viên đang đến"
   - Sampling started: "Đang lấy mẫu"
   - Booking completed: "Dịch vụ hoàn thành"
   - Payment confirmed: "Thanh toán thành công"
5. In-app notification storage + read status
6. `GET /notifications?page=&limit=` — paginated notification list
7. `PATCH /notifications/:id/read` — mark as read
8. Flutter: notification center screen with badge count
9. Flutter: FCM foreground/background handlers
10. Technician app: FCM for new booking assignment

## Todo List

- [ ] Payment module with provider pattern (SePay, MoMo, COD)
- [ ] SePay VietQR integration + webhook handler
- [ ] MoMo payment integration + IPN handler
- [ ] Webhook signature verification + idempotency
- [ ] Flutter payment screens (QR display, MoMo redirect, COD)
- [ ] WebSocket gateway with Redis adapter
- [ ] WS auth, room management, event emission
- [ ] Flutter Socket.IO client with auto-reconnect
- [ ] Real-time booking status tracker widget
- [ ] FCM service + device token management
- [ ] Notification templates (Vietnamese)
- [ ] In-app notification center (backend + Flutter)
- [ ] Technician app: collect payment + real-time alerts
- [ ] Payment integration tests + webhook simulation tests

## Success Criteria

- VietQR: QR displayed → user pays → webhook confirms → booking updates < 10s
- MoMo: redirect → pay → callback → booking updates
- COD: technician marks collected → booking + payment updated
- WebSocket: status changes appear in real-time on user app
- Push notifications delivered when app is backgrounded
- Notification center shows history with read/unread state

## Risk Assessment

| Risk | Mitigation |
|------|------------|
| SePay webhook delays | Show "processing" state, poll as fallback |
| MoMo sandbox limitations | Test with real sandbox credentials early |
| WebSocket connections dropping on mobile | Exponential backoff, fallback to polling |
| Duplicate webhook calls | Idempotent processing via transaction_ref unique check |
| FCM token expiry | Re-register on each app launch, handle token refresh |

## Security Considerations

- Webhook endpoints: verify HMAC signatures, IP whitelist if possible
- Payment amounts validated server-side (never trust client amount)
- WebSocket auth: verify JWT on handshake, reject expired tokens
- Rate limit payment creation (prevent abuse)
- Log all payment events for audit trail
- Never store full card/bank details (PCI compliance N/A — using redirects)

## Next Steps
→ Phase 5: Polish & Launch (after Phase 4 completes)
