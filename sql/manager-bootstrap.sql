-- Run after V7.6 and V7.7. Verified account only; no client-side email authorization.
begin;
create table if not exists public.finjan_site_managers(user_id uuid primary key references auth.users(id) on delete cascade, enabled boolean not null default true);
alter table public.finjan_site_managers enable row level security;
revoke all on public.finjan_site_managers from public,anon,authenticated;
create or replace function public.finjan_site_manager_check() returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.finjan_site_managers where user_id=auth.uid() and enabled) $$;
revoke all on function public.finjan_site_manager_check() from public,anon,authenticated;
grant execute on function public.finjan_site_manager_check() to authenticated;
do $$ declare manager uuid; begin
 select id into strict manager from auth.users where lower(email)='bibohm1081@gmail.com' and email_confirmed_at is not null;
 insert into public.finjan_site_managers(user_id,enabled) values(manager,true) on conflict(user_id) do update set enabled=true;
 insert into public.finjan_contact_editors(user_id,enabled) values(manager,true) on conflict(user_id) do update set enabled=true;
 insert into public.finjan_contact_staff(user_id,enabled) values(manager,true) on conflict(user_id) do update set enabled=true;
end $$;
commit;
select 'Manager permissions configured' as result;
