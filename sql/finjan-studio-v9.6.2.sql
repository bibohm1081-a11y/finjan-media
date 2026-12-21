-- Run once after V9.4. Preserves storage objects, policies, metadata and all content.
begin;
do $$ begin
 if not exists (select 1 from storage.buckets where id='finjan-studio-media' and public) then
   raise exception 'Finjan public media bucket not found';
 end if;
 if to_regprocedure('public.finjan_site_manager_check()') is null then
   raise exception 'Finjan manager check not found';
 end if;
end $$;
-- Free-compatible default. Never lower a previously increased limit.
update storage.buckets
set file_size_limit=greatest(coalesce(file_size_limit,0),52428800)
where id='finjan-studio-media';
-- The dashboard's project-wide storage limit still applies.
create or replace function public.finjan_studio_media_limit()
returns bigint language plpgsql stable security definer set search_path='' as $$
declare n bigint;
begin
 if not coalesce(public.finjan_site_manager_check(),false) then
   raise exception 'Editorial access denied' using errcode='42501';
 end if;
 select file_size_limit into n from storage.buckets where id='finjan-studio-media';
 return coalesce(n,41943040);
end $$;
revoke all on function public.finjan_studio_media_limit() from public,anon,authenticated;
grant execute on function public.finjan_studio_media_limit() to authenticated;
commit;
select id,file_size_limit,round(file_size_limit::numeric/1048576,2) as limit_mb from storage.buckets where id='finjan-studio-media';
