import { ShieldCheck, Route, FileCheck2, Layers } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import { INITIAL_DEPARTMENTS } from "@/lib/constants/departments";
import { isSupabaseConfigured } from "@/lib/env";

const PILLARS = [
  {
    title: "Verified Anonymous Reporting",
    description:
      "Authenticated campus members can submit anonymously; reporter identity is isolated in a restricted table with audited super-admin access only.",
    icon: ShieldCheck,
  },
  {
    title: "Intelligent Complaint Routing",
    description:
      "Modular architecture separating Gemini triage and pgvector clustering from deterministic department routing and SLA rules.",
    icon: Route,
  },
  {
    title: "Evidence-Based Resolution Tracking",
    description:
      "Lifecycle schema ready for submission evidence, admin resolution proof, immutable audit logs, and live Supabase Realtime notifications.",
    icon: FileCheck2,
  },
] as const;

export default function Home() {
  const supabaseReady = isSupabaseConfigured();

  return (
    <div className="mx-auto flex min-h-screen w-full max-w-5xl flex-col gap-10 px-6 py-14">
      <header className="flex flex-col gap-4 border-b border-slate-200 pb-8 dark:border-slate-800">
        <div className="flex flex-wrap items-center gap-2">
          <Badge variant="success">Module 0 · Foundation Ready</Badge>
          <Badge variant="outline">
            Supabase: {supabaseReady ? "Configured" : "Pending Credentials"}
          </Badge>
          <Badge variant="outline">Free-Tier-First Stack</Badge>
        </div>

        <h1 className="text-3xl font-semibold tracking-tight sm:text-4xl">
          LOOPBACK AI
        </h1>
        <p className="max-w-2xl text-base text-slate-600 dark:text-slate-400">
          Intelligent Campus Feedback &amp; Issue Resolution System. Application
          foundation, database blueprint, security policies, and modular
          structure are initialized — feature modules begin in Module 1.
        </p>
      </header>

      <section aria-labelledby="pillars-heading" className="flex flex-col gap-4">
        <h2
          id="pillars-heading"
          className="text-sm font-semibold tracking-wide text-slate-500 uppercase dark:text-slate-400"
        >
          Core Architecture Pillars
        </h2>
        <div className="grid gap-4 md:grid-cols-3">
          {PILLARS.map(({ title, description, icon: Icon }) => (
            <Card key={title}>
              <CardHeader>
                <div className="mb-1 flex h-9 w-9 items-center justify-center rounded-lg bg-slate-100 text-slate-800 dark:bg-slate-800 dark:text-slate-200">
                  <Icon className="h-4 w-4" aria-hidden="true" />
                </div>
                <CardTitle>{title}</CardTitle>
                <CardDescription>{description}</CardDescription>
              </CardHeader>
            </Card>
          ))}
        </div>
      </section>

      <section
        aria-labelledby="departments-heading"
        className="flex flex-col gap-4"
      >
        <div className="flex items-center gap-2">
          <Layers className="h-4 w-4 text-slate-500" aria-hidden="true" />
          <h2
            id="departments-heading"
            className="text-sm font-semibold tracking-wide text-slate-500 uppercase dark:text-slate-400"
          >
            Seeded Campus Departments ({INITIAL_DEPARTMENTS.length})
          </h2>
        </div>

        <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-5">
          {INITIAL_DEPARTMENTS.map((dept) => (
            <Card key={dept.slug} className="shadow-none">
              <CardContent className="p-4">
                <p className="font-medium text-slate-900 dark:text-slate-100">
                  {dept.name}
                </p>
                <p className="mt-1 text-xs text-slate-500 dark:text-slate-400">
                  Default SLA: {dept.defaultSlaHours}h
                </p>
              </CardContent>
            </Card>
          ))}
        </div>
      </section>

      <footer className="mt-auto border-t border-slate-200 pt-6 text-xs text-slate-500 dark:border-slate-800 dark:text-slate-400">
        Foundation scaffolded with Next.js App Router, TypeScript, Tailwind CSS,
        ESLint, and Supabase integration stubs. Health check available at{" "}
        <code className="rounded bg-slate-200/70 px-1.5 py-0.5 font-mono text-slate-800 dark:bg-slate-800 dark:text-slate-200">
          /api/health
        </code>
        .
      </footer>
    </div>
  );
}
