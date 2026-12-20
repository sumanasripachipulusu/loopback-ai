export interface InitialDepartment {
  name: string;
  slug: string;
  description: string;
  defaultSlaHours: number;
}

/**
 * Approved initial campus departments.
 * Mirrors `supabase/seed.sql` so UI shells and deterministic rules stay aligned.
 */
export const INITIAL_DEPARTMENTS: readonly InitialDepartment[] = [
  {
    name: "Hostel",
    slug: "hostel",
    description: "Rooms, water supply, electricity, laundry, and residential upkeep.",
    defaultSlaHours: 48,
  },
  {
    name: "Academics",
    slug: "academics",
    description: "Classes, scheduling, labs, grading, and curriculum feedback.",
    defaultSlaHours: 72,
  },
  {
    name: "IT/Wi-Fi",
    slug: "it-wifi",
    description: "Internet, Wi-Fi access points, LMS, projectors, and lab systems.",
    defaultSlaHours: 24,
  },
  {
    name: "Mess/Canteen",
    slug: "mess-canteen",
    description: "Food quality, hygiene, menu variety, and drinking water.",
    defaultSlaHours: 24,
  },
  {
    name: "Infrastructure",
    slug: "infrastructure",
    description: "Buildings, classrooms, furniture, AC/fans, plumbing, and wiring.",
    defaultSlaHours: 72,
  },
  {
    name: "Transport",
    slug: "transport",
    description: "Campus buses, routes, timings, parking, and shuttles.",
    defaultSlaHours: 48,
  },
  {
    name: "Library",
    slug: "library",
    description: "Books, reading rooms, digital resources, and study spaces.",
    defaultSlaHours: 72,
  },
  {
    name: "Safety",
    slug: "safety",
    description: "Security, lighting, CCTV, emergencies, and safety concerns.",
    defaultSlaHours: 6,
  },
  {
    name: "Sanitation",
    slug: "sanitation",
    description: "Cleanliness, washrooms, waste disposal, and pest control.",
    defaultSlaHours: 24,
  },
  {
    name: "Administration",
    slug: "administration",
    description: "Certificates, fees, scholarships, admissions, and office services.",
    defaultSlaHours: 96,
  },
] as const;
