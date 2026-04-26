# Cheks Health Ecosystem - Development Roadmap

**Last Updated:** 2026-04-26
**Project Status:** Phase 1 Implementation (Code Complete - Pending Review)

## Roadmap Timeline

```
2026 Q2                2026 Q3              2026 Q4              2027 Q1
├─ Phase 1 ────────┐
│  Foundation      │
│  Code: DONE      │
│  Review: PENDING │
│                  └──► Phase 2 ────────┐
│                       Core Features   │
│                       Planning        │
│                       Implementation  │
│                                       ├──► Phase 3 ────────┐
│                                       │    Payments &      │
│                                       │    Real-time       │
│                                       │    Parallel with 4 │
│                                       │                    ├──► Phase 5 ───────┐
│                                       ├──► Phase 4 ────────┤                   │
│                                       │    Lab Results &   │                   ├──► Phase 6
│                                       │    Admin           │                   │    Post-Launch
│                                       │                    └──► Polish & ──────┘
│                                       │         Launch
│                                       │
│                                       └──────────────────►
```

## Phase Breakdown

### Phase 1: Foundation (Code Complete - Pending Review)
**Duration:** Months 1-2 (2026-04-26 start)
**Status:** In Progress (Code Done, Review Pending)
**Deliverables:** 72 files created

#### Completed:
- Flutter monorepo setup with melos
- 5 shared packages (core, api, auth, ui, health_charts)
- NestJS backend: auth, users, health-metrics modules
- Prisma schema with monthly partitioning
- Docker Compose for local PostgreSQL + Redis
- User app: 6 screens (splash, onboarding, auth, dashboard, health, profile)
- Technician app: skeleton structure
- GitHub Actions CI/CD pipeline skeleton

#### Next:
- Code review and fixes
- Integration testing
- AWS infrastructure provisioning
- Phase 2 kickoff

**Success Metrics:**
- All code compiles without errors
- Unit test coverage > 70%
- Backend API docs complete
- Flutter app runs on iOS & Android emulator

---

### Phase 2: Core Features (Not Started)
**Duration:** Months 2-3
**Status:** Pending
**Effort:** 4+ weeks

#### Planned Features:
- Family member profile management
- Advanced dashboard with charts and analytics
- Booking system foundation (no payment yet)
- Technician app development (UI structure)
- Push notifications (FCM setup)
- Offline data sync

#### Key Tasks:
- [ ] Family profiles CRUD API
- [ ] Family UI screens (add, list, manage)
- [ ] Dashboard enhancements (date range filters, metric comparisons)
- [ ] Chart components (historical trends)
- [ ] Booking CRUD API (no payment integration)
- [ ] Technician app screens (booking list, map view)
- [ ] FCM integration (backend + Flutter)
- [ ] Offline sync library

#### Dependencies:
- Phase 1 code review complete
- AWS infrastructure ready

---

### Phase 3: Payments & Real-time (Not Started)
**Duration:** Months 3-4
**Status:** Pending
**Effort:** 4 weeks
**Parallel with:** Phase 4

#### Planned Features:
- Payment integration (VietQR/SePay, MoMo, COD)
- WebSocket real-time technician tracking
- Booking status updates (live)
- Payment status notifications
- Refund handling

#### Key Tasks:
- [ ] Payment gateway integration (SePay, MoMo)
- [ ] Payment API endpoints
- [ ] Payment UI (checkout flow)
- [ ] WebSocket server (Socket.IO setup)
- [ ] Real-time booking tracking
- [ ] Payment status notifications
- [ ] Webhook handling from payment providers

#### Dependencies:
- Phase 2 complete
- Payment provider accounts activated

---

### Phase 4: Lab Results & Admin (Not Started)
**Duration:** Months 4-5
**Status:** Pending
**Effort:** 4 weeks
**Parallel with:** Phase 3

#### Planned Features:
- Lab result management (upload, view, history)
- Admin dashboard (Next.js web app)
- Admin user management
- Metric threshold management
- Booking analytics
- System monitoring

#### Key Tasks:
- [ ] Lab result storage (S3 + metadata)
- [ ] Lab result CRUD API
- [ ] Lab result display in user app
- [ ] Next.js admin setup
- [ ] Admin auth (separate from user app)
- [ ] User management UI
- [ ] Analytics dashboard
- [ ] Threshold management UI
- [ ] System health monitoring

#### Dependencies:
- Phase 2 complete
- Phase 3 partial (payments working)

---

### Phase 5: Polish & Launch (Not Started)
**Duration:** Months 5-6
**Status:** Pending
**Effort:** 2-3 weeks

#### Planned Features:
- Performance optimization
- Security hardening
- User testing & feedback
- Bug fixes and refinement
- Production deployment
- Monitoring setup

#### Key Tasks:
- [ ] Load testing and optimization
- [ ] Security audit
- [ ] UAT with stakeholders
- [ ] Bug fixes based on testing
- [ ] Production deployment
- [ ] Monitoring dashboards
- [ ] Runbooks and incident response
- [ ] User documentation
- [ ] Release notes

#### Dependencies:
- Phase 3 complete
- Phase 4 complete

---

### Phase 6: Post-Launch Expansion (Backlog)
**Duration:** Post-launch (Month 6+)
**Status:** Pending
**Effort:** TBD

#### Planned Features:
- Advanced analytics (trends, predictions)
- AI-driven insights (health recommendations)
- Wearable device integration
- Telemedicine consultation features
- Insurance integration
- Multi-language support (beyond Vietnamese)

---

## Risk Management

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| Firebase rate limits | Medium | High | Monitor, plan eSMS fallback |
| AWS cost overrun | Medium | Medium | Set up billing alerts, auto-scaling limits |
| Database partitioning issues | Low | High | Test early, document procedures |
| Team member turnover | Low | Medium | Comprehensive documentation, knowledge sharing |
| Third-party API outages | Medium | High | Design offline fallbacks, retry logic |

## Success Criteria by Phase

### Phase 1
- ✓ Code compiles (all 72 files)
- ✓ Backend APIs functional (auth, users, health-metrics)
- ✓ Flutter app runs on simulator
- [ ] Integration tests passing
- [ ] API documentation complete
- [ ] Code review approved

### Phase 2
- Family profiles work end-to-end
- Dashboard shows chart visualizations
- Booking system CRUD working
- Technician app has functional UI
- Push notifications deliver correctly

### Phase 3
- Payment flow works end-to-end
- Real-time tracking visible in app
- WebSocket reconnection works
- Refund handling tested

### Phase 4
- Lab results upload and display
- Admin dashboard functional
- Analytics showing correct data
- Threshold changes reflect in evaluations

### Phase 5
- All user testing feedback resolved
- Performance benchmarks met
- Security audit passed
- Production deployment successful

---

## Resource Allocation

| Role | Phase 1 | Phase 2 | Phase 3 | Phase 4 | Phase 5 |
|------|---------|---------|---------|---------|---------|
| Flutter Lead | 100% | 80% | 60% | 40% | 50% |
| Flutter Dev | 100% | 100% | 80% | 60% | 50% |
| Backend Lead | 100% | 60% | 80% | 40% | 40% |
| Backend Dev | 100% | 100% | 100% | 100% | 50% |
| Full-stack | 20% | 40% | 40% | 100% | 80% |
| DevOps (0.5) | 50% | 30% | 30% | 30% | 50% |
| QA (0.5) | 50% | 50% | 50% | 50% | 100% |

---

## Dependencies & Critical Path

```
Phase 1 (Foundation)
        ├─► Firebase setup
        ├─► AWS infrastructure
        └─► NestJS backend + Prisma
              │
              └──────► Phase 2 (Core Features)
                             │
                             ├──► Phase 3 (Payments & Real-time)
                             │           │
                             │           └──► Phase 5 (Polish & Launch)
                             │
                             └──► Phase 4 (Lab Results & Admin)
                                         │
                                         └──► Phase 5 (Polish & Launch)
```

Phase 1 is the critical path blocker. Phase 3 and 4 can run in parallel after Phase 2.

---

## Review Schedule

- **Weekly:** Sprint standups, blockers review
- **Bi-weekly:** Phase progress review, risk assessment
- **Monthly:** Stakeholder review, timeline adjustment
- **Phase-end:** Gate review before next phase kickoff
