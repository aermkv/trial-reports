-- Gardian Trial Reports — migration 0006 (first pass of the Dec 1 list).
-- NOT RUN YET: run in the Supabase SQL Editor before the first-pass app goes live.
-- Adds: Engineering Lead on the report; desired and actual dates on each trial.
-- Safe to re-run.

alter table public.tr_reports add column if not exists eng_lead_id   uuid references auth.users(id);
alter table public.tr_reports add column if not exists eng_lead_name text not null default '';

-- desired_date: the requester's desired trial date (Draft)
-- planned_date: the Plant Manager's scheduled date (Scheduling) — already exists
-- actual_date:  the date the trial actually ran (Engineering, Execution)
alter table public.tr_trials add column if not exists desired_date date;
alter table public.tr_trials add column if not exists actual_date  date;

create or replace view public.tr_report_list with (security_invoker = true) as
  select r.id, r.title, r.status, r.last_action, r.requester_name, r.request_date, r.project,
         r.created_by, r.created_at, r.updated_at, r.submitted_at, r.approved_at, r.completed_at,
         coalesce((select jsonb_agg(jsonb_build_object('trial_no', t.trial_no, 'line', t.line, 'line_no', t.line_no,
                     'planned_date', t.planned_date, 'conditions', jsonb_array_length(t.conditions)) order by t.position, t.created_at)
                   from public.tr_trials t where t.report_id = r.id), '[]'::jsonb) as trials,
         r.closed_at, r.eng_lead_id, r.eng_lead_name
  from public.tr_reports r;
grant select on public.tr_report_list to authenticated;
