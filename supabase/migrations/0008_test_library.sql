-- Gardian Trial Reports — migration 0008: test library and protocols.
-- Safe to re-run. Seeds the 33 GTP tests from the spreadsheet (Dec 9, 2026);
-- re-running never overwrites a test already in the table, so edits made in
-- Supabase are kept.
--
-- tr_tests     one row per Gardian test procedure: the Test drop-down, its
--              industry method, equipment, location, units, purpose, and the
--              names of the variables typed in for that test.
--              variables = null: not defined yet; '{}': this test has none.
-- tr-protocols private storage bucket for the protocol documents (PDF shows
--              inside the app; other files download). Anyone with a Trial
--              Reports role can open them; only admins can upload or replace.

create table if not exists public.tr_tests (
  gtp            text primary key,
  name           text not null,
  method         text not null default '',
  equipment      text not null default '',
  location       text not null default '',
  units          text not null default '',
  purpose        text not null default '',
  variables      text[],
  kind           text not null default 'test' check (kind in ('test','preparation','qc')),
  active         boolean not null default true,
  sort           int not null default 0,
  protocol_path  text,            -- object path in the tr-protocols bucket
  protocol_name  text,            -- original file name
  protocol_type  text,            -- MIME type
  protocol_at    timestamptz,
  protocol_by    text
);

alter table public.tr_tests enable row level security;
drop policy if exists tr_tests_read on public.tr_tests;
create policy tr_tests_read on public.tr_tests for select to authenticated using (public.tr_role() is not null);
drop policy if exists tr_tests_admin on public.tr_tests;
create policy tr_tests_admin on public.tr_tests for all to authenticated
  using (public.tr_role() = 'admin') with check (public.tr_role() = 'admin');
grant select, insert, update, delete on public.tr_tests to authenticated;
grant all on public.tr_tests to service_role;
revoke all on public.tr_tests from anon;

-- Protocol storage (Supabase Storage). 50 MB per file.
insert into storage.buckets (id, name, public, file_size_limit)
values ('tr-protocols', 'tr-protocols', false, 52428800)
on conflict (id) do update set public = false, file_size_limit = 52428800;

drop policy if exists tr_protocols_read on storage.objects;
create policy tr_protocols_read on storage.objects for select to authenticated
  using (bucket_id = 'tr-protocols' and public.tr_role() is not null);
drop policy if exists tr_protocols_insert on storage.objects;
create policy tr_protocols_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'tr-protocols' and public.tr_role() = 'admin');
drop policy if exists tr_protocols_update on storage.objects;
create policy tr_protocols_update on storage.objects for update to authenticated
  using (bucket_id = 'tr-protocols' and public.tr_role() = 'admin');
drop policy if exists tr_protocols_delete on storage.objects;
create policy tr_protocols_delete on storage.objects for delete to authenticated
  using (bucket_id = 'tr-protocols' and public.tr_role() = 'admin');

-- The 33 tests (generated from src/test-library.js by scripts/gen-test-library-sql.mjs).
insert into public.tr_tests (gtp, name, method, equipment, location, units, purpose, variables, kind, sort) values
  ('GTP-001', 'Fiber Adhesion T-Peel', 'ASTM D1876, ASTM 3330', 'Zwick or Mark 10', 'Lancaster & Bensalem', 'lb./in.', 'Verify adequate lamination of fiber bed', array[]::text[], 'test', 10),
  ('GTP-002', 'Loop Tack', 'ASTM D6195, PSTC-16', 'Zwick', 'Lancaster', 'lbs.', 'Determine green strength of PSA adhesive', array['Substrate', 'Dwell', 'Aging conditions (temp./humidity/UV)', 'Speed']::text[], 'test', 20),
  ('GTP-003', 'Lab Scale Ty-Gard Preparation', 'N/A', 'Combs', 'Lancaster', 'N/A', 'Create Ty-Gard at benchtop scale', null, 'preparation', 30),
  ('GTP-004', 'Lab Scale Fiber Sheet Preparation', 'N/A', 'Combs', 'Lancaster', 'N/A', 'Create a Fiber Sheet at benchtop scale', null, 'preparation', 40),
  ('GTP-005', 'PSA Peel Adhesion', 'ASTM D3330/D33330M', 'Zwick', 'Lancaster', 'lbs./in.', 'Determine Peel Adhesion', null, 'test', 50),
  ('GTP-006', 'Dynamic Shear', 'ASTM D1002', 'Zwick', 'Lancaster', 'lbs.', 'Determine the dynamic shear strength adhesive systems bonded to specified substrates', null, 'test', 60),
  ('GTP-007', 'CD Fiber Peel', 'ASTM D1876, ASTM 3330', 'Zwick or Mark 10', 'Lancaster & Bensalem', 'lb./in.', 'Determine the level of loose fibers on the Ty-Gard and Ty-Patch laminates', null, 'test', 70),
  ('GTP-008', 'Webstock Weight', 'N/A', 'Scale', 'Lancaster & Bensalem', 'grams', 'Determine the gravimetric weight of a webstock', array[]::text[], 'test', 80),
  ('GTP-009', 'Fiber Weight', 'N/A', 'Scale', 'Lancaster & Bensalem', 'Denier', 'Determine the gravimetric weight of a PET Fiber', null, 'test', 90),
  ('GTP-010', 'Moisture Retention', 'ASTM D2834', 'Oven & Scale', 'Lancaster & Bensalem', '%', 'Determine the % Moisture (water) that is still present in a given sample.', array['Temperature', 'Time']::text[], 'test', 100),
  ('GTP-011', 'Pattern Dimension', 'N/A', 'Ruler', 'Lancaster & Bensalem', 'Inches', 'Measure the fiber patterns on a roll of Ty-Gard or Ty-Patch', null, 'test', 110),
  ('GTP-012', 'Print Quality Check', '', '', 'Lancaster & Bensalem', 'Pass/Fail', 'Verify print is acceptable', null, 'qc', 120),
  ('GTP-013', 'Bulk Roll Weight', '', '', 'Lancaster & Bensalem', 'Lbs.', 'Ensure Rolls are <50 lbs.', null, 'qc', 130),
  ('GTP-014', 'Print Repeat Check', '', '', 'Lancaster & Bensalem', 'Inches', 'Verify Accurate MD Print Spacing', null, 'qc', 140),
  ('GTP-015', 'Bulk Roll Length', '', '', 'Lancaster & Bensalem', 'Linear Feet', 'Verify Proper Roll Length', null, 'qc', 150),
  ('GTP-016', 'Fabric Thickness', 'N/A', 'Scale', 'Lancaster & Bensalem', 'grams', 'Measure Fabric Thickness', null, 'test', 160),
  ('GTP-017', 'Fiber Gap Measurement', 'N/A', 'Ruler', 'Lancaster & Bensalem', 'Inches', 'Measure the fiber gaps present on a sample', null, 'test', 170),
  ('GTP-018', 'Per-Bonder Edge Check', '', '', 'Lancaster & Bensalem', 'Inches', 'Verify the roll edge is straight and there is no significant telescoping', null, 'qc', 180),
  ('GTP-019', 'Fiber End Verification', '', '', 'Lancaster & Bensalem', 'Pass/Fail', 'Verify there are no missing ends', null, 'qc', 190),
  ('GTP-020', 'Pre-Bonder Roll Length', '', '', 'Lancaster & Bensalem', 'Linear Feet', 'Verify Proper Roll Length', null, 'qc', 200),
  ('GTP-021', 'Pre-Bonder Pattern Length', '', '', 'Lancaster & Bensalem', 'Linear Feet', 'Verify Proper Pattern Length', null, 'qc', 210),
  ('GTP-022', 'Adhesive pH', 'ASTM E70', 'pH Probe', 'Lancaster & Bensalem', 'pH', 'Determine the pH of an emulsion adhesive sample', null, 'test', 220),
  ('GTP-023', 'Adhesive Viscosity', 'ASTM D2556, ASTM D1084 (Method B)', 'Viscometer', 'Lancaster & Bensalem', 'cPs', 'Determine the Viscosity of an adhesive sample', array['Spindle Type', 'Speed']::text[], 'test', 230),
  ('GTP-024', 'Tensile & Elongation', 'ASTM D882', 'Zwick (BT2-FZ0.5TN.D16.001)', 'Lancaster', 'Multiple', 'Determine the tensile strength and elongation of sample', null, 'test', 240),
  ('GTP-025', 'Color Identification', 'ASTM E1164, ASTM E308, ASTM D2244, ASTM E…', '3nh YS3060 UV Grating Spectrophotometer', 'Lancaster', 'Multiple', 'Determine the L, A, B color of a sample. Evaluate Delta E and Yellowness.', null, 'test', 250),
  ('GTP-026', 'Relaxation Coefficient', 'ASTM D5459, ASTM E328', 'Zwick (BT2-FZ0.5TN.D16.001)', 'Lancaster', '%', 'Stretch a Film to a specific elongation and measure the drop in force from intial to after 5 minutes at the held distance.', null, 'test', 260),
  ('GTP-027', 'Memory Loss Distance', 'ASTM D5459, ASTM D882', 'Zwick (BT2-FZ0.5TN.D16.001)', 'Lancaster', 'Inches', 'Stretch a film to a specific elongation for a specific timeframe and measure the length change in the sample before and after testing', null, 'test', 270),
  ('GTP-028', 'Optical Clarity Testing', 'ASTM D1003, ASTM E313', 'BYK Haze-Gard i', 'Lancaster', 'Multiple', 'Determine Haze, Yellowing, and Optical clarity of a film', null, 'test', 280),
  ('GTP-029', '90 Degree Bend Test', 'Internal (ref. ASTM D522, ASTM D3330, ASTM…', 'Temperature and Humidity Oven (Espec BTL-433)', 'Lancaster', 'mm', 'Determine the amount of edge peel or sample lift occuring after Heat, Humidity, and/or UV aging.', null, 'test', 290),
  ('GTP-030', 'UV Aging', 'ASTM G155', 'Q-Sun Xe-3', 'Lancaster', 'N/A', 'Age materials at a specific UV irradiance, temperature, and humidity for a specific time', null, 'test', 300),
  ('GTP-031', 'Temperature & Humidity Aging', 'ASTM D618, ASTM D1183', 'Temperature and Humidity Oven (Espec BTL-433)', 'Lancaster', 'N/A', 'Age materials at a specific temperature and humidity for a specific time', null, 'test', 310),
  ('GTP-032', '90 Degree Release Test', 'TLMI L-IA3', 'Release Tester', 'Lancaster', 'g/2"', 'Determine average, breakaway, and peak release force', null, 'test', 320),
  ('GTP-033', 'DMA Test', 'ASTM D4440, ASTM D4065, ASTM E1640', 'TA HR-30 with chiller', 'Lancaster', 'N/A', 'Generate a Rheology curve (G'', G'''', tan delta) and determine Tg of materials', null, 'test', 330)
on conflict (gtp) do nothing;
