-- Execute the entire file in a new SQL Editor query. Requires existing studio permissions.
begin;
do $preflight$ begin
 if to_regprocedure('public.finjan_studio_guard()') is null or to_regprocedure('public.finjan_beyond_validate_node_v990(jsonb,jsonb,text)') is null then raise exception 'Editorial studio foundation required'; end if;
end $preflight$;
create table if not exists public.finjan_live_state_v997 (
 id boolean primary key default true check(id), revision bigint not null default 0,
 published_revision bigint not null default 0, draft jsonb, published jsonb, updated_at timestamptz not null default now()
);
insert into public.finjan_live_state_v997(id) values(true) on conflict do nothing;
create table if not exists public.finjan_live_versions_v997 (
 id bigint generated always as identity primary key, revision bigint not null, snapshot jsonb not null, created_at timestamptz not null default now()
);
alter table public.finjan_live_state_v997 enable row level security;
alter table public.finjan_live_versions_v997 enable row level security;
revoke all on public.finjan_live_state_v997,public.finjan_live_versions_v997 from public,anon,authenticated;


create or replace function public.finjan_live_validate_v997(v jsonb) returns void
language plpgsql immutable set search_path=pg_catalog,public as $live_validate$
declare p jsonb; k text; raw_value text; host text; pattern text;
begin
 if v is null or octet_length(v::text)>200000 then raise exception 'Live configuration exceeds limit'; end if;
 perform public.finjan_beyond_validate_node_v990(v,$live_schema${"type":"object","fields":{"state":{"type":"choice","values":["normal","scheduled","live","replay"]},"title":{"type":"object","fields":{"ar":{"type":"string","max":250},"en":{"type":"string","max":250}}},"description":{"type":"object","fields":{"ar":{"type":"string","max":1000},"en":{"type":"string","max":1000}}},"program":{"type":"object","fields":{"ar":{"type":"string","max":150},"en":{"type":"string","max":150}}},"scheduledAt":{"type":"string","max":35},"liveUntil":{"type":"string","max":35},"endedAt":{"type":"string","max":35},"replayMinutes":{"type":"number","min":0,"max":10080},"countdown":{"type":"boolean"},"countdownHours":{"type":"number","min":1,"max":168},"banner":{"type":"boolean"},"hero":{"type":"boolean"},"creation":{"type":"choice","values":["A","B","C"]},"cycle":{"type":"choice","values":["A","B","C"]},"holdSeconds":{"type":"number","min":0,"max":180},"video":{"type":"string","max":500},"poster":{"type":"string","max":500},"mobileVideo":{"type":"string","max":500},"mobilePoster":{"type":"string","max":500},"replayVideo":{"type":"string","max":500},"replayPoster":{"type":"string","max":500},"logo":{"type":"string","max":500},"primary":{"type":"choice","values":["youtube","facebook","tiktok"]},"platforms":{"type":"array","items":{"type":"object","fields":{"id":{"type":"choice","values":["youtube","facebook","tiktok"]},"name":{"type":"string","max":30},"enabled":{"type":"boolean"},"live":{"type":"url"},"replay":{"type":"url"}}},"max":3},"style":{"type":"object","fields":{"copper":{"type":"color"},"blue":{"type":"color"},"title":{"type":"color"},"height":{"type":"number","min":280,"max":1000},"mobileHeight":{"type":"number","min":280,"max":800},"bannerHeight":{"type":"number","min":44,"max":160},"titleSize":{"type":"number","min":24,"max":100},"mobileTitleSize":{"type":"number","min":20,"max":64},"overlay":{"type":"number","min":0.35,"max":0.95},"align":{"type":"choice","values":["start","end","center"]},"pulse":{"type":"boolean"}}},"idleTitle":{"type":"object","fields":{"ar":{"type":"string","max":150},"en":{"type":"string","max":150}}},"idleStatus":{"type":"object","fields":{"ar":{"type":"string","max":250},"en":{"type":"string","max":250}}},"idleDescription":{"type":"object","fields":{"ar":{"type":"string","max":500},"en":{"type":"string","max":500}}},"idlePoster":{"type":"string","max":500},"idleButton":{"type":"object","fields":{"ar":{"type":"string","max":100},"en":{"type":"string","max":100}}},"idleLink":{"type":"choice","values":["videos.html","index.html","contact.html"]}}}$live_schema$::jsonb,'live');
 if jsonb_array_length(v->'platforms')<>3 or (select count(distinct item->>'id') from jsonb_array_elements(v->'platforms') as t(item))<>3 then raise exception 'Invalid platform list'; end if;
 for p in select value from jsonb_array_elements(v->'platforms') loop
   pattern:=case p->>'id' when 'youtube' then '^([a-z0-9-]+\.)*(youtube\.com|youtu\.be)$' when 'facebook' then '^([a-z0-9-]+\.)*(facebook\.com|fb\.com)$' else '^([a-z0-9-]+\.)*tiktok\.com$' end;
   foreach k in array array['live','replay'] loop
    raw_value:=p->>k;
    if raw_value<>'' then
      host:=lower(substring(raw_value from '^https://([A-Za-z0-9.-]+)'));
      if host is null or host !~ pattern or raw_value !~ '^https://[A-Za-z0-9.-]+(:[0-9]{1,5})?([/?#].*)?$' then raise exception 'Invalid platform URL'; end if;
    end if;
   end loop;
 end loop;
 foreach k in array array['video','poster','mobileVideo','mobilePoster','replayVideo','replayPoster','logo','idlePoster'] loop
  raw_value:=v->>k;
  if raw_value<>'' then
   if position(chr(92) in raw_value)>0 or raw_value ~ '[[:space:]<>"'']' or not (raw_value ~ '^https://[A-Za-z0-9.-]+(:[0-9]{1,5})?([/?#].*)?$' or (raw_value ~* '^assets/[A-Za-z0-9_./%-]+\.(png|webp|jpe?g|avif|svg|mp4|webm)$' and position('..' in raw_value)=0)) then raise exception 'Unsafe media URL'; end if;
  end if;
 end loop;
 foreach k in array array['scheduledAt','liveUntil','endedAt'] loop
   raw_value:=v->>k;
   if raw_value<>'' then
    if raw_value !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(\.[0-9]{3})?Z$' then raise exception 'Invalid UTC date'; end if;
    perform raw_value::timestamptz;
   end if;
 end loop;
end;
$live_validate$;
create or replace function public.finjan_live_ready_v997(v jsonb) returns void
language plpgsql stable set search_path=pg_catalog,public as $live_ready$
declare status text:=v->>'state'; ts timestamptz;
begin
 perform public.finjan_live_validate_v997(v);
 if status='normal' then return; end if;
 if not public.finjan_beyond_has_text_v990(v->'title') then raise exception 'Episode title required'; end if;
 if status='scheduled' and (nullif(v->>'scheduledAt','')::timestamptz is null or nullif(v->>'scheduledAt','')::timestamptz<=now()) then raise exception 'Future schedule required'; end if;
 if status='live' and (nullif(v->>'liveUntil','')::timestamptz is null or nullif(v->>'liveUntil','')::timestamptz<=now() or not exists(select 1 from jsonb_array_elements(v->'platforms') q where (q->>'enabled')::boolean and q->>'live'<>'')) then raise exception 'Future end time and live link required'; end if;
 if status='replay' then
  ts:=nullif(v->>'endedAt','')::timestamptz;
  if ts is null or ts>now() or now()>=ts+make_interval(secs=>(v->>'replayMinutes')::double precision*60) or not exists(select 1 from jsonb_array_elements(v->'platforms') q where (q->>'enabled')::boolean and q->>'replay'<>'') then raise exception 'Valid replay window and replay link required';end if;
 end if;
end;
$live_ready$;
create or replace function public.finjan_live_read() returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $read$
declare s public.finjan_live_state_v997; begin perform public.finjan_studio_guard(); select * into strict s from public.finjan_live_state_v997 where id; return to_jsonb(s); end;
$read$;
create or replace function public.finjan_live_save(p_data jsonb,p_revision bigint) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $save$
declare s public.finjan_live_state_v997; begin perform public.finjan_studio_guard();perform public.finjan_live_validate_v997(p_data);select * into strict s from public.finjan_live_state_v997 where id for update;
 if s.revision is distinct from p_revision then raise exception 'Revision conflict: reload before continuing'; end if;
 if s.draft is distinct from p_data then update public.finjan_live_state_v997 set draft=p_data,revision=revision+1,updated_at=now() where id returning * into s; end if; return to_jsonb(s); end;
$save$;
create or replace function public.finjan_live_publish(p_revision bigint) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $publish$
declare s public.finjan_live_state_v997; begin perform public.finjan_studio_guard();select * into strict s from public.finjan_live_state_v997 where id for update;
 if s.revision is distinct from p_revision then raise exception 'Revision conflict'; end if;perform public.finjan_live_ready_v997(s.draft);
 if s.published is distinct from s.draft then
  if s.published is not null then insert into public.finjan_live_versions_v997(revision,snapshot) values(s.published_revision,s.published);end if;
  update public.finjan_live_state_v997 set published=draft,published_revision=revision,updated_at=now() where id returning * into s;
 end if;return to_jsonb(s);end;
$publish$;
create or replace function public.finjan_live_public() returns jsonb language sql stable security definer set search_path=pg_catalog,public as $public$
 select published from public.finjan_live_state_v997 where id
$public$;
create or replace function public.finjan_live_history() returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $history$
begin perform public.finjan_studio_guard();return (select coalesce(jsonb_agg(to_jsonb(v) order by v.id desc),'[]'::jsonb) from (select id,revision,created_at from public.finjan_live_versions_v997 order by id desc limit 50)v);end;
$history$;
create or replace function public.finjan_live_restore(p_id bigint,p_revision bigint) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $restore$
declare s public.finjan_live_state_v997;v jsonb;begin perform public.finjan_studio_guard();select * into strict s from public.finjan_live_state_v997 where id for update;if s.revision is distinct from p_revision then raise exception 'Revision conflict';end if;select snapshot into strict v from public.finjan_live_versions_v997 where id=p_id;update public.finjan_live_state_v997 set draft=v,revision=revision+1,updated_at=now() where id returning * into s;return to_jsonb(s);end;
$restore$;
revoke all on function public.finjan_live_validate_v997(jsonb),public.finjan_live_ready_v997(jsonb),public.finjan_live_read(),public.finjan_live_save(jsonb,bigint),public.finjan_live_publish(bigint),public.finjan_live_public(),public.finjan_live_history(),public.finjan_live_restore(bigint,bigint) from public,anon,authenticated;
grant execute on function public.finjan_live_read(),public.finjan_live_save(jsonb,bigint),public.finjan_live_publish(bigint),public.finjan_live_history(),public.finjan_live_restore(bigint,bigint) to authenticated;
grant execute on function public.finjan_live_public() to anon,authenticated;
notify pgrst,'reload schema';
commit;
select 'V9.9.7 live ready' as result,not has_table_privilege('anon','public.finjan_live_state_v997','SELECT') as private_drafts,not has_function_privilege('anon','public.finjan_live_save(jsonb,bigint)','EXECUTE') as guest_save_blocked;
