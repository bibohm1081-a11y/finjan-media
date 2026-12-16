-- OPTIONAL: enables private quarantine intake ONLY, never file access or malware clearance.
-- Run attachment-preflight.sql first, inspect all policies/functions, and establish trusted
-- malware scanning + cleanup procedures. Change reviewed to true only after that review.
begin;
do $$
declare reviewed constant boolean := false; n integer; b record;
begin
 if not reviewed then raise exception 'Review private quarantine and scanning procedures first; set reviewed=true only after approval'; end if;
 select public,file_size_limit,allowed_mime_types into b from storage.buckets where id='finjan-contact-private';
 if not found or b.public is distinct from false or b.file_size_limit is null or b.file_size_limit>10485760 or b.allowed_mime_types is null or not (b.allowed_mime_types <@ array['image/jpeg','image/png','image/webp','application/pdf','application/vnd.openxmlformats-officedocument.wordprocessingml.document']::text[]) then raise exception 'Private bucket or limits invalid'; end if;
 select count(*) into n from pg_policies where schemaname='storage' and tablename='objects' and permissive='RESTRICTIVE' and ((policyname='finjan_private_insert_guard' and cmd='INSERT' and with_check like '%finjan_contact_can_upload%') or (policyname='finjan_private_read_guard' and cmd='SELECT' and qual like '%finjan-contact-private%') or (policyname='finjan_private_update_guard' and cmd='UPDATE' and qual like '%finjan-contact-private%' and with_check like '%finjan-contact-private%') or (policyname='finjan_private_delete_guard' and cmd='DELETE' and qual like '%finjan-contact-private%'));
 if n<>4 then raise exception 'Required restrictive object guards missing; restore V7.3 policies'; end if;
 if not exists(select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='finjan_private_insert' and cmd='INSERT' and 'authenticated'=any(roles) and with_check like '%finjan_contact_can_upload%') then raise exception 'Authenticated reserved path policy missing'; end if;
 if to_regprocedure('public.finjan_contact_can_upload(text)') is null or to_regprocedure('public.finjan_contact_reserve_uploads(uuid,jsonb)') is null or to_regprocedure('public.finjan_contact_upload_status(uuid)') is null or to_regprocedure('public.finjan_contact_send_with_attachments(text,text,text,uuid)') is null then raise exception 'V7.3 functions missing'; end if;
 select count(*) into n from pg_class c join pg_namespace s on s.oid=c.relnamespace where s.nspname='public' and c.relname in ('finjan_contact_uploads','finjan_contact_attachments') and c.relrowsecurity;
 if n<>2 then raise exception 'Private attachment RLS missing'; end if;
 update public.finjan_contact_config set config=jsonb_set(config,'{form}',coalesce(config->'form','{}'::jsonb)||jsonb_build_object('attachments',coalesce(config#>'{form,attachments}','{}'::jsonb)||jsonb_build_object('enabled',true)),true) where id=1;
 if not found then raise exception 'Contact configuration missing'; end if;
end $$;
commit;
select public.finjan_contact_attachment_settings();
