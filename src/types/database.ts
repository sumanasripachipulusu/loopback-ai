/**
 * Core domain types mirroring `supabase/migrations/0001_initial_schema.sql`.
 * Replace or augment with generated Supabase CLI types once linked to a live project.
 */

export type UserRole = "student" | "dept_admin" | "super_admin";

export type ComplaintStatus =
  | "SUBMITTED"
  | "TRIAGED"
  | "ASSIGNED"
  | "IN_PROGRESS"
  | "RESOLVED"
  | "CLOSED"
  | "REOPENED"
  | "DUPLICATE";

export type ComplaintPriority = "LOW" | "MEDIUM" | "HIGH" | "CRITICAL";

export type EvidenceStage = "SUBMISSION" | "RESOLUTION";

export interface Department {
  id: string;
  name: string;
  slug: string;
  description: string | null;
  default_sla_hours: number;
  is_active: boolean;
  created_at: string;
  updated_at: string;
}

export interface Profile {
  id: string;
  email: string;
  full_name: string | null;
  role: UserRole;
  department_id: string | null;
  email_verified_domain: boolean;
  created_at: string;
  updated_at: string;
}

/**
 * Notice `reporter_id` is intentionally omitted here to match the DB schema:
 * anonymous ownership is stored only in `complaint_identities` behind strict RLS.
 */
export interface Complaint {
  id: string;
  tracking_code: string;
  title: string;
  description: string;
  location: string | null;
  category: string | null;
  subcategory: string | null;
  department_id: string | null;
  assigned_to: string | null;
  cluster_id: string | null;
  status: ComplaintStatus;
  priority: ComplaintPriority;
  priority_score: number;
  is_anonymous: boolean;
  display_reporter_label: string;
  ai_summary: string | null;
  ai_confidence: number | null;
  ai_triaged_at: string | null;
  sla_due_at: string | null;
  resolved_at: string | null;
  closed_at: string | null;
  created_at: string;
  updated_at: string;
}

export interface NotificationItem {
  id: string;
  user_id: string;
  complaint_id: string | null;
  title: string;
  message: string;
  is_read: boolean;
  created_at: string;
}
