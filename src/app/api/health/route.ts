import { NextResponse } from "next/server";
import { getPublicEnv, getServerEnv, isSupabaseConfigured } from "@/lib/env";

/**
 * Safe health-check endpoint for Module 0 foundation verification.
 * Returns only non-sensitive configuration flags (never secrets or keys).
 */
export async function GET() {
  const publicEnv = getPublicEnv();
  const serverEnv = getServerEnv();

  return NextResponse.json({
    status: "ok",
    service: "loopback-ai",
    stage: "module-0-foundation",
    checks: {
      supabaseConfigured: isSupabaseConfigured(),
      realtimeEnabled: publicEnv.realtimeEnabled,
      emailDomainEnforced: serverEnv.authEnforceEmailDomain,
      aiConfigured: Boolean(serverEnv.geminiApiKey),
    },
  });
}
