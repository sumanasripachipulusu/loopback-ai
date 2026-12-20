# LOOPBACK AI

An AI-powered campus feedback and issue resolution platform enabling **verified anonymous reporting**, **intelligent complaint routing**, and **evidence-based resolution tracking**.

> **Current Status:** Module 0 (Foundation & Setup) complete. Feature implementation begins in Module 1 after approval.

---

## Tech Stack (Free-Tier First)

- **Framework:** Next.js (App Router) + TypeScript
- **Styling & UI:** Tailwind CSS + `shadcn/ui` primitives + Lucide Icons
- **Backend & Database:** Supabase PostgreSQL + `pgvector` + Row-Level Security (RLS)
- **Realtime & Notifications:** In-app notifications via Supabase Realtime *(email delivery via Resend deferred to a later module)*
- **AI Layer *(Module 3+)*:** Google Gemini API (free tier, strictly server-side)
- **Validation:** Zod
- **Deployment & CI:** Vercel (Hobby) + GitHub Actions

---

## Project Structure

```text
loopback-ai/
├── .github/workflows/ci.yml              # Automated typecheck, lint, and build
├── public/                               # Static assets
├── supabase/
│   ├── migrations/
│   │   └── 0001_initial_schema.sql       # Schema, pgvector, RLS, anonymous identity vault
│   └── seed.sql                          # 10 initial campus departments (idempotent)
├── src/
│   ├── app/
│   │   ├── api/health/route.ts           # Safe config health check (no secrets)
│   │   ├── globals.css                   # Tailwind CSS theme styles
│   │   ├── layout.tsx                    # Root layout and metadata
│   │   └── page.tsx                      # Module 0 foundation overview page
│   ├── components/
│   │   └── ui/                           # Reusable shadcn/ui primitives (button, card, badge)
│   ├── lib/
│   │   ├── constants/departments.ts      # Shared initial campus departments
│   │   ├── supabase/                     # Browser, server, and middleware client helpers
│   │   ├── env.ts                        # Zod-validated public vs. server-only env vars
│   │   └── utils.ts                      # Tailwind class-merging helper (`cn`)
│   ├── modules/                          # Deterministic domain module boundaries (Modules 1–7)
│   ├── ai/                               # Isolated Gemini AI layer (Module 3+)
│   └── types/database.ts                 # TypeScript types matching the SQL schema
├── .env.example                          # Documented environment variable template
├── components.json                       # shadcn/ui configuration
├── eslint.config.mjs                     # ESLint configuration
├── next.config.ts                        # Next.js configuration
└── tsconfig.json                         # TypeScript strict configuration
```

---

## Initial Campus Departments

1. **Hostel** (48h SLA)
2. **Academics** (72h SLA)
3. **IT/Wi-Fi** (24h SLA)
4. **Mess/Canteen** (24h SLA)
5. **Infrastructure** (72h SLA)
6. **Transport** (48h SLA)
7. **Library** (72h SLA)
8. **Safety** (6h SLA)
9. **Sanitation** (24h SLA)
10. **Administration** (96h SLA)

---

## Local Setup

### 1. Prerequisites
- Node.js LTS (`v26.x` or `v22+`)
- `npm`
- `git`

### 2. Install Dependencies
```bash
npm install
```

### 3. Configure Environment Variables
Copy `.env.example` to `.env.local` (never commit `.env.local`):

```bash
cp .env.example .env.local
```

> During Module 0, the app builds and runs **without** Supabase or Gemini credentials. Add them once you create your free-tier Supabase project (Module 1) and Gemini AI Studio key (Module 3).

### 4. Authentication Policy Configuration
- **Development / Demo:** `AUTH_ENFORCE_EMAIL_DOMAIN=false` (open registration).
- **Production:** `AUTH_ENFORCE_EMAIL_DOMAIN=true` and set `AUTH_ALLOWED_EMAIL_DOMAINS=yourcollege.edu`.

### 5. Run Locally & Validate
```bash
npm run dev        # Start local development server at http://localhost:3000
npm run typecheck  # TypeScript check (`tsc --noEmit`)
npm run lint       # ESLint check
npm run build      # Production build check
```

---

## Security & Anonymity Design

- **Zero secrets in Git:** `.gitignore` blocks `.env*` (keeping only `.env.example`), keys, certificates, and local Supabase state.
- **Server-only secrets:** `SUPABASE_SERVICE_ROLE_KEY` and `GEMINI_API_KEY` are never prefixed with `NEXT_PUBLIC_` and are isolated in `getServerEnv()`.
- **Verified Anonymous Reporting:** `complaints` intentionally contains **no** `reporter_id` column. Ownership lives in `complaint_identities` shielded by PostgreSQL RLS so ordinary viewers and department admins cannot read anonymous reporter identities. Authorized `super_admin` break-glass access is allowed only via `reveal_anonymous_reporter()`, which requires a written justification and writes an immutable entry to `identity_access_logs`.

---

## Roadmap

- **Module 0:** Foundation & Setup *(Complete)*
- **Module 1:** Auth, Roles & Verified Anonymity Enforcement
- **Module 2:** Complaint Submission & Evidence Upload
- **Module 3:** Gemini AI Triage & Intelligent Routing
- **Module 4:** Priority Rules, Status Workflow & Resolution Proof
- **Module 5:** In-App Notifications & Supabase Realtime
- **Module 6:** Duplicate Detection & Recurring Issue Clusters (`pgvector`)
- **Module 7:** Analytics Dashboard & AI Insights
- **Module 8:** Testing, Security Hardening & Vercel Deployment
