-- Run after V7.6. Separate editorial authorization; no automatic grants.
begin;
create table if not exists public.finjan_contact_editors(user_id uuid primary key references auth.users(id) on delete cascade, enabled boolean not null default true);
create table if not exists public.finjan_contact_config_history(id bigint generated always as identity primary key, actor uuid not null, previous_config jsonb not null, new_config jsonb not null, created_at timestamptz not null default now());
alter table public.finjan_contact_editors enable row level security;
alter table public.finjan_contact_config_history enable row level security;
revoke all on public.finjan_contact_editors,public.finjan_contact_config_history from public,anon,authenticated;
create or replace function public.finjan_contact_editor_check() returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.finjan_contact_editors where user_id=auth.uid() and enabled) $$;
create or replace function public.finjan_contact_publish(p_config jsonb,p_expected jsonb) returns jsonb language plpgsql security definer set search_path='' as $$
declare old jsonb; k text; item jsonb; ids text[]:=array[]::text[]; attachment_enabled jsonb;
begin
 if not public.finjan_contact_editor_check() then raise exception 'Access denied' using errcode='42501'; end if;
 if jsonb_typeof(p_config) is distinct from 'object' or octet_length(p_config::text)>200000 then raise exception 'Invalid configuration'; end if;
 foreach k in array array['visual','hero','hub','partners','story','form'] loop if jsonb_typeof(p_config->k) is distinct from 'object' then raise exception 'Invalid section: %',k; end if; end loop;
 foreach k in array array['order','hidden','types','faq','resources'] loop if jsonb_typeof(p_config->k) is distinct from 'array' then raise exception 'Invalid list: %',k; end if; end loop;
 if not (p_config->'order' ? 'direct') or (p_config->'hidden' ? 'direct') then raise exception 'Contact form must remain accessible'; end if;
 if coalesce(p_config#>>'{form,max}','') !~ '^[0-9]{1,4}$' or (p_config#>>'{form,max}')::int not between 100 and 3000 then raise exception 'Invalid message limit'; end if;
 if jsonb_array_length(p_config->'types') not between 1 and 40 then raise exception 'Invalid message types'; end if;
 for item in select value from jsonb_array_elements(p_config->'types') loop
  if jsonb_typeof(item) is distinct from 'array' or coalesce(item->>0,'') !~ '^[a-z][a-z0-9_-]{0,39}$' or coalesce(length(btrim(item->>1)),0) not between 1 and 120 or coalesce(length(btrim(item->>2)),0) not between 1 and 120 or item->>0=any(ids) then raise exception 'Invalid or duplicate message type'; end if;
  if item->>0=any(array['general','media','partnership','advertising','story']) and item->3='false'::jsonb then raise exception 'Required routing type disabled'; end if;
  ids:=array_append(ids,item->>0);
 end loop;
 if not (array['general','media','partnership','advertising','story'] <@ ids) then raise exception 'Required routing types missing'; end if;
 select config into old from public.finjan_contact_config where id=1 for update;
 if not found or old is distinct from p_expected then raise exception 'Configuration changed; reload before publishing' using errcode='40001'; end if;
 -- The editor may tune limits, never enable quarantined uploads.
 attachment_enabled:=coalesce(old#>'{form,attachments,enabled}','false'::jsonb);
 if jsonb_typeof(p_config#>'{form,attachments}') is distinct from 'object' then p_config:=jsonb_set(p_config,'{form,attachments}','{}'::jsonb,true); end if;
 p_config:=jsonb_set(p_config,'{form,attachments,enabled}',attachment_enabled,true);
 update public.finjan_contact_config set config=p_config where id=1;
 insert into public.finjan_contact_config_history(actor,previous_config,new_config) values(auth.uid(),old,p_config);
 return p_config;
end $$;
revoke all on function public.finjan_contact_editor_check(),public.finjan_contact_publish(jsonb,jsonb) from public,anon,authenticated;
grant execute on function public.finjan_contact_editor_check(),public.finjan_contact_publish(jsonb,jsonb) to authenticated;
commit;
