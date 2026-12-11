-- Safe rollback: stop new uploads, retain private data and restrictive storage policies.
update public.finjan_contact_config set config=jsonb_set(config,'{form}',coalesce(config->'form','{}'::jsonb)||jsonb_build_object('attachments',coalesce(config #> '{form,attachments}','{}'::jsonb)||jsonb_build_object('enabled',false)),true) where id=1;
