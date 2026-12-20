import { z } from "zod";

/**
 * Public environment schema (safe to read in browser and server bundles).
 * Values are optional during Module 0 so the app builds before credentials exist.
 */
const publicEnvSchema = z.object({
  NEXT_PUBLIC_APP_URL: z.string().url().optional().or(z.literal("")),
  NEXT_PUBLIC_SUPABASE_URL: z.string().url().optional().or(z.literal("")),
  NEXT_PUBLIC_SUPABASE_ANON_KEY: z.string().optional(),
  NEXT_PUBLIC_ENABLE_REALTIME: z.string().optional(),
});

/**
 * Server-only environment schema.
 * NEVER import `getServerEnv()` from Client Components.
 */
const serverEnvSchema = z.object({
  SUPABASE_SERVICE_ROLE_KEY: z.string().optional(),
  AUTH_ENFORCE_EMAIL_DOMAIN: z.string().optional(),
  AUTH_ALLOWED_EMAIL_DOMAINS: z.string().optional(),
  GEMINI_API_KEY: z.string().optional(),
  GEMINI_MODEL: z.string().optional(),
  GEMINI_EMBEDDING_MODEL: z.string().optional(),
});

export function getPublicEnv() {
  const parsed = publicEnvSchema.safeParse({
    NEXT_PUBLIC_APP_URL: process.env.NEXT_PUBLIC_APP_URL,
    NEXT_PUBLIC_SUPABASE_URL: process.env.NEXT_PUBLIC_SUPABASE_URL,
    NEXT_PUBLIC_SUPABASE_ANON_KEY: process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY,
    NEXT_PUBLIC_ENABLE_REALTIME: process.env.NEXT_PUBLIC_ENABLE_REALTIME,
  });

  if (!parsed.success) {
    throw new Error(
      `Invalid public environment variables: ${parsed.error.issues
        .map((issue) => issue.path.join("."))
        .join(", ")}`
    );
  }

  return {
    appUrl: parsed.data.NEXT_PUBLIC_APP_URL || "http://localhost:3000",
    supabaseUrl: parsed.data.NEXT_PUBLIC_SUPABASE_URL || "",
    supabaseAnonKey: parsed.data.NEXT_PUBLIC_SUPABASE_ANON_KEY || "",
    realtimeEnabled: parsed.data.NEXT_PUBLIC_ENABLE_REALTIME !== "false",
  };
}

export function getServerEnv() {
  if (typeof window !== "undefined") {
    throw new Error("getServerEnv() must only be called on the server.");
  }

  const parsed = serverEnvSchema.safeParse({
    SUPABASE_SERVICE_ROLE_KEY: process.env.SUPABASE_SERVICE_ROLE_KEY,
    AUTH_ENFORCE_EMAIL_DOMAIN: process.env.AUTH_ENFORCE_EMAIL_DOMAIN,
    AUTH_ALLOWED_EMAIL_DOMAINS: process.env.AUTH_ALLOWED_EMAIL_DOMAINS,
    GEMINI_API_KEY: process.env.GEMINI_API_KEY,
    GEMINI_MODEL: process.env.GEMINI_MODEL,
    GEMINI_EMBEDDING_MODEL: process.env.GEMINI_EMBEDDING_MODEL,
  });

  if (!parsed.success) {
    throw new Error(
      `Invalid server environment variables: ${parsed.error.issues
        .map((issue) => issue.path.join("."))
        .join(", ")}`
    );
  }

  const allowedEmailDomains = (parsed.data.AUTH_ALLOWED_EMAIL_DOMAINS ?? "")
    .split(",")
    .map((domain) => domain.trim().toLowerCase().replace(/^@/, ""))
    .filter(Boolean);

  return {
    supabaseServiceRoleKey: parsed.data.SUPABASE_SERVICE_ROLE_KEY || "",
    authEnforceEmailDomain: parsed.data.AUTH_ENFORCE_EMAIL_DOMAIN === "true",
    authAllowedEmailDomains: allowedEmailDomains,
    geminiApiKey: parsed.data.GEMINI_API_KEY || "",
    geminiModel: parsed.data.GEMINI_MODEL || "gemini-2.5-flash",
    geminiEmbeddingModel:
      parsed.data.GEMINI_EMBEDDING_MODEL || "text-embedding-004",
  };
}

export function isSupabaseConfigured(): boolean {
  const { supabaseUrl, supabaseAnonKey } = getPublicEnv();
  return Boolean(supabaseUrl && supabaseAnonKey);
}
