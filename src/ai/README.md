# AI Orchestration Layer (`src/ai/`)

All Gemini API integrations will be isolated here starting in **Module 3** so the provider remains swappable, server-only, and resilient to free-tier quota limits:

- `client.ts` — Server-only Gemini SDK wrapper with timeout and retry guards.
- `schemas.ts` — Zod schemas constraining all structured AI JSON outputs.
- `prompts/` — Versioned prompt templates (triage, PII warning, summary, insights).
- `triage.ts` — Categorization, urgency signals, summary, and PII check.
- `embeddings.ts` — Vector embeddings for duplicate detection & recurring clusters.
- `insights.ts` — Narrative briefs computed over verified SQL metrics.
- `fallback.ts` — Deterministic keyword fallback if AI is temporarily unavailable.

API keys must **never** be imported or exposed in Client Components.
