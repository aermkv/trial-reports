\set ON_ERROR_STOP on
-- 0007: an engineer with a Load Diagram Tool profile (default role) is detached
-- from the Tool without losing Trial Reports access.
create table if not exists public.profiles(id uuid primary key, email text, role text);
insert into auth.users values ('00000000-0000-0000-0000-0000000000e1','new.engineer@gardian.com');
insert into public.profiles values ('00000000-0000-0000-0000-0000000000e1','new.engineer@gardian.com','member');
insert into tr_members(user_id,email,full_name,role) values ('00000000-0000-0000-0000-0000000000e1','new.engineer@gardian.com','New Engineer','engineer');
select public.tr_detach_from_ldt('New.Engineer@gardian.com');
select role as ldt_role from public.profiles where email='new.engineer@gardian.com';
set role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-0000000000e1',false);
select coalesce(tr_role(),'NULL') as trial_reports_role;
do $$ begin perform public.tr_detach_from_ldt('x@y.com'); raise exception 'SHOULD FAIL'; exception when insufficient_privilege then raise notice 'ok: app users cannot call it'; end $$;
reset role;
select public.tr_detach_from_ldt('nobody@gardian.com');
select 'SEPARATION TESTS PASSED';
