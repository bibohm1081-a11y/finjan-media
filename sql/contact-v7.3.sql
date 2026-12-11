-- FINJAN V7.3: private quarantined attachments. Requires V7.0 migration.
-- Run as project owner in Supabase SQL Editor. No public files or read links.
begin;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('finjan-contact-private','finjan-contact-private',false,10485760,array['image/jpeg','image/png','image/webp','application/pdf','application/vnd.openxmlformats-officedocument.wordprocessingml.document'])
on conflict(id) do update set public=false,file_size_limit=10485760,allowed_mime_types=excluded.allowed_mime_types;
create table if not exists public.finjan_contact_uploads(
 user_id uuid not null references auth.users(id) on delete cascade,
 request_id uuid not null, manifest jsonb not null,
 created_at timestamptz not null default now(), finalized_at timestamptz,
 primary key(user_id,request_id)
);
create index if not exists finjan_contact_uploads_time on public.finjan_contact_uploads(user_id,created_at desc);
create table if not exists public.finjan_contact_attachments(
 id uuid primary key default gen_random_uuid(), message_id uuid not null references public.finjan_contact_messages(id) on delete cascade,
 object_path text not null unique, file_name text not null, size_bytes bigint not null, declared_mime text not null,
 scan_state text not null default 'quarantined' check(scan_state in ('quarantined','clean','rejected')),
 created_at timestamptz not null default now()
);
alter table public.finjan_contact_uploads enable row level security;
alter table public.finjan_contact_attachments enable row level security;
revoke all on public.finjan_contact_uploads,public.finjan_contact_attachments from public,anon,authenticated;
-- Configuration is public but contains no sensitive file paths or messages.
create or replace function public.finjan_contact_attachment_settings()
returns jsonb language sql stable security definer set search_path='' as $$
 select jsonb_build_object('enabled',coalesce(c.config #> '{form,attachments,enabled}'='true'::jsonb,false),
 'maxFiles',case when (c.config #>> '{form,attachments,maxFiles}') ~ '^[0-9]{1,2}$' then greatest(1,least(5,(c.config #>> '{form,attachments,maxFiles}')::int)) else 5 end,
 'maxFileBytes',case when (c.config #>> '{form,attachments,maxFileBytes}') ~ '^[0-9]{1,8}$' then greatest(1,least(10485760,(c.config #>> '{form,attachments,maxFileBytes}')::int)) else 10485760 end,
 'maxTotalBytes',case when (c.config #>> '{form,attachments,maxTotalBytes}') ~ '^[0-9]{1,8}$' then greatest(1,least(26214400,(c.config #>> '{form,attachments,maxTotalBytes}')::int)) else 26214400 end,
 'mimeTypes',coalesce((select jsonb_agg(m) from unnest(array['image/jpeg','image/png','image/webp','application/pdf','application/vnd.openxmlformats-officedocument.wordprocessingml.document']) m where jsonb_typeof(c.config #> '{form,attachments,mimeTypes}') is distinct from 'array' or (c.config #> '{form,attachments,mimeTypes}') ? m),'[]'::jsonb))
 from public.finjan_contact_config c where c.id=1;
$$;
revoke all on function public.finjan_contact_attachment_settings() from public,anon,authenticated;
grant execute on function public.finjan_contact_attachment_settings() to anon,authenticated;
-- Only a verified account can reserve exact object paths. A reservation is immutable.
create or replace function public.finjan_contact_reserve_uploads(p_request uuid,p_files jsonb)
returns jsonb language plpgsql security definer set search_path='' as $$
declare uid uuid:=auth.uid(); settings jsonb; item jsonb; manifest jsonb:='[]'::jsonb; old jsonb; total bigint:=0; n int:=0; sz bigint; ext text; mime text; nm text; done timestamptz; started timestamptz;
begin
 if uid is null or p_request is null then raise exception 'Authentication required'; end if;
 if not exists(select 1 from auth.users where id=uid and email_confirmed_at is not null) then raise exception 'Verified email required'; end if;
 perform pg_advisory_xact_lock(hashtextextended(uid::text,712));
 settings:=public.finjan_contact_attachment_settings();
 if settings->>'enabled' is distinct from 'true' then raise exception 'Attachments disabled'; end if;
 if jsonb_typeof(p_files) is distinct from 'array' then raise exception 'Invalid attachment'; end if;
 if jsonb_array_length(p_files) not between 1 and (settings->>'maxFiles')::int then raise exception 'Invalid attachment count'; end if;
 for item in select value from jsonb_array_elements(p_files) loop
  n:=n+1; nm:=item->>'name'; mime:=item->>'mime';
  if nm is null or char_length(nm) not between 1 and 180 or nm ~ '[[:cntrl:]/\\]' or (item->>'size') is null or (item->>'size') !~ '^[0-9]{1,8}$' then raise exception 'Invalid attachment'; end if;
  sz:=(item->>'size')::bigint; ext:=lower(substring(nm from '\.([^.]+)$'));
  if sz not between 1 and (settings->>'maxFileBytes')::bigint or not (settings->'mimeTypes' ? mime) or not coalesce((mime='image/jpeg' and ext in ('jpg','jpeg')) or (mime='image/png' and ext='png') or (mime='image/webp' and ext='webp') or (mime='application/pdf' and ext='pdf') or (mime='application/vnd.openxmlformats-officedocument.wordprocessingml.document' and ext='docx'),false) then raise exception 'Invalid attachment type or size'; end if;
  total:=total+sz;
  manifest:=manifest||jsonb_build_array(jsonb_build_object('name',nm,'mime',mime,'size',sz,'path',uid::text||'/'||p_request::text||'/'||n::text||'.'||ext));
 end loop;
 if total>(settings->>'maxTotalBytes')::bigint then raise exception 'Invalid attachment total'; end if;
 select u.manifest,u.finalized_at,u.created_at into old,done,started from public.finjan_contact_uploads u where u.user_id=uid and u.request_id=p_request;
 if found then
  if old is distinct from manifest then raise exception 'Request identifier already used'; end if;
  if done is null and started<now()-interval '24 hours' then raise exception 'Attachment reservation expired'; end if;
  return manifest;
 end if;
 if exists(select 1 from public.finjan_contact_messages where user_id=uid and request_id=p_request) then raise exception 'Request identifier already used'; end if;
 if (select count(*) from public.finjan_contact_uploads where user_id=uid and created_at>now()-interval '1 hour')>=5 then raise exception 'Rate limit'; end if;
 insert into public.finjan_contact_uploads(user_id,request_id,manifest) values(uid,p_request,manifest);
 return manifest;
end;$$;
revoke all on function public.finjan_contact_reserve_uploads(uuid,jsonb) from public,anon,authenticated;
grant execute on function public.finjan_contact_reserve_uploads(uuid,jsonb) to authenticated;
-- The storage API may insert only into an exact active reservation. No upsert.
create or replace function public.finjan_contact_can_upload(p_path text)
returns boolean language sql stable security definer set search_path='' as $$
 select auth.uid() is not null and (public.finjan_contact_attachment_settings()->>'enabled')='true' and exists(
 select 1 from public.finjan_contact_uploads u cross join lateral jsonb_array_elements(u.manifest) f
 where u.user_id=auth.uid() and u.finalized_at is null and u.created_at>now()-interval '24 hours' and f->>'path'=p_path);
$$;
revoke all on function public.finjan_contact_can_upload(text) from public,anon,authenticated;
grant execute on function public.finjan_contact_can_upload(text) to authenticated,anon;
-- Restrictive policies isolate this bucket even if broader policies already exist.
drop policy if exists finjan_private_insert_guard on storage.objects;
create policy finjan_private_insert_guard on storage.objects as restrictive for insert to public with check(bucket_id<>'finjan-contact-private' or public.finjan_contact_can_upload(name));
drop policy if exists finjan_private_insert on storage.objects;
create policy finjan_private_insert on storage.objects for insert to authenticated with check(bucket_id='finjan-contact-private' and public.finjan_contact_can_upload(name));
drop policy if exists finjan_private_read_guard on storage.objects;
create policy finjan_private_read_guard on storage.objects as restrictive for select to public using(bucket_id<>'finjan-contact-private');
drop policy if exists finjan_private_update_guard on storage.objects;
create policy finjan_private_update_guard on storage.objects as restrictive for update to public using(bucket_id<>'finjan-contact-private') with check(bucket_id<>'finjan-contact-private');
drop policy if exists finjan_private_delete_guard on storage.objects;
create policy finjan_private_delete_guard on storage.objects as restrictive for delete to public using(bucket_id<>'finjan-contact-private');
-- Prevent ordinary API roles from changing this private bucket's visibility or deleting it.
drop policy if exists finjan_private_bucket_update_guard on storage.buckets;
create policy finjan_private_bucket_update_guard on storage.buckets as restrictive for update to public using(id<>'finjan-contact-private') with check(id<>'finjan-contact-private');
drop policy if exists finjan_private_bucket_delete_guard on storage.buckets;
create policy finjan_private_bucket_delete_guard on storage.buckets as restrictive for delete to public using(id<>'finjan-contact-private');
-- Return only status for the caller's reserved paths, never a download URL.
create or replace function public.finjan_contact_upload_status(p_request uuid)
returns jsonb language sql stable security definer set search_path='' as $$
 select coalesce(jsonb_agg(jsonb_build_object('path',f->>'path','state',case when o.id is null then 'missing' when o.metadata->>'size'=f->>'size' and o.metadata->>'mimetype'=f->>'mime' then 'stored' else 'mismatch' end)),'[]'::jsonb)
 from public.finjan_contact_uploads u cross join lateral jsonb_array_elements(u.manifest) f
 left join storage.objects o on o.bucket_id='finjan-contact-private' and o.name=f->>'path'
 where u.user_id=auth.uid() and u.request_id=p_request;
$$;
revoke all on function public.finjan_contact_upload_status(uuid) from public,anon,authenticated;
grant execute on function public.finjan_contact_upload_status(uuid) to authenticated;
-- Atomically record the message and quarantined attachment metadata. Existing V7.0
-- RPC remains available for messages without attachments. MIME metadata is NOT a malware scan.
create or replace function public.finjan_contact_send_with_attachments(p_type text,p_subject text,p_message text,p_request uuid)
returns jsonb language plpgsql security definer set search_path='' as $$
declare uid uuid:=auth.uid(); u public.finjan_contact_uploads%rowtype; result jsonb; mid uuid; f jsonb; states jsonb; settings jsonb;
begin
 if uid is null or p_request is null then raise exception 'Authentication required'; end if;
 perform pg_advisory_xact_lock(hashtextextended(uid::text,712));
 select * into u from public.finjan_contact_uploads where user_id=uid and request_id=p_request;
 if not found then raise exception 'Invalid attachment reservation'; end if;
 if u.finalized_at is not null then return public.finjan_contact_send(p_type,p_subject,p_message,p_request); end if;
 settings:=public.finjan_contact_attachment_settings();
 if settings->>'enabled' is distinct from 'true' then raise exception 'Attachments disabled'; end if;
 if u.created_at<now()-interval '24 hours' then raise exception 'Attachment reservation expired'; end if;
 if exists(select 1 from public.finjan_contact_messages where user_id=uid and request_id=p_request) then raise exception 'Request identifier already used'; end if;
 if jsonb_array_length(u.manifest)>(settings->>'maxFiles')::int or (select sum((x->>'size')::bigint) from jsonb_array_elements(u.manifest) x)>(settings->>'maxTotalBytes')::bigint or exists(select 1 from jsonb_array_elements(u.manifest) x where (x->>'size')::bigint>(settings->>'maxFileBytes')::bigint or not(settings->'mimeTypes' ? (x->>'mime'))) then raise exception 'Invalid attachment limits'; end if;
 states:=public.finjan_contact_upload_status(p_request);
 if jsonb_array_length(states)<>jsonb_array_length(u.manifest) or exists(select 1 from jsonb_array_elements(states) x where x->>'state'<>'stored') then raise exception 'Attachment upload incomplete'; end if;
 result:=public.finjan_contact_send(p_type,p_subject,p_message,p_request);
 select id into mid from public.finjan_contact_messages where user_id=uid and request_id=p_request;
 for f in select value from jsonb_array_elements(u.manifest) loop
  insert into public.finjan_contact_attachments(message_id,object_path,file_name,size_bytes,declared_mime) values(mid,f->>'path',f->>'name',(f->>'size')::bigint,f->>'mime');
 end loop;
 update public.finjan_contact_uploads set finalized_at=now() where user_id=uid and request_id=p_request;
 return result;
end;$$;
revoke all on function public.finjan_contact_send_with_attachments(text,text,text,uuid) from public,anon,authenticated;
grant execute on function public.finjan_contact_send_with_attachments(text,text,text,uuid) to authenticated;
commit;
