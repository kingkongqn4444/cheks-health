# Phase 6: Post-Launch Expansion

## Context
- [Plan Overview](plan.md)
- Depends on: Phase 5 (app live in stores)

## Overview
- **Priority:** Low (post-launch roadmap)
- **Status:** Pending
- **Description:** AI health analysis, Apple Health/Google Fit sync, wearable integration, ecosystem expansion

## Features

### 1. AI Health Analysis
- Trend detection: flag declining metrics over 30/90 days
- Personalized recommendations based on full health profile
- Natural language summary: "Huyết áp của bạn có xu hướng tăng trong 2 tuần qua..."
- **Approach:** Start with enhanced rule-based logic, graduate to LLM-based analysis
- Consider: Claude API for Vietnamese health summaries (with medical disclaimer)

### 2. Apple Health / Google Fit Sync
- Read: heart rate, blood pressure, steps, weight, BMI from device
- Write: manually entered Cheks metrics back to Health platforms
- Sync frequency: on app launch + background refresh
- **Flutter packages:** health (pub.dev) wraps HealthKit + Google Fit
- Requires HealthKit entitlement (Apple) + Google Fit permissions

### 3. Wearable Integration
- Priority: Apple Watch, Samsung Galaxy Watch, Xiaomi Mi Band
- Real-time heart rate, SpO2, sleep data
- Auto-record metrics from wearable → Cheks
- **Approach:** Via Apple Health/Google Fit bridge (not direct SDK)

### 4. Ecosystem Expansion
- **Pharmacy integration:** Recommend/order medications based on results
- **Insurance integration:** Share health data with insurers (user consent)
- **Nutrition:** Diet recommendations based on health profile
- **Telemedicine:** Video consultation with doctors
- Each integration = separate module, partner API integration

## Implementation Notes
- AI features: start simple (rule engine), validate with users before investing in ML
- Health platform sync: requires app store re-review (HealthKit entitlement)
- Ecosystem partners: business development prerequisite before technical work
- All expansions should be feature-flagged for gradual rollout

## Todo List
- [ ] Enhanced rule-based trend analysis
- [ ] AI/LLM health summary exploration (Claude API)
- [ ] Apple Health / Google Fit sync (health package)
- [ ] Wearable data bridge via health platforms
- [ ] Pharmacy partner API integration
- [ ] Insurance data sharing (consent-based)
- [ ] Telemedicine video consultation module

## Success Criteria
- AI analysis provides actionable insights (user satisfaction survey > 4/5)
- Health sync captures 80%+ of available device metrics
- Each ecosystem partner integration live with real transactions
