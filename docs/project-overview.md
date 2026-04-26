# Cheks Health Ecosystem - Project Overview

**Project:** Health Management Platform for Vietnam Market
**Created:** 2026-04-26
**Status:** Phase 1 Implementation (Code Complete - Pending Review)
**Team Size:** 5+ developers
**Timeline:** 6 months

## Vision

Cheks is a comprehensive health management platform enabling Vietnamese users to:
- Track personal health metrics (blood pressure, heart rate, BMI, glucose, etc.)
- Book at-home lab testing appointments
- Manage family member profiles
- View real-time technician tracking
- Access lab results and health insights
- Make secure payments via multiple methods

## Core Features by Phase

| Phase | Features | Timeline |
|-------|----------|----------|
| 1 | Foundation: Auth, user profiles, health metrics CRUD, basic dashboard | Months 1-2 |
| 2 | Core features: Family profiles, dashboard enhancements, booking foundation | Months 2-3 |
| 3 | Payments & real-time: Payment integration, WebSocket tracking | Months 3-4 |
| 4 | Lab results & admin: Lab result management, admin dashboard | Months 4-5 |
| 5 | Polish & launch: QA, performance tuning, deployment | Months 5-6 |
| 6 | Post-launch expansion: Advanced analytics, AI insights | Post-launch |

## Technology Stack

### Frontend
- **Flutter:** Cross-platform mobile (iOS/Android)
- **Monorepo:** Melos for workspace management
- **State Management:** Riverpod
- **UI Framework:** Flutter Material Design 3
- **Storage:** flutter_secure_storage for tokens

### Backend
- **Framework:** NestJS (modular monolith)
- **Database:** PostgreSQL (RDS) with monthly partitioning
- **Cache:** Redis (ElastiCache)
- **Auth:** Firebase Auth (phone OTP) + JWT
- **Real-time:** WebSocket (Socket.IO)
- **File Storage:** AWS S3
- **Admin:** Next.js web dashboard

### Infrastructure
- **Cloud:** AWS (RDS, ElastiCache, S3, ECS/EC2, CloudFront)
- **Region:** ap-southeast-1 (Singapore)
- **CI/CD:** GitHub Actions
- **Monitoring:** CloudWatch, error tracking (Sentry)

## Team Roles

- **Flutter Lead:** User app, shared packages architecture
- **Flutter Dev:** Technician app, shared components
- **Backend Lead:** NestJS architecture, auth, real-time
- **Backend Dev:** Booking, payments, notifications, file storage
- **Full-stack:** Admin web dashboard (Next.js)
- **DevOps (0.5):** AWS infrastructure, CI/CD
- **QA (0.5):** Testing, UAT

## Key Architectural Decisions

1. **Modular Monolith:** NestJS modules enable independent feature scaling
2. **Partitioned Health Metrics:** Monthly partitioning on PostgreSQL from day 1 for scalability
3. **Firebase Auth:** Reduces OTP complexity, backend validates via Admin SDK
4. **JSONB for Metrics:** Flexible schema for different metric types without migrations
5. **Melos Monorepo:** Shared packages enable code reuse across Flutter apps
6. **Socket.IO for Real-time:** Easier integration than raw WebSocket, scales with Redis

## Development Approach

- **Version Control:** Git with feature branches
- **Code Standards:** ESLint, Prettier, Dart analyzer
- **Testing:** Unit + integration tests, widget tests for Flutter
- **CI/CD:** Automated lint → test → build pipeline
- **Deployment:** Staging first, then production
- **Documentation:** Living documentation in `/docs` with updates per milestone

## Current Phase Status

**Phase 1: Foundation - Code Complete, Pending Review**

Completed implementation:
- 72 files created across backend and frontend
- NestJS modules fully functional (auth, users, health-metrics)
- Flutter monorepo with 5 shared packages
- User app with 6 core screens (onboarding, auth, dashboard, health metrics)
- Technician app skeleton for Phase 2 development
- Docker Compose for local development
- Prisma schema with table partitioning
- CI/CD pipeline structure

Next actions:
- Code review and refinement
- Integration testing
- AWS infrastructure provisioning
- Phase 2 planning and kickoff

## Related Documentation

- [Development Roadmap](development-roadmap.md)
- [Project Changelog](project-changelog.md)
- [System Architecture](system-architecture.md)
- [Code Standards](code-standards.md)
- [Implementation Plan](../plans/260426-1926-cheks-health-ecosystem/plan.md)
