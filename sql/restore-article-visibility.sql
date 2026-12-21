-- Restore visibility without publishing draft content or deleting any records.
begin;
insert into public.finjan_article_catalog_versions(revision,snapshot)
select published_revision,published from public.finjan_article_catalog_state
where id and published is not null and published->'settings'->>'showSamples'='false';
update public.finjan_article_catalog_state
set draft = case when draft is not null then jsonb_set(draft,'{settings,showSamples}','true'::jsonb) else draft end,
    published = case when published is not null then jsonb_set(published,'{settings,showSamples}','true'::jsonb) else published end,
    revision = revision + 1,
    published_revision = case when published is not null then revision + 1 else published_revision end,
    updated_at = now()
where id = true and (draft->'settings'->>'showSamples' = 'false' or published->'settings'->>'showSamples' = 'false');
commit;
select id, revision, published_revision,
       published->'settings'->>'showSamples' as samples_visible,
       (select count(*) from jsonb_array_elements(coalesce(published->'records','[]'::jsonb)) r where r->>'status'='sample') as sample_count,
       (select count(*) from jsonb_array_elements(coalesce(published->'records','[]'::jsonb)) r where r->>'status'='published') as published_count
from public.finjan_article_catalog_state;
