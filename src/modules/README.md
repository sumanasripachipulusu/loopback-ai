# Domain Modules (`src/modules/`)

Deterministic backend and business-logic modules live here, organized by capability:

- `auth/` *(Module 1)* — Campus email-domain policy, role guards, session helpers.
- `complaints/` *(Module 2 & 4)* — Validation schemas, state machine transitions, priority scoring.
- `routing/` *(Module 3)* — Category-to-department routing and confidence-threshold fallbacks.
- `evidence/` *(Module 2 & 4)* — File validation and signed Storage URL helpers.
- `notifications/` *(Module 5)* — In-app notification dispatch and Supabase Realtime hooks.
- `clustering/` *(Module 6)* — `pgvector` similarity queries and issue cluster operations.
- `analytics/` *(Module 7)* — SQL-backed KPIs, SLA tracking, and trend aggregations.

No application features are implemented yet in Module 0.
