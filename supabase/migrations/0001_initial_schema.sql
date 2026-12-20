-- ==============================================================================
-- LOOPBACK AI - Module 0 Initial Schema Blueprint (Supabase PostgreSQL)
-- Status: Ready to apply in Module 1 once Supabase project credentials are set.
--
-- Key Design Decisions:
-- 1. pgvector enabled for semantic duplicate detection & recurring issue clusters.
-- 2. Verified Anonymous Reporting: `complaints` intentionally has NO `reporter_id`.
--    Ownership lives in `complaint_identities` shielded by strict RLS.
--    Authorized `super_admin` access requires a written reason via
--    `reveal_anonymous_reporter()` and is recorded in `identity_access_logs`.
-- 3. RLS is enabled on EVERY table; default deny unless explicitly allowed.
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- Extensions
-- ------------------------------------------------------------------------------
create extension if not exists pgcrypto;
create extension if not exists vector;

-- ------------------------------------------------------------------------------
-- Enums
-- ------------------------------------------------------------------------------
create type public.user_role as enum ('student', 'dept_admin', 'super_admin');

create type public.complaint_status as enum (
  'SUBMITTED',
  'TRIAGED',
  'ASSIGNED',
  'IN_PROGRESS',
  'RESOLVED',
  'CLOSED',
  'REOPENED',
  'DUPLICATE'
);

create type public.complaint_priority as enum ('LOW', 'MEDIUM', 'HIGH', 'CRITICAL');

create type public.evidence_stage as enum ('SUBMISSION', 'RESOLUTION');

-- ------------------------------------------------------------------------------
-- Updated-at trigger helper
-- ------------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ------------------------------------------------------------------------------
-- Departments (10 initial campus departments seeded in supabase/seed.sql)
-- ------------------------------------------------------------------------------
create table public.departments (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  slug text not null unique,
  description text,
  default_sla_hours integer not null default 72 check (default_sla_hours > 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger trg_departments_updated_at
  before update on public.departments
  for each row execute function public.set_updated_at();

-- ------------------------------------------------------------------------------
-- Profiles (linked 1:1 to Supabase auth.users)
-- ------------------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null unique,
  full_name text,
  role public.user_role not null default 'student',
  department_id uuid references public.departments(id) on delete set null,
  email_verified_domain boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

-- ------------------------------------------------------------------------------
-- Issue Clusters (for duplicate grouping & recurring campus problems)
-- ------------------------------------------------------------------------------
create table public.complaint_clusters (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  department_id uuid references public.departments(id) on delete set null,
  summary text,
  complaint_count integer not null default 0,
  status text not null default 'ACTIVE' check (status in ('ACTIVE', 'RESOLVED', 'ARCHIVED')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger trg_complaint_clusters_updated_at
  before update on public.complaint_clusters
  for each row execute function public.set_updated_at();

-- ------------------------------------------------------------------------------
-- Complaints (NO reporter_id column by design to protect anonymous reporters)
-- ------------------------------------------------------------------------------
create table public.complaints (
  id uuid primary key default gen_random_uuid(),
  tracking_code text not null unique default ('LB-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8))),
  title text not null check (char_length(title) between 5 and 160),
  description text not null check (char_length(description) between 10 and 4000),
  location text,
  category text,
  subcategory text,
  department_id uuid references public.departments(id) on delete set null,
  assigned_to uuid references public.profiles(id) on delete set null,
  cluster_id uuid references public.complaint_clusters(id) on delete set null,
  status public.complaint_status not null default 'SUBMITTED',
  priority public.complaint_priority not null default 'MEDIUM',
  priority_score integer not null default 50 check (priority_score between 0 and 100),
  is_anonymous boolean not null default false,
  display_reporter_label text not null default 'Verified Student',
  ai_summary text,
  ai_confidence numeric(4, 3) check (ai_confidence is null or (ai_confidence >= 0 and ai_confidence <= 1)),
  ai_triaged_at timestamptz,
  -- Dimension matches Gemini text-embedding-004 (768); adjust if embedding model changes.
  embedding vector(768),
  sla_due_at timestamptz,
  resolved_at timestamptz,
  closed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index idx_complaints_status on public.complaints(status);
create index idx_complaints_department on public.complaints(department_id);
create index idx_complaints_priority on public.complaints(priority);
create index idx_complaints_created_at on public.complaints(created_at desc);

create trigger trg_complaints_updated_at
  before update on public.complaints
  for each row execute function public.set_updated_at();

-- ------------------------------------------------------------------------------
-- Private Identity Vault (Strict RLS - protects anonymous reporting)
-- ------------------------------------------------------------------------------
create table public.complaint_identities (
  complaint_id uuid primary key references public.complaints(id) on delete cascade,
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now()
);

create index idx_complaint_identities_reporter on public.complaint_identities(reporter_id);

-- ------------------------------------------------------------------------------
-- Immutable Audit Log for Privileged Identity Reveals
-- ------------------------------------------------------------------------------
create table public.identity_access_logs (
  id uuid primary key default gen_random_uuid(),
  complaint_id uuid not null references public.complaints(id) on delete cascade,
  accessed_by uuid not null references public.profiles(id) on delete restrict,
  reason text not null check (char_length(trim(reason)) >= 10),
  accessed_at timestamptz not null default now()
);

-- ------------------------------------------------------------------------------
-- Status History / Audit Trail
-- ------------------------------------------------------------------------------
create table public.complaint_status_history (
  id uuid primary key default gen_random_uuid(),
  complaint_id uuid not null references public.complaints(id) on delete cascade,
  from_status public.complaint_status,
  to_status public.complaint_status not null,
  changed_by uuid references public.profiles(id) on delete set null,
  note text,
  created_at timestamptz not null default now()
);

create index idx_status_history_complaint on public.complaint_status_history(complaint_id, created_at desc);

-- ------------------------------------------------------------------------------
-- Comments (supports two-way student <-> admin updates without leaking identity)
-- ------------------------------------------------------------------------------
create table public.complaint_comments (
  id uuid primary key default gen_random_uuid(),
  complaint_id uuid not null references public.complaints(id) on delete cascade,
  author_role public.user_role not null,
  author_label text not null default 'Anonymous Student',
  author_id uuid references public.profiles(id) on delete set null,
  body text not null check (char_length(trim(body)) between 1 and 2000),
  is_internal boolean not null default false,
  created_at timestamptz not null default now()
);

create index idx_comments_complaint on public.complaint_comments(complaint_id, created_at asc);

-- ------------------------------------------------------------------------------
-- Evidence Metadata (files stored in private Supabase Storage bucket)
-- ------------------------------------------------------------------------------
create table public.complaint_evidence (
  id uuid primary key default gen_random_uuid(),
  complaint_id uuid not null references public.complaints(id) on delete cascade,
  stage public.evidence_stage not null,
  storage_path text not null unique,
  mime_type text not null,
  size_bytes integer not null check (size_bytes > 0 and size_bytes <= 5242880),
  uploaded_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

-- ------------------------------------------------------------------------------
-- In-App Notifications (Realtime-enabled)
-- ------------------------------------------------------------------------------
create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  complaint_id uuid references public.complaints(id) on delete cascade,
  title text not null,
  message text not null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create index idx_notifications_user_unread on public.notifications(user_id, is_read, created_at desc);

-- ------------------------------------------------------------------------------
-- Security Helper Functions
-- ------------------------------------------------------------------------------
create or replace function public.current_user_role()
returns public.user_role
language sql
stable
security definer
set search_path = public
as $$
  select role from public.profiles where id = auth.uid();
$$;

create or replace function public.is_super_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(public.current_user_role() = 'super_admin', false);
$$;

create or replace function public.is_dept_admin_for(p_department_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role = 'dept_admin'
      and department_id = p_department_id
  );
$$;

create or replace function public.is_complaint_owner(p_complaint_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.complaint_identities
    where complaint_id = p_complaint_id
      and reporter_id = auth.uid()
  );
$$;

-- Controlled, audited break-glass reveal ONLY for authorized super_admins.
create or replace function public.reveal_anonymous_reporter(
  p_complaint_id uuid,
  p_reason text
)
returns table (
  reporter_id uuid,
  email text,
  full_name text
)
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_super_admin() then
    raise exception 'Unauthorized: only super_admin may reveal reporter identity';
  end if;

  if p_reason is null or char_length(trim(p_reason)) < 10 then
    raise exception 'A written justification of at least 10 characters is required';
  end if;

  insert into public.identity_access_logs (complaint_id, accessed_by, reason)
  values (p_complaint_id, auth.uid(), trim(p_reason));

  return query
  select p.id, p.email, p.full_name
  from public.complaint_identities ci
  join public.profiles p on p.id = ci.reporter_id
  where ci.complaint_id = p_complaint_id;
end;
$$;

-- ------------------------------------------------------------------------------
-- Row-Level Security (RLS) Policies
-- ------------------------------------------------------------------------------
alter table public.departments enable row level security;
alter table public.profiles enable row level security;
alter table public.complaint_clusters enable row level security;
alter table public.complaints enable row level security;
alter table public.complaint_identities enable row level security;
alter table public.identity_access_logs enable row level security;
alter table public.complaint_status_history enable row level security;
alter table public.complaint_comments enable row level security;
alter table public.complaint_evidence enable row level security;
alter table public.notifications enable row level security;

-- Departments: readable by authenticated users; managed by super_admin.
create policy "departments_read_authenticated"
  on public.departments for select
  to authenticated
  using (is_active = true or public.is_super_admin());

create policy "departments_manage_super_admin"
  on public.departments for all
  to authenticated
  using (public.is_super_admin())
  with check (public.is_super_admin());

-- Profiles: users read/update their own profile (cannot self-escalate role); super_admin reads all.
create policy "profiles_select_self_or_super_admin"
  on public.profiles for select
  to authenticated
  using (id = auth.uid() or public.is_super_admin());

create policy "profiles_update_self_safe"
  on public.profiles for update
  to authenticated
  using (id = auth.uid())
  with check (
    id = auth.uid()
    and role = (select role from public.profiles where id = auth.uid())
  );

-- Complaints: owners, matching dept_admins, and super_admins can read.
create policy "complaints_select_authorized"
  on public.complaints for select
  to authenticated
  using (
    public.is_complaint_owner(id)
    or public.is_dept_admin_for(department_id)
    or public.is_super_admin()
  );

create policy "complaints_insert_authenticated"
  on public.complaints for insert
  to authenticated
  with check (auth.uid() is not null);

create policy "complaints_update_admin"
  on public.complaints for update
  to authenticated
  using (
    public.is_dept_admin_for(department_id)
    or public.is_super_admin()
  )
  with check (
    public.is_dept_admin_for(department_id)
    or public.is_super_admin()
  );

-- Complaint Identities: ONLY the reporter can read their own row directly.
-- Admins must use the audited reveal_anonymous_reporter() function.
create policy "identities_select_owner_only"
  on public.complaint_identities for select
  to authenticated
  using (reporter_id = auth.uid());

create policy "identities_insert_owner_only"
  on public.complaint_identities for insert
  to authenticated
  with check (reporter_id = auth.uid());

-- Identity Access Logs: readable ONLY by super_admin; no update/delete allowed.
create policy "identity_logs_select_super_admin"
  on public.identity_access_logs for select
  to authenticated
  using (public.is_super_admin());

-- Status History: visible to those authorized to view the complaint.
create policy "status_history_select_authorized"
  on public.complaint_status_history for select
  to authenticated
  using (
    exists (
      select 1 from public.complaints c
      where c.id = complaint_id
        and (
          public.is_complaint_owner(c.id)
          or public.is_dept_admin_for(c.department_id)
          or public.is_super_admin()
        )
    )
  );

-- Comments: internal notes hidden from students.
create policy "comments_select_authorized"
  on public.complaint_comments for select
  to authenticated
  using (
    exists (
      select 1 from public.complaints c
      where c.id = complaint_id
        and (
          (public.is_complaint_owner(c.id) and is_internal = false)
          or public.is_dept_admin_for(c.department_id)
          or public.is_super_admin()
        )
    )
  );

-- Evidence metadata: visible to those authorized to view the complaint.
create policy "evidence_select_authorized"
  on public.complaint_evidence for select
  to authenticated
  using (
    exists (
      select 1 from public.complaints c
      where c.id = complaint_id
        and (
          public.is_complaint_owner(c.id)
          or public.is_dept_admin_for(c.department_id)
          or public.is_super_admin()
        )
    )
  );

-- Clusters: readable by admins.
create policy "clusters_select_admin"
  on public.complaint_clusters for select
  to authenticated
  using (public.current_user_role() in ('dept_admin', 'super_admin'));

-- Notifications: users see and mark-read only their own notifications.
create policy "notifications_select_own"
  on public.notifications for select
  to authenticated
  using (user_id = auth.uid());

create policy "notifications_update_own"
  on public.notifications for update
  to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- ------------------------------------------------------------------------------
-- Supabase Realtime Publication
-- ------------------------------------------------------------------------------
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    begin
      alter publication supabase_realtime add table public.notifications;
    exception when duplicate_object then null;
    end;
    begin
      alter publication supabase_realtime add table public.complaints;
    exception when duplicate_object then null;
    end;
  end if;
end;
$$;
