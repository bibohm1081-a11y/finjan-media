-- Execute the entire file in a new SQL Editor query. Requires existing studio permissions.
begin;
do $preflight$ begin
 if to_regprocedure('public.finjan_studio_guard()') is null or to_regprocedure('public.finjan_beyond_validate_node_v990(jsonb,jsonb,text)') is null then raise exception 'Editorial studio foundation required'; end if;
end $preflight$;
create table if not exists public.finjan_about_state_v998 (
 id boolean primary key default true check(id), revision bigint not null default 0,
 published_revision bigint not null default 0, draft jsonb, published jsonb, updated_at timestamptz not null default now()
);
insert into public.finjan_about_state_v998(id) values(true) on conflict do nothing;
create table if not exists public.finjan_about_versions_v998 (
 id bigint generated always as identity primary key, revision bigint not null, snapshot jsonb not null, created_at timestamptz not null default now()
);
alter table public.finjan_about_state_v998 enable row level security;
alter table public.finjan_about_versions_v998 enable row level security;
revoke all on public.finjan_about_state_v998,public.finjan_about_versions_v998 from public,anon,authenticated;



create or replace function public.finjan_about_validate_v998(v jsonb) returns void
language plpgsql immutable set search_path=pg_catalog,public as $about_validate$
declare ch jsonb;
begin
 if v is null or octet_length(v::text)>400000 then raise exception 'Story exceeds limit'; end if;
 perform public.finjan_beyond_validate_node_v990(v,$about_schema${"type":"object","fields":{"chapters":{"type":"array","items":{"type":"object","fields":{"id":{"type":"choice","values":["s1","s2","s3","s4","s5","s6","s7","s8"]},"enabled":{"type":"boolean"},"nav":{"type":"object","fields":{"ar":{"type":"string","max":60},"en":{"type":"string","max":60}}},"kicker":{"type":"object","fields":{"ar":{"type":"string","max":150},"en":{"type":"string","max":150}}},"headline":{"type":"object","fields":{"ar":{"type":"string","max":200},"en":{"type":"string","max":200}}},"accent":{"type":"object","fields":{"ar":{"type":"string","max":150},"en":{"type":"string","max":150}}},"body1":{"type":"object","fields":{"ar":{"type":"string","max":600},"en":{"type":"string","max":600}}},"body2":{"type":"object","fields":{"ar":{"type":"string","max":600},"en":{"type":"string","max":600}}},"image":{"type":"url"},"alt":{"type":"object","fields":{"ar":{"type":"string","max":200},"en":{"type":"string","max":200}}},"giant":{"type":"object","fields":{"ar":{"type":"string","max":60},"en":{"type":"string","max":60}}},"cue":{"type":"object","fields":{"ar":{"type":"string","max":100},"en":{"type":"string","max":100}}},"duration":{"type":"number","min":0,"max":500},"mobileDuration":{"type":"number","min":0,"max":500},"fit":{"type":"choice","values":["original","cover","contain"]},"theme":{"type":"choice","values":["original","dark","paper"]},"customFocus":{"type":"boolean"},"focusX":{"type":"number","min":0,"max":100},"focusY":{"type":"number","min":0,"max":100}}},"max":8},"roles":{"type":"array","items":{"type":"object","fields":{"ar":{"type":"string","max":160},"en":{"type":"string","max":160}}},"max":9},"stats":{"type":"array","items":{"type":"object","fields":{"value":{"type":"number","min":0,"max":1000000000000},"year":{"type":"boolean"},"label":{"type":"object","fields":{"ar":{"type":"string","max":100},"en":{"type":"string","max":100}}}}},"max":9},"values":{"type":"array","items":{"type":"object","fields":{"title":{"type":"object","fields":{"ar":{"type":"string","max":70},"en":{"type":"string","max":70}}},"text":{"type":"object","fields":{"ar":{"type":"string","max":300},"en":{"type":"string","max":300}}}}},"max":7},"note":{"type":"object","fields":{"ar":{"type":"string","max":250},"en":{"type":"string","max":250}}},"endLabel":{"type":"object","fields":{"ar":{"type":"string","max":100},"en":{"type":"string","max":100}}},"endLink":{"type":"choice","values":["contact.html","index.html","articles.html","videos.html"]},"settings":{"type":"object","fields":{"showNav":{"type":"boolean"},"showControls":{"type":"boolean"},"showProgress":{"type":"boolean"},"reduceMotion":{"type":"boolean"},"autoSpeed":{"type":"number","min":5,"max":35},"customColors":{"type":"boolean"},"accent":{"type":"color"},"paperText":{"type":"color"},"darkText":{"type":"color"},"paperTop":{"type":"color"},"paperBottom":{"type":"color"},"darkTop":{"type":"color"},"darkBottom":{"type":"color"},"grain":{"type":"boolean"}}}}}$about_schema$::jsonb,'about');
 if jsonb_array_length(v->'chapters')<>8 or (select count(distinct x->>'id') from jsonb_array_elements(v->'chapters') x)<>8 or not exists(select 1 from jsonb_array_elements(v->'chapters') x where (x->>'enabled')::boolean) then raise exception 'Eight unique chapters and one visible required'; end if;
 for ch in select value from jsonb_array_elements(v->'chapters') loop
  if ((ch->>'duration')::numeric<>0 and (ch->>'duration')::numeric<120) or ((ch->>'mobileDuration')::numeric<>0 and (ch->>'mobileDuration')::numeric<120) then raise exception 'Duration must be zero or 120–500';end if;
  if (ch->>'enabled')::boolean and not public.finjan_beyond_has_text_v990(ch->'nav') then raise exception 'Chapter navigation title required';end if;
 end loop;
 -- Match the integer-only client fields.
 if exists(select 1 from jsonb_array_elements(v->'chapters') chj cross join lateral jsonb_each(chj) j where jsonb_typeof(j.value)='number' and (j.value#>>'{}')::numeric<>trunc((j.value#>>'{}')::numeric)) or exists(select 1 from jsonb_array_elements(v->'stats') st where (st->>'value')::numeric<>trunc((st->>'value')::numeric)) or (v->'settings'->>'autoSpeed')::numeric<>trunc((v->'settings'->>'autoSpeed')::numeric) then raise exception 'Whole numbers required';end if;
end;
$about_validate$;
create or replace function public.finjan_about_ready_v998(v jsonb) returns void
language plpgsql immutable set search_path=pg_catalog,public as $about_ready$
declare ch jsonb;
begin
 perform public.finjan_about_validate_v998(v);
 for ch in select value from jsonb_array_elements(v->'chapters') loop
  if (ch->>'enabled')::boolean then
   if ch->>'id'='s6' then
    if not exists(select 1 from jsonb_array_elements(v->'values') x where public.finjan_beyond_has_text_v990(x->'title')) then raise exception 'Visible values chapter needs value';end if;
   elsif not public.finjan_beyond_has_text_v990(ch->'headline') then raise exception 'Visible chapter needs headline';end if;
  end if;
 end loop;
end;
$about_ready$;
create or replace function public.finjan_about_read() returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $read$
declare s public.finjan_about_state_v998; begin perform public.finjan_studio_guard(); select * into strict s from public.finjan_about_state_v998 where id; return to_jsonb(s); end;
$read$;
create or replace function public.finjan_about_save(p_data jsonb,p_revision bigint) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $save$
declare s public.finjan_about_state_v998; begin perform public.finjan_studio_guard();perform public.finjan_about_validate_v998(p_data);select * into strict s from public.finjan_about_state_v998 where id for update;
 if s.revision is distinct from p_revision then raise exception 'Revision conflict: reload before continuing'; end if;
 if s.draft is distinct from p_data then update public.finjan_about_state_v998 set draft=p_data,revision=revision+1,updated_at=now() where id returning * into s; end if; return to_jsonb(s); end;
$save$;
create or replace function public.finjan_about_publish(p_revision bigint) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $publish$
declare s public.finjan_about_state_v998; begin perform public.finjan_studio_guard();select * into strict s from public.finjan_about_state_v998 where id for update;
 if s.revision is distinct from p_revision then raise exception 'Revision conflict'; end if;perform public.finjan_about_ready_v998(s.draft);
 if s.published is distinct from s.draft then
  if s.published is not null then insert into public.finjan_about_versions_v998(revision,snapshot) values(s.published_revision,s.published);end if;
  update public.finjan_about_state_v998 set published=draft,published_revision=revision,updated_at=now() where id returning * into s;
 end if;return to_jsonb(s);end;
$publish$;
create or replace function public.finjan_about_public() returns jsonb language sql stable security definer set search_path=pg_catalog,public as $public$
 select published from public.finjan_about_state_v998 where id
$public$;
create or replace function public.finjan_about_history() returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $history$
begin perform public.finjan_studio_guard();return (select coalesce(jsonb_agg(to_jsonb(v) order by v.id desc),'[]'::jsonb) from (select id,revision,created_at from public.finjan_about_versions_v998 order by id desc limit 50)v);end;
$history$;
create or replace function public.finjan_about_restore(p_id bigint,p_revision bigint) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $restore$
declare s public.finjan_about_state_v998;v jsonb;begin perform public.finjan_studio_guard();select * into strict s from public.finjan_about_state_v998 where id for update;if s.revision is distinct from p_revision then raise exception 'Revision conflict';end if;select snapshot into strict v from public.finjan_about_versions_v998 where id=p_id;update public.finjan_about_state_v998 set draft=v,revision=revision+1,updated_at=now() where id returning * into s;return to_jsonb(s);end;
$restore$;
revoke all on function public.finjan_about_validate_v998(jsonb),public.finjan_about_ready_v998(jsonb),public.finjan_about_read(),public.finjan_about_save(jsonb,bigint),public.finjan_about_publish(bigint),public.finjan_about_public(),public.finjan_about_history(),public.finjan_about_restore(bigint,bigint) from public,anon,authenticated;
grant execute on function public.finjan_about_read(),public.finjan_about_save(jsonb,bigint),public.finjan_about_publish(bigint),public.finjan_about_history(),public.finjan_about_restore(bigint,bigint) to authenticated;
grant execute on function public.finjan_about_public() to anon,authenticated;
notify pgrst,'reload schema';
commit;
select 'V9.9.8 about ready' as result,not has_table_privilege('anon','public.finjan_about_state_v998','SELECT') as private_drafts,not has_function_privilege('anon','public.finjan_about_save(jsonb,bigint)','EXECUTE') as guest_save_blocked;
