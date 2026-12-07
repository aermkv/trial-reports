-- Gardian Trial Reports — migration 0007: keep Trial Reports separate from the
-- Load Diagram Tool. Safe to re-run.
--
-- Why: both apps share one Supabase project, so one sign-in. When Trial Reports
-- invited a brand-new person, the Load Diagram Tool's new-account setup gave
-- them a Load Diagram Tool profile with its default role, and that role is
-- emailed about every new diagram request.
--
-- 1. Trial Reports access now depends only on tr_members. Before, removing
--    someone in the Load Diagram Tool (profiles.role = 'removed') also blocked
--    them here; that link is gone, so step 2 can't lock anyone out of Trial Reports.
create or replace function public.tr_role() returns text
language sql stable security definer set search_path = public as $$
  select role from public.tr_members where user_id = auth.uid() and active
$$;

-- 2. Helper for admins: take away someone's Load Diagram Tool access (and its
--    emails) without touching their Trial Reports access. Sets their Load
--    Diagram Tool role to 'removed', the Tool's own "no access, history kept"
--    state. Run as:  select public.tr_detach_from_ldt('name@gardian.com');
create or replace function public.tr_detach_from_ldt(p_email text) returns text
language plpgsql security definer set search_path = public as $$
declare uid uuid; old_role text;
begin
  if to_regclass('public.profiles') is null then return 'No Load Diagram Tool profiles table.'; end if;
  select id into uid from auth.users where lower(email) = lower(trim(p_email));
  if uid is null then return 'No account with that email.'; end if;
  execute 'select role from public.profiles where id = $1' into old_role using uid;
  if old_role is null then return 'No Load Diagram Tool profile for ' || p_email || '; nothing to change.'; end if;
  execute 'update public.profiles set role = ''removed'' where id = $1' using uid;
  return 'Load Diagram Tool role for ' || p_email || ' changed from ' || old_role || ' to removed. Trial Reports access unchanged.';
end $$;
-- Only runnable from the SQL Editor (no app user can call it).
revoke execute on function public.tr_detach_from_ldt(text) from public, anon, authenticated;
