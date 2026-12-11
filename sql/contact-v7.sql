-- Apply in existing Supabase SQL editor. No changes to existing profile/AI tables.
begin;
create table if not exists public.finjan_contact_config (
 id integer primary key check(id=1), config jsonb not null default '{}'::jsonb check(jsonb_typeof(config)='object')
);
insert into public.finjan_contact_config(id) values(1) on conflict do nothing;
alter table public.finjan_contact_config enable row level security;
revoke all on public.finjan_contact_config from public, anon, authenticated;
grant select on public.finjan_contact_config to anon, authenticated;
drop policy if exists contact_config_read on public.finjan_contact_config;
create policy contact_config_read on public.finjan_contact_config for select to anon,authenticated using (true);
create table if not exists public.finjan_contact_messages (
 id uuid primary key default gen_random_uuid(),
 reference text not null unique default ('FJN-'||upper(replace(gen_random_uuid()::text,'-',''))),
 user_id uuid not null references auth.users(id) on delete cascade,
 request_id uuid not null,
 sender_name text not null, sender_email text not null,
 type_id text not null, type_label text not null,
 subject text not null check(char_length(subject) between 1 and 200),
 message text not null check(char_length(message) between 1 and 3000),
 created_at timestamptz not null default now(),
 state text not null default 'new' check(state in ('new','review','replied','archived')),
 priority text not null default 'normal' check(priority in ('normal','important','spam')),
 assigned_to uuid references auth.users(id) on delete set null,
 internal_notes text, actions jsonb not null default '[]'::jsonb,
 unique(user_id,request_id)
);
alter table public.finjan_contact_messages enable row level security;
revoke all on public.finjan_contact_messages from public,anon,authenticated;
create index if not exists finjan_contact_user_time on public.finjan_contact_messages(user_id,created_at desc);
create or replace function public.finjan_contact_send(p_type text,p_subject text,p_message text,p_request uuid)
returns jsonb language plpgsql security definer set search_path='' as $$
declare uid uuid:=auth.uid(); ref text; nm text; em text; typ text; cfg jsonb; lim integer:=3000; old_subject text; old_message text; old_type text;
begin
 if uid is null or p_request is null then raise exception 'Authentication required'; end if;
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(uid::text, 712));
 select reference,subject,message,type_id into ref,old_subject,old_message,old_type from public.finjan_contact_messages where user_id=uid and request_id=p_request;
 if found then
  if old_subject is distinct from pg_catalog.btrim(p_subject) or old_message is distinct from pg_catalog.btrim(p_message) or old_type is distinct from p_type then raise exception 'Request identifier already used'; end if;
  return pg_catalog.jsonb_build_object('reference',ref);
 end if;
 select config into cfg from public.finjan_contact_config where id=1;
 if pg_catalog.jsonb_typeof(cfg->'types')='array' then
  select x->>1 into typ from pg_catalog.jsonb_array_elements(cfg->'types') x where x->>0=p_type and (x->>3 is distinct from 'false') limit 1;
 else
  typ:=case p_type when 'general' then 'تواصل عام' when 'media' then 'استفسار إعلامي' when 'interview' then 'طلب مقابلة' when 'partnership' then 'تعاون أو شراكة' when 'advertising' then 'إعلان أو رعاية' when 'story' then 'إرسال قصة أو معلومة' when 'correction' then 'تصحيح معلومة' when 'support' then 'دعم تقني' end;
 end if;
 if (cfg->'form'->>'max') ~ '^[0-9]{1,4}$' then lim:=greatest(100,least(3000,(cfg->'form'->>'max')::integer)); end if;
 if typ is null or p_subject is null or p_message is null or pg_catalog.char_length(pg_catalog.btrim(p_subject)) not between 1 and 200 or pg_catalog.char_length(pg_catalog.btrim(p_message)) not between 1 and lim then raise exception 'Invalid message'; end if;
 if (select count(*) from public.finjan_contact_messages where user_id=uid and created_at>pg_catalog.now()-interval '1 hour')>=5 then raise exception 'Rate limit'; end if;
 if exists(select 1 from public.finjan_contact_messages where user_id=uid and type_id=p_type and subject=pg_catalog.btrim(p_subject) and message=pg_catalog.btrim(p_message) and created_at>pg_catalog.now()-interval '10 minutes') then raise exception 'Duplicate message'; end if;
 select coalesce(nullif(raw_user_meta_data->>'finjan_name',''),nullif(raw_user_meta_data->>'full_name',''),nullif(raw_user_meta_data->>'name',''),split_part(email,'@',1)),email into nm,em from auth.users where id=uid and email_confirmed_at is not null;
 if em is null then raise exception 'Verified email required'; end if;
 insert into public.finjan_contact_messages(user_id,request_id,sender_name,sender_email,type_id,type_label,subject,message) values(uid,p_request,left(coalesce(nm,'Reader'),200),em,p_type,typ,pg_catalog.btrim(p_subject),pg_catalog.btrim(p_message)) returning reference into ref;
 return pg_catalog.jsonb_build_object('reference',ref);
end; $$;
revoke all on function public.finjan_contact_send(text,text,text,uuid) from public,anon,authenticated;
grant execute on function public.finjan_contact_send(text,text,text,uuid) to authenticated;
commit;
