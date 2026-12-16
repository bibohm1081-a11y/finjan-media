-- Read-only inspection. Run as project owner; does not enable or change anything.
select id, public, file_size_limit, allowed_mime_types from storage.buckets where id='finjan-contact-private';
select schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check from pg_policies where schemaname='storage' and policyname like 'finjan_private_%' order by tablename,policyname;
select c.relname,c.relrowsecurity from pg_class c join pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relname in ('finjan_contact_uploads','finjan_contact_attachments');
select public.finjan_contact_attachment_settings();
select p.oid::regprocedure as function_name, p.prosecdef, pg_get_functiondef(p.oid) as definition from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' and p.proname in ('finjan_contact_can_upload','finjan_contact_reserve_uploads','finjan_contact_send_with_attachments','finjan_contact_upload_status');
