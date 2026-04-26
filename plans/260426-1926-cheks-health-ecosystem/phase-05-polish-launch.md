# Phase 5: Polish & Launch (Month 5-6)

## Context
- [Plan Overview](plan.md)
- Depends on: Phase 3 + Phase 4 complete

## Overview
- **Priority:** Medium
- **Status:** Pending
- **Description:** Notification center, dark mode, settings, performance optimization, security audit, beta testing, App Store/Play Store submission

## Requirements

### Functional
- In-app notification center with filters (all/unread/by type)
- Dark mode toggle (system default, light, dark)
- Settings: account management, security, privacy, support
- Account deletion (Apple + PDPA requirement)
- Data export (PDPA right)
- Onboarding intro slides for first-time users

### Non-Functional
- App cold start < 2s
- API p95 < 200ms under 1000 concurrent users
- Crash rate < 0.1%
- App size < 50MB (iOS), < 30MB (Android APK)
- Accessibility: minimum AA contrast, screen reader labels

## Implementation Steps

### 1. Notification Center (Week 1)
1. Flutter: notification list with tabs (All / Unread)
2. Filter by type: booking, health alert, result, system
3. Swipe to mark read, mark all read
4. Badge count on bottom nav icon
5. Tap notification → deep link to relevant screen
6. Pull-to-refresh + infinite scroll pagination

### 2. Dark Mode (Week 1)
1. Extend `CheksTheme` with dark color palette
2. Theme mode setting: system/light/dark (stored in SharedPreferences)
3. Verify all screens render correctly in dark mode
4. Charts, status badges, evaluation colors adapt to theme

### 3. Settings & Account (Week 2)
1. Settings screen: account, security, privacy, about, support
2. Change password (Firebase Auth reauthenticate + update)
3. Manage login devices: list active sessions, revoke
4. Privacy policy + terms of service screens (WebView or static)
5. Account deletion flow:
   - Confirm with password/OTP
   - `DELETE /users/me` → soft-delete, schedule hard-delete in 30 days
   - Cancel deletion within grace period
6. Data export: `POST /users/me/export` → generate ZIP (profile + metrics + results)
   - Background job → notify when ready → download link (S3, 24h expiry)
7. Contact support: in-app form → email or Zalo link

### 4. Onboarding (Week 2)
1. Splash screen with Cheks logo + animation
2. Intro slides (4 screens from PRD):
   - "Theo dõi sức khỏe nhanh chóng"
   - "Bảo vệ sức khỏe cho cả gia đình"
   - "Dịch vụ xét nghiệm uy tín"
   - "Bảo mật thông tin sức khỏe"
3. Show once (flag in SharedPreferences), skip button
4. Smooth page transition animations

### 5. Performance Optimization (Week 3)
1. **Backend:**
   - Query analysis: EXPLAIN ANALYZE on all major queries
   - Add missing indexes, optimize N+1 queries
   - Redis caching: service packages (5min TTL), metric evaluations (1hr TTL)
   - Response compression (gzip)
   - Connection pooling tuning (PG + Redis)
2. **Flutter:**
   - Lazy loading for list screens (pagination)
   - Image caching (cached_network_image)
   - Widget rebuild profiling (DevTools)
   - Reduce app bundle: tree-shake, deferred components
   - Optimize chart rendering (limit data points)
3. **Infrastructure:**
   - CloudFront CDN for S3 assets
   - Auto-scaling policies for ECS
   - RDS read replica if needed
   - CloudWatch dashboards + alerts

### 6. Security Audit (Week 3-4)
1. OWASP Mobile Top 10 checklist review
2. API security: rate limiting on all endpoints, input validation audit
3. SQL injection: verify Prisma parameterized queries
4. XSS prevention on admin dashboard (CSP headers, sanitization)
5. Auth: token expiry verification, session management review
6. Data encryption: verify PII encryption at rest + transit
7. Dependency audit: `npm audit`, `flutter pub outdated`
8. Penetration test on staging (manual or automated with OWASP ZAP)
9. Fix all critical/high findings before launch

### 7. Beta Testing (Week 4-5)
1. TestFlight (iOS) + Firebase App Distribution (Android)
2. Internal team testing (1 week)
3. Closed beta: 50-100 users (friends, family, partner employees)
4. Bug tracking: GitHub Issues or Linear
5. Crash monitoring: Firebase Crashlytics
6. Analytics: Firebase Analytics (screen views, events, funnels)
7. Feedback collection: in-app feedback form or Google Form

### 8. App Store Submission (Week 5-6)
1. **Apple App Store:**
   - App Store Connect setup: app listing, screenshots, description (Vietnamese)
   - Privacy nutrition labels (health data declaration)
   - App Review guidelines compliance check
   - HealthKit entitlement NOT needed (manual entry, not device sync)
   - Submit for review (allow 1-2 weeks buffer for rejection cycles)
2. **Google Play Store:**
   - Play Console setup: listing, screenshots, description
   - Data safety section
   - Health app policy compliance
   - Content rating questionnaire
   - Internal testing → Closed testing → Production

## Todo List

- [ ] Notification center UI with filters + deep links
- [ ] Dark mode theme + toggle setting
- [ ] Settings screens (account, security, privacy, support)
- [ ] Account deletion flow (soft-delete + 30-day grace)
- [ ] Data export feature (background job → ZIP download)
- [ ] Onboarding splash + intro slides
- [ ] Backend performance: query optimization, caching, compression
- [ ] Flutter performance: lazy loading, image cache, profiling
- [ ] AWS: CloudFront CDN, auto-scaling, monitoring dashboards
- [ ] Security audit (OWASP checklist, dependency audit, pen test)
- [ ] Fix all critical/high security findings
- [ ] Beta testing (TestFlight + Firebase App Distribution)
- [ ] Crash monitoring + analytics setup
- [ ] App Store Connect listing + submission
- [ ] Google Play Console listing + submission
- [ ] Technician app: beta distribution to field team

## Success Criteria

- All screens work in light + dark mode
- Account deletion + data export functional
- API p95 < 200ms under load test (1000 concurrent)
- Zero critical security findings
- Beta users complete core flows without blocking bugs
- Both app stores accept submission

## Risk Assessment

| Risk | Mitigation |
|------|------------|
| Apple rejection (health claims) | Avoid medical advice language, use "wellness tracking" framing |
| App Store review delays | Submit 2 weeks before target launch date |
| Performance issues at scale | Load test with k6 before launch, have scaling plan ready |
| Beta feedback overwhelming | Prioritize P0/P1 bugs only, defer feature requests to post-launch |

## Security Considerations

- Account deletion must be complete (Apple requirement since 2022)
- Data export must include all personal data (PDPA)
- Rate limiting: 100 req/min per user, 10 req/min for auth endpoints
- CSP headers on admin dashboard
- Secrets in AWS SSM Parameter Store, not env files

## Next Steps
→ Phase 6: Post-Launch Expansion (AI, wearables, ecosystem)
