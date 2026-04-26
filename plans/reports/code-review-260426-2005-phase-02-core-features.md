---
type: code-review
phase: 2 - Core Features
date: 2026-04-26
score: 7/10
---

# Phase 2 Code Review: Core Features

## Scope

- **Backend**: 5 modules (family, service-packages, addresses, booking, prisma schema) - 15 files
- **Flutter**: 3 models, 1 API client, 5 screens/widgets - 10 files
- **LOC**: ~1,400 new lines
- **Focus**: Security, correctness, architecture

## Overall Assessment

Solid MVP implementation. Clean module structure, proper auth guards, good status transition machine. Several security gaps in the booking flow need addressing before production.

---

## CRITICAL Issues

### C1. No familyMemberId ownership validation in booking creation

**File**: `backend/src/modules/booking/booking.service.ts:27-69`

The `create()` method accepts `dto.familyMemberId` and passes it directly to the booking without verifying the family member belongs to the requesting user. Any authenticated user can book for another user's family member by guessing/enumerating UUIDs.

**Fix**:
```typescript
if (dto.familyMemberId) {
  const member = await this.prisma.familyMember.findFirst({
    where: { id: dto.familyMemberId, ownerId: userId },
  });
  if (!member) throw new BadRequestException('Thành viên không hợp lệ');
}
```

### C2. No timeSlot validation against allowed values

**File**: `backend/src/modules/booking/dto/create-booking.dto.ts:29-31`

`timeSlot` is validated only as `@IsString()` + `@MaxLength(20)`. A user can submit any string (e.g., `"99:99-99:99"` or `"<script>"`). The `TIME_SLOTS` constant exists in the service but is never used for input validation.

**Fix**: Add `@IsIn(TIME_SLOTS)` or `@Matches(/^\d{2}:\d{2}-\d{2}:\d{2}$/)` to the DTO, or validate in the service before creating.

### C3. Slot availability is global, not per-technician

**File**: `backend/src/modules/booking/booking.service.ts:119-129`

`getAvailableSlots()` counts ALL non-cancelled bookings for a date. If even one booking exists in a slot, the slot is hidden for all users. This means capacity = 1 booking per slot across the entire platform. With multiple technicians, this is incorrect and will block bookings unnecessarily.

**Fix**: Either remove slot filtering entirely (assign slots post-booking) or implement capacity-based logic: `WHERE status NOT IN (cancelled) GROUP BY timeSlot HAVING COUNT(*) >= :maxConcurrent`.

---

## HIGH Priority

### H1. Address default toggle is not transactional

**File**: `backend/src/modules/addresses/addresses.service.ts:11-21, 36-42`

Both `create()` and `update()` unset existing defaults then set the new one in separate queries without a transaction. If the second query fails, all defaults are unset.

**Fix**: Wrap in `this.prisma.$transaction([ ... ])`.

### H2. Technician status DTO accepts raw string, no enum validation

**File**: `backend/src/modules/booking/technician.controller.ts:29-33`

`@Body('status') status: BookingStatus` relies on TypeScript typing which is erased at runtime. NestJS does not validate enum values from `@Body()` without a DTO class + `@IsEnum()`. A technician can send `"admin_override"` or any string.

**Fix**: Create `UpdateBookingStatusDto` with `@IsEnum(BookingStatus)` validation.

### H3. Booking note field in wizard is disconnected

**File**: `cheks/apps/user_app/lib/features/booking/screens/booking_wizard_screen.dart:178-179`

The note TextEditingController on the confirm step is `TextEditingController()` - a new anonymous controller. Its value is never read or passed to `_submit()`. The `_note` field is never assigned from this controller.

**Fix**: Create a named `_noteController` in state, bind it to the field, and read `_noteController.text` in `_submit()`.

### H4. No scheduledDate past-date validation on backend

**File**: `backend/src/modules/booking/booking.service.ts:27`

Users can book for past dates. The DTO only validates format (`@IsDateString()`), not that the date is in the future.

**Fix**: Add validation in service: `if (new Date(dto.scheduledDate) < new Date()) throw new BadRequestException(...)`.

---

## MEDIUM Priority

### M1. Service packages endpoint has no auth guard

**File**: `backend/src/modules/service-packages/service-packages.controller.ts`

Public catalog - may be intentional. But if packages should only be visible to authenticated users, add `@UseGuards(JwtAuthGuard)`. Verify intent.

### M2. Address deletion does not check for active bookings

**File**: `backend/src/modules/addresses/addresses.service.ts:45-52`

Deleting an address that has active bookings would set `addressId` to null (Prisma default). The `addressSnapshot` preserves data, so not data-loss, but the FK becomes null silently.

### M3. BookingListScreen has no pagination support

**File**: `cheks/apps/user_app/lib/features/booking/screens/booking_list_screen.dart:7-12`

The provider calls `getBookings()` with default page=1, limit=10. No infinite scroll or page navigation. Users with >10 bookings cannot see older ones.

### M4. `Roles('technician' as any)` type cast

**File**: `backend/src/modules/booking/technician.controller.ts:13`

The `as any` cast suggests a type mismatch between the `Roles` decorator and the `UserRole` enum. Should use `@Roles(UserRole.technician)` or fix the decorator's type signature.

### M5. Booking creation + status log not in single transaction

**File**: `backend/src/modules/booking/booking.service.ts:48-66`

The booking creation and initial status log are separate queries. If the status log insert fails, you have a booking with no status history.

---

## Positive Observations

1. **Status transition machine** - Clean, well-defined `STATUS_TRANSITIONS` map prevents illegal state changes
2. **Address snapshot pattern** - Booking stores address copy, immune to address edits/deletes
3. **Owner-scoped queries** - Family, addresses, bookings all filter by `userId` from JWT (no user-supplied userId)
4. **Proper `mounted` checks** - All Flutter async callbacks check `mounted` before setState
5. **Prisma schema design** - Good indexing strategy, composite keys for partitioned tables
6. **Modular NestJS structure** - Each domain is a clean, self-contained module

---

## Recommended Actions (Priority Order)

1. **[CRITICAL]** Add familyMemberId ownership check in booking creation
2. **[CRITICAL]** Add timeSlot validation against TIME_SLOTS constant
3. **[CRITICAL]** Fix slot availability to be capacity-based, not boolean
4. **[HIGH]** Wrap address default toggle in transaction
5. **[HIGH]** Create proper DTO for technician status update with @IsEnum
6. **[HIGH]** Fix booking wizard note field controller binding
7. **[HIGH]** Add past-date rejection for scheduledDate
8. **[MEDIUM]** Clarify service-packages auth intent
9. **[MEDIUM]** Add pagination to BookingListScreen

## Unresolved Questions

- Is the service packages catalog intentionally public (no auth)?
- What is the intended booking capacity per time slot? (1 per technician? Global max?)
- Should family member deletion cascade-cancel active bookings?
- Will address management get its own Flutter screen, or is it only via booking wizard?
