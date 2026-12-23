-- Run this entire file in the SQL Editor, as the database administrator.
-- Does not change content, drafts, storage or existing manager records.
begin;

do $preflight$
declare old_def text; old_owner name;
begin
  if to_regprocedure('public.finjan_site_manager_check()') is null then
    raise exception 'Existing manager check not found; stop and verify the previous installation';
  end if;
  if not exists(select 1 from information_schema.columns where table_schema='public' and table_name='finjan_site_managers' and column_name='user_id' and udt_name='uuid') then
    raise exception 'Existing manager table schema differs; no changes made';
  end if;
  select pg_get_userbyid(proowner) into old_owner from pg_proc where oid='public.finjan_site_manager_check()'::regprocedure;
  if old_owner <> current_user then
    raise exception 'Run as the existing manager function owner (%)', old_owner;
  end if;
  if to_regprocedure('public.finjan_site_manager_check_legacy_v981()') is null then
    old_def := pg_get_functiondef('public.finjan_site_manager_check()'::regprocedure);
    if position('CREATE OR REPLACE FUNCTION public.finjan_site_manager_check()' in old_def) <> 1 then
      raise exception 'Unexpected manager definition; no changes made';
    end if;
    execute replace(old_def,'CREATE OR REPLACE FUNCTION public.finjan_site_manager_check()','CREATE OR REPLACE FUNCTION public.finjan_site_manager_check_legacy_v981()');
  end if;
end;
$preflight$;

create table if not exists public.finjan_editorial_owner_v981 (
  singleton boolean primary key default true check(singleton),
  user_id uuid not null unique references auth.users(id) on delete restrict
);
create table if not exists public.finjan_editorial_team_v981 (
  user_id uuid primary key references auth.users(id) on delete cascade,
  granted_at timestamptz not null default now(),
  granted_by uuid not null
);
alter table public.finjan_editorial_owner_v981 enable row level security;
alter table public.finjan_editorial_team_v981 enable row level security;
revoke all on table public.finjan_editorial_owner_v981, public.finjan_editorial_team_v981 from public, anon, authenticated;
revoke all on function public.finjan_site_manager_check_legacy_v981() from public, anon, authenticated;

do $owner$
declare owner_id uuid; matches integer;
begin
  if not exists(select 1 from public.finjan_editorial_owner_v981) then
    select count(*) into matches from auth.users where lower(email)='bibohm1081@gmail.com' and email_confirmed_at is not null and deleted_at is null;
    if matches <> 1 then raise exception 'The owner email must identify exactly one verified account'; end if;
    select id into owner_id from auth.users where lower(email)='bibohm1081@gmail.com' and email_confirmed_at is not null and deleted_at is null;
    if not exists(select 1 from public.finjan_site_managers where user_id=owner_id) then raise exception 'The owner is not an existing site manager; no changes made'; end if;
    insert into public.finjan_editorial_owner_v981(singleton,user_id) values(true,owner_id);
  end if;
end;
$owner$;

-- Replace the function in place, retaining its OID and prior grants.
-- Its previous behavior is preserved; every existing caller now also accepts delegated managers.
create or replace function public.finjan_site_manager_check()
returns boolean language sql stable security definer set search_path = ''
as $manager$
  select auth.uid() is not null and (
    coalesce(public.finjan_site_manager_check_legacy_v981(),false)
    or exists(select 1 from public.finjan_editorial_owner_v981 where user_id=auth.uid())
    or exists(select 1 from public.finjan_editorial_team_v981 where user_id=auth.uid())
  );
$manager$;

create or replace function public.finjan_editorial_owner_check()
returns boolean language sql stable security definer set search_path = ''
as $check$
  select auth.uid() is not null and exists(select 1 from public.finjan_editorial_owner_v981 where user_id=auth.uid());
$check$;

create or replace function public.finjan_editorial_team_list()
returns jsonb language plpgsql stable security definer set search_path = ''
as $list$
begin
  if public.finjan_editorial_owner_check() is distinct from true then raise exception 'Owner access required' using errcode='42501'; end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object('id',u.id,'email',u.email,'role',m.role,'granted_at',m.granted_at) order by m.rank,lower(u.email))
    from (
      select user_id, 'owner'::text as role, null::timestamptz as granted_at,0 as rank from public.finjan_editorial_owner_v981
      union all
      select distinct s.user_id,'existing',null::timestamptz,1 from public.finjan_site_managers s
      where not exists(select 1 from public.finjan_editorial_owner_v981 o where o.user_id=s.user_id)
      union all
      select d.user_id,'editor',d.granted_at,2 from public.finjan_editorial_team_v981 d
      where not exists(select 1 from public.finjan_site_managers s where s.user_id=d.user_id)
        and not exists(select 1 from public.finjan_editorial_owner_v981 o where o.user_id=d.user_id)
    ) m join auth.users u on u.id=m.user_id
  ),'[]'::jsonb);
end;
$list$;

create or replace function public.finjan_editorial_team_grant(p_email text)
returns jsonb language plpgsql security definer set search_path = ''
as $grant_team$
declare target uuid; matches integer;
begin
  if public.finjan_editorial_owner_check() is distinct from true then raise exception 'Owner access required' using errcode='42501'; end if;
  if p_email is null or length(trim(p_email)) not between 3 and 320 then raise exception 'Enter a valid email'; end if;
  select count(*) into matches from auth.users where lower(email)=lower(trim(p_email)) and email_confirmed_at is not null and deleted_at is null;
  if matches <> 1 then raise exception 'No unique verified account found for this email'; end if;
  select id into target from auth.users where lower(email)=lower(trim(p_email)) and email_confirmed_at is not null and deleted_at is null;
  if exists(select 1 from public.finjan_editorial_owner_v981 where user_id=target) then raise exception 'This is the owner account'; end if;
  if exists(select 1 from public.finjan_site_managers where user_id=target) then raise exception 'This account already has existing manager access'; end if;
  insert into public.finjan_editorial_team_v981(user_id,granted_by) values(target,auth.uid()) on conflict(user_id) do nothing;
  return public.finjan_editorial_team_list();
end;
$grant_team$;

create or replace function public.finjan_editorial_team_revoke(p_user_id uuid)
returns jsonb language plpgsql security definer set search_path = ''
as $revoke_team$
begin
  if public.finjan_editorial_owner_check() is distinct from true then raise exception 'Owner access required' using errcode='42501'; end if;
  if p_user_id is null or exists(select 1 from public.finjan_editorial_owner_v981 where user_id=p_user_id) then raise exception 'Cannot revoke the owner'; end if;
  if exists(select 1 from public.finjan_site_managers where user_id=p_user_id) then raise exception 'Existing manager access is not managed by this tool'; end if;
  delete from public.finjan_editorial_team_v981 where user_id=p_user_id;
  return public.finjan_editorial_team_list();
end;
$revoke_team$;

revoke all on function public.finjan_editorial_owner_check(), public.finjan_editorial_team_list(), public.finjan_editorial_team_grant(text), public.finjan_editorial_team_revoke(uuid) from public, anon, authenticated;
grant execute on function public.finjan_editorial_owner_check(), public.finjan_editorial_team_list(), public.finjan_editorial_team_grant(text), public.finjan_editorial_team_revoke(uuid) to authenticated;
notify pgrst, 'reload schema';
commit;

select 'V9.8.1 installed' as result,
  exists(select 1 from public.finjan_editorial_owner_v981) as owner_configured,
  not has_table_privilege('authenticated','public.finjan_editorial_team_v981','SELECT') as team_private,
  not has_function_privilege('anon','public.finjan_editorial_team_grant(text)','EXECUTE') as guest_grant_blocked;
