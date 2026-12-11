-- OPTIONAL: enable private QUARANTINE intake only after checking bucket and policies.
-- No reviewer access is granted; a trusted administrator must scan files before release.
update public.finjan_contact_config set config=jsonb_set(config,'{form}',coalesce(config->'form','{}'::jsonb)||jsonb_build_object('attachments',coalesce(config #> '{form,attachments}','{}'::jsonb)||jsonb_build_object('enabled',true)),true) where id=1;
