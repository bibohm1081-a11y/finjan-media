-- Finjan V9.4 — public media use only; no changes to editorial state/history.
begin;
do $$ begin
 if to_regprocedure('public.finjan_site_manager_check()') is null then
  raise exception 'Install editorial foundation first';
 end if;
 if to_regprocedure('public.finjan_studio_validate(jsonb)') is null then raise exception 'Install V9.3 first'; end if;
 perform public.finjan_studio_validate('{"header_logo_dark":"https://example.supabase.co/storage/v1/object/public/finjan-studio-media/11111111-1111-4111-8111-111111111111.png"}'::jsonb);
end $$;
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('finjan-studio-media','finjan-studio-media',true,41943040,
 array['image/png','image/jpeg','image/webp','image/avif','video/mp4','video/webm'])
on conflict (id) do nothing;
-- Refuse to silently repurpose a bucket with unexpected settings.
do $$ begin
 if not exists (select 1 from storage.buckets where id='finjan-studio-media' and public
   and file_size_limit=41943040 and allowed_mime_types @> array['image/png','image/jpeg','image/webp','image/avif','video/mp4','video/webm']
   and cardinality(allowed_mime_types)=6) then raise exception 'Unexpected existing media bucket configuration'; end if;
end $$;
-- Restrictive policies also protect against broader existing permissive policies.
drop policy if exists finjan94_media_insert_gate on storage.objects;
create policy finjan94_media_insert_gate on storage.objects as restrictive for insert to authenticated
with check (case when bucket_id='finjan-studio-media' then
 (coalesce(public.finjan_site_manager_check(),false) and name ~ '^[a-f0-9-]{36}\.(png|jpg|webp|avif|mp4|webm)$') else true end);
drop policy if exists finjan94_media_guest_insert_gate on storage.objects;
create policy finjan94_media_guest_insert_gate on storage.objects as restrictive for insert to anon
with check (bucket_id <> 'finjan-studio-media');
drop policy if exists finjan94_media_insert on storage.objects;
create policy finjan94_media_insert on storage.objects for insert to authenticated
with check (bucket_id='finjan-studio-media' and coalesce(public.finjan_site_manager_check(),false));
drop policy if exists finjan94_media_select_gate on storage.objects;
create policy finjan94_media_select_gate on storage.objects as restrictive for select to public
using (bucket_id <> 'finjan-studio-media');
drop policy if exists finjan94_media_update_gate on storage.objects;
create policy finjan94_media_update_gate on storage.objects as restrictive for update to public
using (bucket_id <> 'finjan-studio-media') with check (bucket_id <> 'finjan-studio-media');
drop policy if exists finjan94_media_delete_gate on storage.objects;
create policy finjan94_media_delete_gate on storage.objects as restrictive for delete to public
using (bucket_id <> 'finjan-studio-media');
-- Public URL downloads do not use SELECT RLS. Never upload private files.
create table if not exists public.finjan_studio_media_metadata (
 path text primary key,
 title text not null default '' check (char_length(title)<=160),
 alt text not null default '' check (char_length(alt)<=300),
 category text not null default '' check (char_length(category)<=80),
 source text not null default '' check (char_length(source)<=300),
 rights text not null default '' check (char_length(rights)<=300),
 archived boolean not null default false,
 updated_at timestamptz not null default now()
);
alter table public.finjan_studio_media_metadata enable row level security;
revoke all on public.finjan_studio_media_metadata from public,anon,authenticated;
-- Storage is authoritative, so even an upload interrupted before metadata save is discoverable.
create or replace function public.finjan_studio_media_list(p_offset integer default 0)
returns jsonb language plpgsql stable security definer set search_path='' as $$
declare result jsonb;
begin
 if not coalesce(public.finjan_site_manager_check(),false) then raise exception 'Editorial access denied' using errcode='42501'; end if;
 if p_offset is null or p_offset<0 then raise exception 'Invalid offset'; end if;
 select coalesce(jsonb_agg(to_jsonb(r) order by r.created_at desc,r.path),'[]'::jsonb) into result from (
 select o.name as path, o.created_at, o.metadata->>'size' as bytes, o.metadata->>'mimetype' as mime,
 coalesce(m.title,'') as title,coalesce(m.alt,'') as alt,coalesce(m.category,'') as category,
 coalesce(m.source,'') as source,coalesce(m.rights,'') as rights,coalesce(m.archived,false) as archived
 from storage.objects o left join public.finjan_studio_media_metadata m on m.path=o.name
 where o.bucket_id='finjan-studio-media' and o.name ~ '^[a-f0-9-]{36}\.(png|jpg|webp|avif|mp4|webm)$'
 order by o.created_at desc,o.name limit 100 offset p_offset
 ) r;
 return result;
end $$;
create or replace function public.finjan_studio_media_edit(p_path text,p_title text,p_alt text,p_category text,p_source text,p_rights text,p_archived boolean)
returns void language plpgsql security definer set search_path='' as $$
begin
 if not coalesce(public.finjan_site_manager_check(),false) then raise exception 'Editorial access denied' using errcode='42501'; end if;
 if p_path is null or p_path !~ '^[a-f0-9-]{36}\.(png|jpg|webp|avif|mp4|webm)$' or not exists
 (select 1 from storage.objects where bucket_id='finjan-studio-media' and name=p_path) then raise exception 'Media not found'; end if;
 insert into public.finjan_studio_media_metadata(path,title,alt,category,source,rights,archived)
 values(p_path,p_title,p_alt,p_category,p_source,p_rights,p_archived)
 on conflict(path) do update set title=excluded.title,alt=excluded.alt,category=excluded.category,source=excluded.source,rights=excluded.rights,archived=excluded.archived,updated_at=now();
end $$;
revoke all on function public.finjan_studio_media_list(integer) from public,anon,authenticated;
revoke all on function public.finjan_studio_media_edit(text,text,text,text,text,text,boolean) from public,anon,authenticated;
grant execute on function public.finjan_studio_media_list(integer) to authenticated;
grant execute on function public.finjan_studio_media_edit(text,text,text,text,text,text,boolean) to authenticated;
-- Verify function grants and table grants before commit.
do $$ begin
 if has_function_privilege('anon','public.finjan_studio_media_list(integer)','execute')
 or has_function_privilege('anon','public.finjan_studio_media_edit(text,text,text,text,text,text,boolean)','execute')
 or has_table_privilege('anon','public.finjan_studio_media_metadata','select')
 or has_table_privilege('authenticated','public.finjan_studio_media_metadata','select')
 then raise exception 'Media grants are too broad'; end if;
end $$;
commit;
