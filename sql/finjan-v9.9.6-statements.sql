-- Execute the entire file in a new SQL Editor query. Requires existing studio permissions.
begin;
do $preflight$ begin
 if to_regprocedure('public.finjan_studio_guard()') is null or to_regprocedure('public.finjan_beyond_validate_node_v990(jsonb,jsonb,text)') is null then raise exception 'Editorial studio foundation required'; end if;
end $preflight$;
create table if not exists public.finjan_statements_state_v996 (
 id boolean primary key default true check(id), revision bigint not null default 0,
 published_revision bigint not null default 0, draft jsonb, published jsonb, updated_at timestamptz not null default now()
);
insert into public.finjan_statements_state_v996(id) values(true) on conflict do nothing;
create table if not exists public.finjan_statements_versions_v996 (
 id bigint generated always as identity primary key, revision bigint not null, snapshot jsonb not null, created_at timestamptz not null default now()
);
alter table public.finjan_statements_state_v996 enable row level security;
alter table public.finjan_statements_versions_v996 enable row level security;
revoke all on public.finjan_statements_state_v996,public.finjan_statements_versions_v996 from public,anon,authenticated;

create or replace function public.finjan_statements_validate_v996(v jsonb) returns void
language plpgsql immutable set search_path=pg_catalog,public as $statements_validate$
declare r jsonb; k text; raw_value text;
begin
 if v is null or octet_length(v::text)>4000000 then raise exception 'Catalog exceeds limit'; end if;
 perform public.finjan_beyond_validate_node_v990(v,$statements_schema${"type":"object","fields":{"settings":{"type":"object","fields":{"enabled":{"type":"boolean"},"layout":{"type":"choice","values":["A","B","C"]},"selection":{"type":"choice","values":["A","B","C","D","E"]},"ids":{"type":"array","items":{"type":"id"},"max":3},"count":{"type":"number","min":1,"max":3},"title":{"type":"object","fields":{"ar":{"type":"string","max":150},"en":{"type":"string","max":150}}},"tagline":{"type":"object","fields":{"ar":{"type":"string","max":250},"en":{"type":"string","max":250}}},"saidLabel":{"type":"object","fields":{"ar":{"type":"string","max":80},"en":{"type":"string","max":80}}},"actualLabel":{"type":"object","fields":{"ar":{"type":"string","max":80},"en":{"type":"string","max":80}}}}},"records":{"type":"array","items":{"type":"object","fields":{"id":{"type":"id"},"status":{"type":"choice","values":["draft","published","archived"]},"type":{"type":"choice","values":["A","B","C"]},"display":{"type":"boolean"},"photo":{"type":"url"},"date":{"type":"date"},"added":{"type":"date"},"reviewed":{"type":"date"},"deadline":{"type":"date"},"completed":{"type":"date"},"target":{"type":"string","max":35},"actual":{"type":"string","max":35},"compatible":{"type":"boolean"},"ratioMeaningful":{"type":"boolean"},"videoUrl":{"type":"url"},"statementSources":{"type":"array","items":{"type":"object","fields":{"title":{"type":"object","fields":{"ar":{"type":"string","max":250},"en":{"type":"string","max":250}}},"url":{"type":"url"}}},"max":30},"resultSources":{"type":"array","items":{"type":"object","fields":{"title":{"type":"object","fields":{"ar":{"type":"string","max":250},"en":{"type":"string","max":250}}},"url":{"type":"url"}}},"max":30},"history":{"type":"array","items":{"type":"object","fields":{"date":{"type":"date"},"text":{"type":"object","fields":{"ar":{"type":"string","max":2000},"en":{"type":"string","max":2000}}}}},"max":60},"person":{"type":"object","fields":{"ar":{"type":"string","max":250},"en":{"type":"string","max":250}}},"position":{"type":"object","fields":{"ar":{"type":"string","max":250},"en":{"type":"string","max":250}}},"institution":{"type":"object","fields":{"ar":{"type":"string","max":250},"en":{"type":"string","max":250}}},"title":{"type":"object","fields":{"ar":{"type":"string","max":250},"en":{"type":"string","max":250}}},"statement":{"type":"object","fields":{"ar":{"type":"string","max":10000},"en":{"type":"string","max":10000}}},"unit":{"type":"object","fields":{"ar":{"type":"string","max":250},"en":{"type":"string","max":250}}},"assessment":{"type":"object","fields":{"ar":{"type":"string","max":250},"en":{"type":"string","max":250}}},"context":{"type":"object","fields":{"ar":{"type":"string","max":10000},"en":{"type":"string","max":10000}}},"result":{"type":"object","fields":{"ar":{"type":"string","max":10000},"en":{"type":"string","max":10000}}},"reason":{"type":"object","fields":{"ar":{"type":"string","max":10000},"en":{"type":"string","max":10000}}},"reply":{"type":"object","fields":{"ar":{"type":"string","max":10000},"en":{"type":"string","max":10000}}},"limits":{"type":"object","fields":{"ar":{"type":"string","max":10000},"en":{"type":"string","max":10000}}}}},"max":200}}}$statements_schema$::jsonb,'catalog');
 if (select count(distinct x->>'id') from jsonb_array_elements(v->'records') x)<>jsonb_array_length(v->'records') then raise exception 'Duplicate statement ID'; end if;
 if (select count(distinct x) from jsonb_array_elements_text(v->'settings'->'ids') x)<>jsonb_array_length(v->'settings'->'ids') then raise exception 'Duplicate selection'; end if;
 if (v->'settings'->>'count')::numeric<>trunc((v->'settings'->>'count')::numeric) then raise exception 'Invalid count'; end if;
 for r in select value from jsonb_array_elements(v->'records') loop
  foreach k in array array['target','actual'] loop
   raw_value:=r->>k;
   if raw_value<>'' then
    if raw_value !~ '^-?[0-9]+(\.[0-9]+)?$' then raise exception 'Invalid numerical value'; end if;
    if abs(raw_value::numeric)>1000000000000000 then raise exception 'Number out of range'; end if;
   end if;
  end loop;
  if r->>'status'='published' then
   if not public.finjan_beyond_has_text_v990(r->'title') or not public.finjan_beyond_has_text_v990(r->'person') or not public.finjan_beyond_has_text_v990(r->'statement') or r->>'date'='' or not exists(select 1 from jsonb_array_elements(r->'statementSources') q where q->>'url'<>'') then raise exception 'Title, speaker, quote, date and source required'; end if;
   if r->>'type'='A' and (r->>'compatible')::boolean and (r->>'target'='' or r->>'actual'='' or not public.finjan_beyond_has_text_v990(r->'unit') or not exists(select 1 from jsonb_array_elements(r->'resultSources') q where q->>'url'<>'') ) then raise exception 'Comparable values need unit and result source'; end if;
  end if;
 end loop;
end;
$statements_validate$;
create or replace function public.finjan_statements_read() returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $read$
declare s public.finjan_statements_state_v996; begin perform public.finjan_studio_guard(); select * into strict s from public.finjan_statements_state_v996 where id; return to_jsonb(s); end;
$read$;
create or replace function public.finjan_statements_save(p_data jsonb,p_revision bigint) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $save$
declare s public.finjan_statements_state_v996; begin perform public.finjan_studio_guard();perform public.finjan_statements_validate_v996(p_data);select * into strict s from public.finjan_statements_state_v996 where id for update;
 if s.revision is distinct from p_revision then raise exception 'Revision conflict: reload before continuing'; end if;
 if s.draft is distinct from p_data then update public.finjan_statements_state_v996 set draft=p_data,revision=revision+1,updated_at=now() where id returning * into s; end if; return to_jsonb(s); end;
$save$;
create or replace function public.finjan_statements_publish(p_revision bigint) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $publish$
declare s public.finjan_statements_state_v996; begin perform public.finjan_studio_guard();select * into strict s from public.finjan_statements_state_v996 where id for update;
 if s.revision is distinct from p_revision then raise exception 'Revision conflict'; end if;perform public.finjan_statements_validate_v996(s.draft);
 if s.published is distinct from s.draft then
  if s.published is not null then insert into public.finjan_statements_versions_v996(revision,snapshot) values(s.published_revision,s.published);end if;
  update public.finjan_statements_state_v996 set published=draft,published_revision=revision,updated_at=now() where id returning * into s;
 end if;return to_jsonb(s);end;
$publish$;
create or replace function public.finjan_statements_public() returns jsonb language sql stable security definer set search_path=pg_catalog,public as $public$
 select case when published is null then null else jsonb_build_object('settings',published->'settings','records',(select coalesce(jsonb_agg(x order by ord),'[]'::jsonb) from jsonb_array_elements(published->'records') with ordinality a(x,ord) where x->>'status'='published')) end from public.finjan_statements_state_v996 where id
$public$;
create or replace function public.finjan_statements_history() returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $history$
begin perform public.finjan_studio_guard();return (select coalesce(jsonb_agg(to_jsonb(v) order by v.id desc),'[]'::jsonb) from (select id,revision,created_at from public.finjan_statements_versions_v996 order by id desc limit 50)v);end;
$history$;
create or replace function public.finjan_statements_restore(p_id bigint,p_revision bigint) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $restore$
declare s public.finjan_statements_state_v996;v jsonb;begin perform public.finjan_studio_guard();select * into strict s from public.finjan_statements_state_v996 where id for update;if s.revision is distinct from p_revision then raise exception 'Revision conflict';end if;select snapshot into strict v from public.finjan_statements_versions_v996 where id=p_id;update public.finjan_statements_state_v996 set draft=v,revision=revision+1,updated_at=now() where id returning * into s;return to_jsonb(s);end;
$restore$;
revoke all on function public.finjan_statements_validate_v996(jsonb),public.finjan_statements_read(),public.finjan_statements_save(jsonb,bigint),public.finjan_statements_publish(bigint),public.finjan_statements_public(),public.finjan_statements_history(),public.finjan_statements_restore(bigint,bigint) from public,anon,authenticated;
grant execute on function public.finjan_statements_read(),public.finjan_statements_save(jsonb,bigint),public.finjan_statements_publish(bigint),public.finjan_statements_history(),public.finjan_statements_restore(bigint,bigint) to authenticated;
grant execute on function public.finjan_statements_public() to anon,authenticated;
notify pgrst,'reload schema';
commit;
select 'V9.9.6 statements ready' as result,not has_table_privilege('anon','public.finjan_statements_state_v996','SELECT') as private_drafts,not has_function_privilege('anon','public.finjan_statements_save(jsonb,bigint)','EXECUTE') as guest_save_blocked;
