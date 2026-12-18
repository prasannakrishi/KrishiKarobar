<!-- Migrated and adapted for KrishiKarobar Stage 1 planning. Source authority: approved planning baseline. -->
# Crop Planning, Work Scheduling, and Reminders

## 1. Crop Season plan

Crop planning is a structured business module, not a free-text note. A plan may include:

- Crop and variety
- Organization, Site, and Plot assignment
- Planting/transplanting date
- Expected harvest date
- Fertilizer and soil-input plan
- Irrigation plan
- Pesticide/crop-protection plan
- Labor plan
- Budget and expected cost
- Production target and expected yield

## 2. Schedule record

A scheduled task should support:

- Planned date and optional time
- Organization, Site, Plot, and Crop Season
- Task category and description
- Assigned responsible app user/supervisor
- Worker list or planned worker count
- Planned quantity and unit, where relevant
- Status: planned, assigned, in progress, completed, rescheduled, or cancelled
- Actual completion details and timestamps

## 3. Lifecycle

`Create crop plan → Schedule operation → Assign responsible user → Execute and record → Complete or reschedule → Compare planned vs actual`

Operational records such as attendance, expenses, and input usage should be linkable to the related schedule and Crop Season where relevant.

## 4. Reminders and notifications

Potential reminder events include upcoming irrigation, fertilizer, crop-protection work, labor schedules, overdue tasks, and important organization notices.

- Pro: basic reminders according to the final entitlement definition.
- Max: advanced reminders and targeted push notifications to selected authorized app users.
- FCM is for app users. Workers without app accounts require a separately integrated external messaging channel.

Do not send pesticide or other safety-critical instructions without appropriate user review and clear product/label guidance.

## 5. Planning limits

Plan limits apply to active Crop Seasons. Active Crop Season and schedule-item quotas are not yet approved for the Basic/Pro/Max/Ultra plans. Keep limits backend-configurable and do not hardcode the former 15-season Max proposal. Enforce only approved entitlements once finalized.
