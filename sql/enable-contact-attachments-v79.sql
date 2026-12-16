-- Run as database administrator AFTER reviewing quarantine operations.
-- This does NOT grant staff file access or certify files as malware-free.
begin;
do $$
declare p text; b record; cfg jsonb;
begin
 select * into b from storage.buckets where id='finjan-contact-private';
 if not found or b.public is distinct from false or b.file_size_limit is null or b.file_size_limit>10485760 then
  raise exception 'Private bucket missing or incorrectly configured. Review contact-v7.3.sql first.';
 end if;
 if not (select relrowsecurity from pg_class where oid='storage.objects'::regclass) then raise exception 'Storage RLS is disabled'; end if;
 if to_regclass('public.finjan_contact_uploads') is null or to_regclass('public.finjan_contact_attachments') is null then raise exception 'V7.3 attachment tables missing'; end if;
 foreach p in array array['finjan_private_insert_guard','finjan_private_read_guard','finjan_private_update_guard','finjan_private_delete_guard'] loop
  if not exists(select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname=p and permissive='RESTRICTIVE') then raise exception 'Missing restrictive policy: %',p; end if;
 end loop;
 if not exists(select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='finjan_private_insert' and cmd='INSERT') then raise exception 'Upload policy missing'; end if;
 if to_regprocedure('public.finjan_contact_attachment_settings()') is null or to_regprocedure('public.finjan_contact_reserve_uploads(uuid,jsonb)') is null or to_regprocedure('public.finjan_contact_upload_status(uuid)') is null or to_regprocedure('public.finjan_contact_send_with_attachments(text,text,text,uuid)') is null then raise exception 'Attachment RPC missing'; end if;
 select config into cfg from public.finjan_contact_config where id=1 for update;
 if not found or jsonb_typeof(cfg) is distinct from 'object' then raise exception 'Contact configuration missing'; end if;
 update public.finjan_contact_config set config=jsonb_set(cfg,'{form}',coalesce(cfg->'form','{}'::jsonb)||jsonb_build_object('attachments',coalesce(cfg#>'{form,attachments}','{}'::jsonb)||jsonb_build_object('enabled',true)),true) where id=1;
 if public.finjan_contact_attachment_settings()->>'enabled' is distinct from 'true' then raise exception 'Attachment activation could not be verified'; end if;
end $$;
commit;
select public.finjan_contact_attachment_settings() as attachment_settings;
