-- Execute the entire file in a new SQL Editor query. Requires existing studio permissions.
begin;
do $preflight$ begin
 if to_regprocedure('public.finjan_studio_guard()') is null then raise exception 'Editorial studio foundation required'; end if;
end $preflight$;
create table if not exists public.finjan_beyond_state_v990 (
 id boolean primary key default true check(id), revision bigint not null default 0,
 published_revision bigint not null default 0, draft jsonb, published jsonb, updated_at timestamptz not null default now()
);
insert into public.finjan_beyond_state_v990(id) values(true) on conflict do nothing;
create table if not exists public.finjan_beyond_versions_v990 (
 id bigint generated always as identity primary key, revision bigint not null, snapshot jsonb not null, created_at timestamptz not null default now()
);
alter table public.finjan_beyond_state_v990 enable row level security;
alter table public.finjan_beyond_versions_v990 enable row level security;
revoke all on public.finjan_beyond_state_v990,public.finjan_beyond_versions_v990 from public,anon,authenticated;
create or replace function public.finjan_beyond_validate_node_v990(v jsonb,s jsonb,p text) returns void
language plpgsql immutable set search_path=pg_catalog,public as $node$
declare typ text:=s->>'type'; k text; rule jsonb; item jsonb; x text; n numeric;
begin
 if v is null then raise exception 'Missing field: %',p; end if;
 if typ='object' then
  if jsonb_typeof(v)<>'object' then raise exception 'Invalid object: %',p; end if;
  if (select count(*) from jsonb_object_keys(v))<>(select count(*) from jsonb_object_keys(s->'fields')) then raise exception 'Invalid fields: %',p; end if;
  for k,rule in select key,value from jsonb_each(s->'fields') loop perform public.finjan_beyond_validate_node_v990(v->k,rule,p||'.'||k); end loop;
 elsif typ='array' then
  if jsonb_typeof(v)<>'array' then raise exception 'Invalid array: %',p; end if;
  if jsonb_array_length(v)>(s->>'max')::int then raise exception 'Too many items: %',p; end if;
  for item in select value from jsonb_array_elements(v) loop perform public.finjan_beyond_validate_node_v990(item,s->'items',p||'[]'); end loop;
 elsif typ='boolean' then
  if jsonb_typeof(v)<>'boolean' then raise exception 'Invalid checkbox: %',p; end if;
 elsif typ='number' then
  if jsonb_typeof(v)<>'number' then raise exception 'Invalid number: %',p; end if;
  n:=(v#>>'{}')::numeric;
  if n<(s->>'min')::numeric or n>(s->>'max')::numeric then raise exception 'Number out of range: %',p; end if;
 else
  if jsonb_typeof(v)<>'string' then raise exception 'Invalid text: %',p; end if;
  x:=v#>>'{}';
  if typ='string' and length(x)>(s->>'max')::int then raise exception 'Text too long: %',p; end if;
  if typ='choice' and not (s->'values' ? x) then raise exception 'Invalid option: %',p; end if;
  if typ='id' and x !~ '^[A-Za-z0-9_-]{1,80}$' then raise exception 'Invalid identifier: %',p; end if;
  if typ='date' and x<>'' and x !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' then raise exception 'Invalid date: %',p; end if;
  if typ='color' and x !~* '^#[0-9a-f]{6}$' then raise exception 'Invalid color: %',p; end if;
  if typ='url' and x<>'' then
   if length(x)>500 or position(chr(92) in x)>0 or x ~ '[[:space:]<>"'']' or not (
    x ~ '^https://[A-Za-z0-9.-]+(:[0-9]{1,5})?([/?#].*)?$'
    or (x ~* '^assets/[A-Za-z0-9_./%-]+\.(png|webp|jpe?g|avif|svg|pdf)$' and position('..' in x)=0)
   ) then raise exception 'Unsafe URL: %',p; end if;
  end if;
 end if;
end;
$node$;
create or replace function public.finjan_beyond_has_text_v990(v jsonb) returns boolean language sql immutable set search_path=pg_catalog as $has$
 select coalesce(length(btrim(v->>'ar')),0)>0 or coalesce(length(btrim(v->>'en')),0)>0
$has$;
create or replace function public.finjan_beyond_validate_v990(v jsonb) returns void
language plpgsql immutable set search_path=pg_catalog,public as $validate$
declare f jsonb; b jsonb; valid_content boolean; typ text;
begin
 if v is null or octet_length(v::text)>4000000 then raise exception 'Catalog exceeds limit'; end if;
 perform public.finjan_beyond_validate_node_v990(v,$schema${"type":"object","fields":{"settings":{"type":"object","fields":{"enabled":{"type":"boolean"},"title":{"type":"object","fields":{"ar":{"type":"string","max":150},"en":{"type":"string","max":150}}},"tagline":{"type":"object","fields":{"ar":{"type":"string","max":250},"en":{"type":"string","max":250}}},"cta":{"type":"object","fields":{"ar":{"type":"string","max":80},"en":{"type":"string","max":80}}},"layout":{"type":"choice","values":["A","B","C"]},"selection":{"type":"choice","values":["A","B","C","D"]},"featuredId":{"type":"string","max":80},"ids":{"type":"array","items":{"type":"id"},"max":3},"background":{"type":"boolean"},"blur":{"type":"number","min":0,"max":70},"darkness":{"type":"number","min":0,"max":1},"gap":{"type":"number","min":8,"max":60},"padding":{"type":"number","min":16,"max":100},"mainWidth":{"type":"number","min":35,"max":70},"titleSize":{"type":"number","min":24,"max":64},"mobileTitle":{"type":"number","min":20,"max":45},"subtitleSize":{"type":"number","min":12,"max":26},"bronze":{"type":"color"},"ivory":{"type":"color"},"text":{"type":"color"},"showStatus":{"type":"boolean"},"showDate":{"type":"boolean"},"showSecondaryDescription":{"type":"boolean"},"mobile":{"type":"choice","values":["A","B"]},"mobileColumns":{"type":"number","min":1,"max":2}}},"files":{"type":"array","items":{"type":"object","fields":{"id":{"type":"id"},"status":{"type":"choice","values":["draft","published","archived"]},"title":{"type":"object","fields":{"ar":{"type":"string","max":250},"en":{"type":"string","max":250}}},"description":{"type":"object","fields":{"ar":{"type":"string","max":2000},"en":{"type":"string","max":2000}}},"classification":{"type":"object","fields":{"ar":{"type":"string","max":120},"en":{"type":"string","max":120}}},"cover":{"type":"url"},"publicationDate":{"type":"date"},"editorialStatus":{"type":"object","fields":{"ar":{"type":"string","max":200},"en":{"type":"string","max":200}}},"blocks":{"type":"array","items":{"type":"object","fields":{"id":{"type":"id"},"type":{"type":"choice","values":["paragraph","question","methodology","fact","claim","inference","open-question","reply","quote","image","gallery","document","sources","timeline","chart","comparison","conclusion"]},"title":{"type":"object","fields":{"ar":{"type":"string","max":250},"en":{"type":"string","max":250}}},"text":{"type":"object","fields":{"ar":{"type":"string","max":20000},"en":{"type":"string","max":20000}}},"src":{"type":"url"},"url":{"type":"url"},"alt":{"type":"object","fields":{"ar":{"type":"string","max":350},"en":{"type":"string","max":350}}},"items":{"type":"array","items":{"type":"object","fields":{"title":{"type":"object","fields":{"ar":{"type":"string","max":300},"en":{"type":"string","max":300}}},"text":{"type":"object","fields":{"ar":{"type":"string","max":12000},"en":{"type":"string","max":12000}}},"src":{"type":"url"},"url":{"type":"url"},"date":{"type":"date"},"value":{"type":"number","min":-1000000000000,"max":1000000000000}}},"max":40}}},"max":80}}},"max":200}}}$schema$::jsonb,'catalog');
 if (select count(distinct x->>'id') from jsonb_array_elements(v->'files') x)<>jsonb_array_length(v->'files') then raise exception 'Duplicate file ID'; end if;
 if (select count(distinct x) from jsonb_array_elements_text(v->'settings'->'ids') x)<>jsonb_array_length(v->'settings'->'ids') then raise exception 'Duplicate featured selection'; end if;
 for f in select value from jsonb_array_elements(v->'files') loop
  if (select count(distinct x->>'id') from jsonb_array_elements(f->'blocks') x)<>jsonb_array_length(f->'blocks') then raise exception 'Duplicate block ID'; end if;
  if f->>'status'='published' then
   valid_content:=false;
   for b in select value from jsonb_array_elements(f->'blocks') loop
    typ:=b->>'type';
    valid_content:=valid_content or case
     when typ='image' then b->>'src'<>''
     when typ='document' then b->>'url'<>''
     when typ='gallery' then exists(select 1 from jsonb_array_elements(b->'items') x where x->>'src'<>'')
     when typ='sources' then exists(select 1 from jsonb_array_elements(b->'items') x where x->>'url'<>'')
     when typ='chart' then exists(select 1 from jsonb_array_elements(b->'items') x where public.finjan_beyond_has_text_v990(x->'title'))
     when typ in ('timeline','comparison','conclusion') then exists(select 1 from jsonb_array_elements(b->'items') x where public.finjan_beyond_has_text_v990(x->'title') or public.finjan_beyond_has_text_v990(x->'text') or x->>'src'<>'' or x->>'url'<>'')
     else public.finjan_beyond_has_text_v990(b->'text') end;
   end loop;
   if not public.finjan_beyond_has_text_v990(f->'title') or not valid_content then raise exception 'Published file needs title and content: %',f->>'id'; end if;
  end if;
 end loop;
end;
$validate$;
create or replace function public.finjan_beyond_read() returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $read$
declare s public.finjan_beyond_state_v990; begin perform public.finjan_studio_guard(); select * into strict s from public.finjan_beyond_state_v990 where id; return to_jsonb(s); end;
$read$;
create or replace function public.finjan_beyond_save(p_data jsonb,p_revision bigint) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $save$
declare s public.finjan_beyond_state_v990; begin perform public.finjan_studio_guard();perform public.finjan_beyond_validate_v990(p_data);select * into strict s from public.finjan_beyond_state_v990 where id for update;
 if s.revision is distinct from p_revision then raise exception 'Revision conflict: reload before continuing'; end if;
 if s.draft is distinct from p_data then update public.finjan_beyond_state_v990 set draft=p_data,revision=revision+1,updated_at=now() where id returning * into s; end if; return to_jsonb(s); end;
$save$;
create or replace function public.finjan_beyond_publish(p_revision bigint) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $publish$
declare s public.finjan_beyond_state_v990; begin perform public.finjan_studio_guard();select * into strict s from public.finjan_beyond_state_v990 where id for update;
 if s.revision is distinct from p_revision then raise exception 'Revision conflict'; end if;perform public.finjan_beyond_validate_v990(s.draft);
 if s.published is distinct from s.draft then
  if s.published is not null then insert into public.finjan_beyond_versions_v990(revision,snapshot) values(s.published_revision,s.published);end if;
  update public.finjan_beyond_state_v990 set published=draft,published_revision=revision,updated_at=now() where id returning * into s;
 end if;return to_jsonb(s);end;
$publish$;
create or replace function public.finjan_beyond_public() returns jsonb language sql stable security definer set search_path=pg_catalog,public as $public$
 select case when published is null then null else jsonb_build_object('settings',published->'settings','files',(select coalesce(jsonb_agg(x order by ord),'[]'::jsonb) from jsonb_array_elements(published->'files') with ordinality a(x,ord) where x->>'status'='published')) end from public.finjan_beyond_state_v990 where id
$public$;
create or replace function public.finjan_beyond_history() returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $history$
begin perform public.finjan_studio_guard();return (select coalesce(jsonb_agg(to_jsonb(v) order by v.id desc),'[]'::jsonb) from (select id,revision,created_at from public.finjan_beyond_versions_v990 order by id desc limit 50)v);end;
$history$;
create or replace function public.finjan_beyond_restore(p_id bigint,p_revision bigint) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $restore$
declare s public.finjan_beyond_state_v990;v jsonb;begin perform public.finjan_studio_guard();select * into strict s from public.finjan_beyond_state_v990 where id for update;if s.revision is distinct from p_revision then raise exception 'Revision conflict';end if;select snapshot into strict v from public.finjan_beyond_versions_v990 where id=p_id;update public.finjan_beyond_state_v990 set draft=v,revision=revision+1,updated_at=now() where id returning * into s;return to_jsonb(s);end;
$restore$;
revoke all on function public.finjan_beyond_validate_node_v990(jsonb,jsonb,text),public.finjan_beyond_has_text_v990(jsonb),public.finjan_beyond_validate_v990(jsonb),public.finjan_beyond_read(),public.finjan_beyond_save(jsonb,bigint),public.finjan_beyond_publish(bigint),public.finjan_beyond_public(),public.finjan_beyond_history(),public.finjan_beyond_restore(bigint,bigint) from public,anon,authenticated;
grant execute on function public.finjan_beyond_read(),public.finjan_beyond_save(jsonb,bigint),public.finjan_beyond_publish(bigint),public.finjan_beyond_history(),public.finjan_beyond_restore(bigint,bigint) to authenticated;
grant execute on function public.finjan_beyond_public() to anon,authenticated;
notify pgrst,'reload schema';
commit;
select 'V9.9 ready' as result,not has_table_privilege('anon','public.finjan_beyond_state_v990','SELECT') as private_drafts,not has_function_privilege('anon','public.finjan_beyond_save(jsonb,bigint)','EXECUTE') as guest_save_blocked;
