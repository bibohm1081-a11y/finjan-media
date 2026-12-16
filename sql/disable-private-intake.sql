-- Emergency switch: preserves all existing reservations and messages.
update public.finjan_contact_config set config=jsonb_set(config,'{form}',coalesce(config->'form','{}'::jsonb)||jsonb_build_object('attachments',coalesce(config#>'{form,attachments}','{}'::jsonb)||jsonb_build_object('enabled',false)),true) where id=1;
