---
status: pending
title: Cheks Health Ecosystem - Implementation Plan
brainstorm: ../reports/brainstorm-260426-1926-cheks-health-ecosystem.md
created: 2026-04-26
---

# Cheks Health Ecosystem - Implementation Plan

## Overview

Health management platform for Vietnam market: metrics tracking, at-home lab booking, family profiles, real-time technician tracking.

**Stack:** Flutter monorepo (2 apps) + NestJS modular monolith + PostgreSQL + Redis + AWS
**Timeline:** 6 months, 5+ devs

## Phases

| # | Phase | Status | Priority | Effort |
|---|-------|--------|----------|--------|
| 1 | [Foundation](phase-01-foundation.md) | In Progress (Code Complete - Pending Review) | Critical | Month 1-2 |
| 2 | [Core Features](phase-02-core-features.md) | Pending | Critical | Month 2-3 |
| 3 | [Payments & Real-time](phase-03-payments-realtime.md) | Pending | High | Month 3-4 |
| 4 | [Lab Results & Admin](phase-04-lab-results-admin.md) | Pending | High | Month 4-5 |
| 5 | [Polish & Launch](phase-05-polish-launch.md) | Pending | Medium | Month 5-6 |
| 6 | [Post-Launch Expansion](phase-06-post-launch.md) | Pending | Low | Post-launch |

## Dependencies

```
Phase 1 (Foundation) ─────► Phase 2 (Core Features)
                                    │
                                    ├──► Phase 3 (Payments & Real-time)
                                    │
                                    └──► Phase 4 (Lab Results & Admin)
                                              │
                                              ▼
                                    Phase 5 (Polish & Launch)
                                              │
                                              ▼
                                    Phase 6 (Post-Launch)
```

Phase 3 and 4 can run in parallel after Phase 2. Phase 5 depends on 3+4 completion.

## Key Architecture

- **Flutter monorepo** (melos): `user_app` + `technician_app` + shared packages
- **NestJS modular monolith**: auth, users, family, health-metrics, booking, payment, notification, file-storage, lab-results, admin
- **PostgreSQL (RDS)**: Monthly partitioning on health_metrics, notifications, booking_status_logs
- **Redis (ElastiCache)**: Cache + Socket.IO adapter
- **WebSocket (Socket.IO)**: Real-time booking tracking
- **Firebase Auth**: Phone OTP
- **Payments**: VietQR (SePay) + MoMo + COD
- **Admin**: Next.js web dashboard

## Team Allocation

| Role | Scope |
|------|-------|
| Flutter Lead | User app, shared packages |
| Flutter Dev | Technician app, shared components |
| Backend Lead | NestJS architecture, auth, health metrics, WebSocket |
| Backend Dev | Booking, payment, notifications, file storage |
| Full-stack | Admin web dashboard (Next.js) |
| DevOps (0.5) | AWS infra, CI/CD |
| QA (0.5) | Testing, UAT |
