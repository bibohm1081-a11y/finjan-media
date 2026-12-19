-- Apply only after confirming existing finjan_site_manager_check() is deployed.
-- This migration adds new isolated tables and functions; it does not alter existing auth or content.
begin;
do $$ begin
 if to_regprocedure('public.finjan_site_manager_check()') is null then
   raise exception 'Existing server manager check is required. Migration aborted.';
 end if;
end $$;
create table if not exists public.finjan_studio_state (
 id boolean primary key default true check(id),
 draft jsonb not null default '{}'::jsonb,
 published jsonb not null default '{}'::jsonb,
 revision bigint not null default 0,
 published_revision bigint not null default 0,
 updated_at timestamptz not null default now()
);
insert into public.finjan_studio_state(id) values(true) on conflict do nothing;
create table if not exists public.finjan_studio_history (
 id bigint generated always as identity primary key,
 event text not null check(event in ('save','publish','restore')),
 actor uuid not null,
 revision bigint not null,
 before_value jsonb not null,
 after_value jsonb not null,
 created_at timestamptz not null default now()
);
alter table public.finjan_studio_state enable row level security;
alter table public.finjan_studio_history enable row level security;
revoke all on public.finjan_studio_state,public.finjan_studio_history from public,anon,authenticated;
-- No direct client table access. Every write goes through guarded RPCs.
create or replace function public.finjan_studio_guard() returns void
language plpgsql security definer set search_path=pg_catalog,public as $$
begin
 if auth.uid() is null or public.finjan_site_manager_check() is distinct from true then
  raise exception 'Editorial access denied' using errcode='42501';
 end if;
end $$;
create or replace function public.finjan_studio_validate(p jsonb) returns void
language plpgsql immutable set search_path=pg_catalog,public as $$
declare k text; v jsonb;
begin
 if p is null or jsonb_typeof(p)<>'object' or octet_length(p::text)>24000 then raise exception 'Invalid settings'; end if;
 for k,v in select key,value from jsonb_each(p) loop
  if k in ('videos_hide','articles_hide','archive_hide') then
   if jsonb_typeof(v)<>'boolean' then raise exception 'Invalid boolean'; end if;
  elsif k ~ '^(videos|articles|archive|tagline)_(ar|en)$' or k ~ '^nav_(index|videos|articles|beyond|live|about|contact)_(ar|en)$' then
   if jsonb_typeof(v)<>'string' or char_length(v#>>'{}')>160 or btrim(v#>>'{}')='' then raise exception 'Invalid text'; end if;
  else raise exception 'Unsupported field'; end if;
 end loop;
end $$;
create or replace function public.finjan_studio_public() returns jsonb
language sql stable security definer set search_path=pg_catalog,public as $$
 select published from public.finjan_studio_state where id=true
$$;
create or replace function public.finjan_studio_read() returns jsonb
language plpgsql security definer set search_path=pg_catalog,public as $$
declare s public.finjan_studio_state;
begin perform public.finjan_studio_guard(); select * into strict s from public.finjan_studio_state where id=true; return to_jsonb(s); end $$;
create or replace function public.finjan_studio_save(p_data jsonb,p_revision bigint) returns jsonb
language plpgsql security definer set search_path=pg_catalog,public as $$
declare s public.finjan_studio_state; old_value jsonb;
begin
 perform public.finjan_studio_guard(); perform public.finjan_studio_validate(p_data);
 select * into strict s from public.finjan_studio_state where id=true for update;
 if s.revision is distinct from p_revision then raise exception 'Revision conflict: reload before continuing'; end if;
 if s.draft=p_data then return to_jsonb(s); end if;
 old_value:=s.draft;
 update public.finjan_studio_state set draft=p_data,revision=revision+1,updated_at=now() where id=true returning * into s;
 insert into public.finjan_studio_history(event,actor,revision,before_value,after_value) values('save',auth.uid(),s.revision,old_value,p_data);
 return to_jsonb(s);
end $$;
create or replace function public.finjan_studio_publish(p_revision bigint) returns jsonb
language plpgsql security definer set search_path=pg_catalog,public as $$
declare s public.finjan_studio_state; old_value jsonb;
begin
 perform public.finjan_studio_guard();
 select * into strict s from public.finjan_studio_state where id=true for update;
 if s.revision is distinct from p_revision then raise exception 'Revision conflict: reload before continuing'; end if;
 perform public.finjan_studio_validate(s.draft);
 if s.published=s.draft then return to_jsonb(s); end if;
 old_value:=s.published;
 update public.finjan_studio_state set published=draft,published_revision=revision,updated_at=now() where id=true returning * into s;
 insert into public.finjan_studio_history(event,actor,revision,before_value,after_value) values('publish',auth.uid(),s.revision,old_value,s.published);
 return to_jsonb(s);
end $$;
create or replace function public.finjan_studio_history_list() returns jsonb
language plpgsql security definer set search_path=pg_catalog,public as $$
begin
 perform public.finjan_studio_guard();
 return coalesce((select jsonb_agg(to_jsonb(h) order by id desc) from (select * from public.finjan_studio_history order by id desc limit 100) h),'[]'::jsonb);
end $$;
create or replace function public.finjan_studio_restore(p_id bigint,p_revision bigint) returns jsonb
language plpgsql security definer set search_path=pg_catalog,public as $$
declare s public.finjan_studio_state; v jsonb; old_value jsonb;
begin
 perform public.finjan_studio_guard();
 select after_value into strict v from public.finjan_studio_history where id=p_id;
 perform public.finjan_studio_validate(v);
 select * into strict s from public.finjan_studio_state where id=true for update;
 if s.revision is distinct from p_revision then raise exception 'Revision conflict: reload before continuing'; end if;
 old_value:=s.draft;
 update public.finjan_studio_state set draft=v,revision=revision+1,updated_at=now() where id=true returning * into s;
 insert into public.finjan_studio_history(event,actor,revision,before_value,after_value) values('restore',auth.uid(),s.revision,old_value,v);
 return to_jsonb(s);
end $$;
revoke execute on function public.finjan_studio_guard(),public.finjan_studio_validate(jsonb),public.finjan_studio_read(),public.finjan_studio_save(jsonb,bigint),public.finjan_studio_publish(bigint),public.finjan_studio_history_list(),public.finjan_studio_restore(bigint,bigint),public.finjan_studio_public() from public,anon,authenticated;
grant execute on function public.finjan_studio_public() to anon,authenticated;
grant execute on function public.finjan_studio_read(),public.finjan_studio_save(jsonb,bigint),public.finjan_studio_publish(bigint),public.finjan_studio_history_list(),public.finjan_studio_restore(bigint,bigint) to authenticated;
commit;
