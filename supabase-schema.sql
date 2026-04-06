-- ============================================
-- CareNest Home Care Clinic — Supabase Schema
-- Run this in Supabase SQL Editor
-- ============================================

-- STAFF TABLE
create table if not exists staff (
  id uuid primary key default gen_random_uuid(),
  staff_code text unique,
  fname text not null,
  lname text not null,
  role text not null,
  phone text,
  email text,
  status text default 'Active',
  created_at timestamptz default now()
);

-- PATIENTS TABLE
create table if not exists patients (
  id uuid primary key default gen_random_uuid(),
  patient_code text unique,
  fname text not null,
  lname text not null,
  age integer,
  gender text,
  condition text,
  phone text,
  address text,
  status text default 'Active',
  staff_id uuid references staff(id) on delete set null,
  created_at timestamptz default now()
);

-- EQUIPMENT TABLE
create table if not exists equipment (
  id uuid primary key default gen_random_uuid(),
  equip_code text unique,
  name text not null,
  category text,
  qty integer default 1,
  assigned integer default 0,
  status text default 'Available',
  notes text,
  created_at timestamptz default now()
);

-- EQUIPMENT ALLOCATIONS
create table if not exists allocations (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid references patients(id) on delete cascade,
  equip_id uuid references equipment(id) on delete cascade,
  notes text,
  allocated_date date default current_date,
  created_at timestamptz default now()
);

-- STAFF ALLOCATIONS
create table if not exists staff_allocations (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid references patients(id) on delete cascade,
  staff_id uuid references staff(id) on delete cascade,
  shift text default 'Morning',
  assigned_date date default current_date,
  created_at timestamptz default now()
);

-- VISITS
create table if not exists visits (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid references patients(id) on delete cascade,
  staff_id uuid references staff(id) on delete set null,
  visit_date text,
  visit_time text,
  purpose text,
  status text default 'Scheduled',
  created_at timestamptz default now()
);

-- ACTIVITY LOG
create table if not exists activity_log (
  id uuid primary key default gen_random_uuid(),
  message text not null,
  color text default '#00c896',
  created_at timestamptz default now()
);

-- ============================================
-- ROW LEVEL SECURITY (allow all for admin)
-- ============================================
alter table staff enable row level security;
alter table patients enable row level security;
alter table equipment enable row level security;
alter table allocations enable row level security;
alter table staff_allocations enable row level security;
alter table visits enable row level security;
alter table activity_log enable row level security;

-- Allow authenticated users full access to all tables
create policy "Admin full access" on staff for all using (auth.role() = 'authenticated');
create policy "Admin full access" on patients for all using (auth.role() = 'authenticated');
create policy "Admin full access" on equipment for all using (auth.role() = 'authenticated');
create policy "Admin full access" on allocations for all using (auth.role() = 'authenticated');
create policy "Admin full access" on staff_allocations for all using (auth.role() = 'authenticated');
create policy "Admin full access" on visits for all using (auth.role() = 'authenticated');
create policy "Admin full access" on activity_log for all using (auth.role() = 'authenticated');

-- ============================================
-- SEED DEMO DATA
-- ============================================
insert into staff (staff_code, fname, lname, role, phone, email, status) values
('S001', 'Priya', 'Nair', 'Nurse', '+91 91234 56789', 'priya@carenest.com', 'Active'),
('S002', 'Arjun', 'Mehta', 'Physiotherapist', '+91 92345 67890', 'arjun@carenest.com', 'Active'),
('S003', 'Deepa', 'Reddy', 'Caregiver', '+91 93456 78901', 'deepa@carenest.com', 'Active'),
('S004', 'Kiran', 'Bose', 'Doctor', '+91 94567 89012', 'kiran@carenest.com', 'Active');

insert into equipment (equip_code, name, category, qty, assigned, status, notes) values
('E001', 'Oxygen Concentrator', 'Respiratory', 5, 0, 'Available', '5L/min capacity'),
('E002', 'BP Monitor', 'Monitoring', 8, 0, 'Available', 'Digital auto-inflate'),
('E003', 'Wheelchair', 'Mobility', 3, 0, 'Available', 'Standard folding'),
('E004', 'Infusion Pump', 'Infusion', 4, 0, 'Available', 'Multi-channel'),
('E005', 'Glucometer Kit', 'Monitoring', 10, 0, 'Available', 'With 100 strips');
