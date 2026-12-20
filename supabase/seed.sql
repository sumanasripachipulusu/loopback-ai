-- ==============================================================================
-- LOOPBACK AI - Initial Campus Departments Seed
-- Idempotent seed script for development, demo, and initial production setup.
-- ==============================================================================

insert into public.departments (name, slug, description, default_sla_hours, is_active)
values
  ('Hostel', 'hostel', 'Hostel rooms, water supply, electricity, laundry, and residential maintenance.', 48, true),
  ('Academics', 'academics', 'Classes, faculty scheduling, lab sessions, grading, and curriculum feedback.', 72, true),
  ('IT/Wi-Fi', 'it-wifi', 'Campus internet, Wi-Fi access points, LMS, projectors, and lab systems.', 24, true),
  ('Mess/Canteen', 'mess-canteen', 'Food quality, hygiene, menu variety, drinking water, and dining services.', 24, true),
  ('Infrastructure', 'infrastructure', 'Buildings, classrooms, furniture, AC/fans, plumbing, and electrical repairs.', 72, true),
  ('Transport', 'transport', 'Campus buses, routes, timings, parking, and shuttle maintenance.', 48, true),
  ('Library', 'library', 'Book availability, reading rooms, digital resources, and study environment.', 72, true),
  ('Safety', 'safety', 'Campus security, lighting, CCTV, emergencies, and harassment/safety concerns.', 6, true),
  ('Sanitation', 'sanitation', 'Cleanliness, washrooms, waste disposal, pest control, and campus hygiene.', 24, true),
  ('Administration', 'administration', 'Admissions, certificates, fee receipts, scholarships, and general office issues.', 96, true)
on conflict (slug) do update
set
  name = excluded.name,
  description = excluded.description,
  default_sla_hours = excluded.default_sla_hours,
  is_active = excluded.is_active;
