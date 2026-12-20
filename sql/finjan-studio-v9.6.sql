-- FINJAN V9.6: expand the existing server-side allowlist; no content/table changes.
begin;
do $$ begin
 if to_regprocedure('public.finjan_studio_validate(jsonb)') is null then raise exception 'V9.1 must be installed first'; end if;
end $$;
create or replace function public.finjan_studio_validate(p jsonb) returns void
language plpgsql immutable set search_path=pg_catalog,public as $studio$
declare
 rules constant jsonb := '{"videos_ar":{"type":"text"},"videos_en":{"type":"text"},"articles_ar":{"type":"text"},"articles_en":{"type":"text"},"archive_ar":{"type":"text"},"archive_en":{"type":"text"},"videos_hide":{"type":"bool"},"articles_hide":{"type":"bool"},"archive_hide":{"type":"bool"},"tagline_ar":{"type":"text"},"tagline_en":{"type":"text"},"nav_index_ar":{"type":"text"},"nav_index_en":{"type":"text"},"nav_videos_ar":{"type":"text"},"nav_videos_en":{"type":"text"},"nav_articles_ar":{"type":"text"},"nav_articles_en":{"type":"text"},"nav_beyond_ar":{"type":"text"},"nav_beyond_en":{"type":"text"},"nav_live_ar":{"type":"text"},"nav_live_en":{"type":"text"},"nav_about_ar":{"type":"text"},"nav_about_en":{"type":"text"},"nav_contact_ar":{"type":"text"},"nav_contact_en":{"type":"text"},"header_logo_dark":{"type":"url","logo":true},"header_logo_light":{"type":"url","logo":true},"header_logo_desktop":{"type":"number","min":100,"max":230},"header_nav_desktop":{"type":"order"},"header_tools_desktop":{"type":"toolorder"},"header_logo_tablet":{"type":"number","min":70,"max":170},"header_nav_tablet":{"type":"order"},"header_tools_tablet":{"type":"toolorder"},"header_logo_phone":{"type":"number","min":55,"max":130},"header_nav_phone":{"type":"order"},"header_tools_phone":{"type":"toolorder"},"header_logo_align":{"type":"choice","options":["start","center","end"]},"header_gap":{"type":"number","min":2,"max":32},"header_height":{"type":"number","min":72,"max":130},"header_unsticky":{"type":"bool"},"header_no_motion":{"type":"bool"},"header_solid_scroll":{"type":"bool"},"header_hide_search":{"type":"bool"},"header_hide_language":{"type":"bool"},"header_hide_theme":{"type":"bool"},"header_hide_notifications":{"type":"bool"},"header_color_dark":{"type":"color"},"header_color_light":{"type":"color"},"header_color_border":{"type":"color"},"header_submenus":{"type":"submenus"},"header_link_index":{"type":"url"},"header_link_videos":{"type":"url"},"header_link_articles":{"type":"url"},"header_link_beyond":{"type":"url"},"header_link_live":{"type":"url"},"header_link_about":{"type":"url"},"header_link_contact":{"type":"url"},"breaking_hide":{"type":"bool"},"breaking_items":{"type":"items"},"breaking_label_ar":{"type":"localized"},"breaking_label_en":{"type":"localized"},"breaking_speed":{"type":"number","min":10,"max":120},"breaking_paused":{"type":"bool"},"breaking_background":{"type":"color"},"breaking_foreground":{"type":"color"},"breaking_label_bg":{"type":"color"},"breaking_label_fg":{"type":"color"},"updates_hide":{"type":"bool"},"updates_items":{"type":"items"},"updates_label_ar":{"type":"localized"},"updates_label_en":{"type":"localized"},"updates_speed":{"type":"number","min":10,"max":120},"updates_paused":{"type":"bool"},"updates_background":{"type":"color"},"updates_foreground":{"type":"color"},"updates_label_bg":{"type":"color"},"updates_label_fg":{"type":"color"},"header_ticker_order":{"type":"choice","options":["breaking","updates"]},"home_order":{"type":"homeorder"},"home_live_hide":{"type":"bool"},"home_hero_hide":{"type":"bool"},"home_hero_rows":{"type":"homerows"},"home_video_rows":{"type":"homerows"},"home_archive_rows":{"type":"homerows"},"home_article_rows":{"type":"homerows"},"home_hero_height":{"type":"number","min":350,"max":1100},"home_hero_tablet":{"type":"number","min":300,"max":900},"home_hero_mobile":{"type":"number","min":0,"max":1000},"home_hero_image":{"type":"number","min":35,"max":70},"home_hero_title":{"type":"number","min":32,"max":100},"home_hero_gradient":{"type":"number","min":0,"max":100},"home_hero_transition":{"type":"number","min":0,"max":2000},"home_videos_long":{"type":"number","min":0,"max":4},"home_videos_short":{"type":"number","min":0,"max":2},"home_videos_gap":{"type":"number","min":8,"max":40},"home_videos_radius":{"type":"number","min":0,"max":24},"home_archive_height":{"type":"number","min":200,"max":1000},"home_archive_media":{"type":"number","min":30,"max":75},"home_archive_title":{"type":"number","min":24,"max":80},"home_articles_count":{"type":"number","min":1,"max":12},"home_articles_columns":{"type":"number","min":1,"max":4},"home_articles_gap":{"type":"number","min":8,"max":64},"home_articles_radius":{"type":"number","min":0,"max":24},"home_hero_pause":{"type":"bool"},"home_hero_no_loop":{"type":"bool"},"home_hero_no_video_loop":{"type":"bool"},"home_hero_no_dots":{"type":"bool"},"home_videos_no_preview":{"type":"bool"},"home_videos_no_samples":{"type":"bool"},"home_archive_no_autoplay":{"type":"bool"},"home_archive_no_loop":{"type":"bool"},"home_articles_no_samples":{"type":"bool"},"home_hero_bg":{"type":"color"},"home_hero_ink":{"type":"color"},"home_hero_accent":{"type":"color"},"home_archive_bg":{"type":"color"},"home_videos_accent":{"type":"color"},"home_articles_accent":{"type":"color"},"home_hero_effect":{"type":"choice","options":["zoom-fade","fade","slide-fade","none"]},"home_hero_space":{"type":"number","min":0,"max":100},"home_videos_space":{"type":"number","min":0,"max":100},"home_archive_space":{"type":"number","min":0,"max":100},"home_articles_space":{"type":"number","min":0,"max":100},"home_hero_font":{"type":"choice","options":["inherit","Cairo","Tahoma","Arial","IBM Plex Sans Arabic"]},"home_hero_align":{"type":"choice","options":["start","center","end"]},"home_hero_text_color":{"type":"color"},"home_hero_desc_color":{"type":"color"},"home_hero_desc_size":{"type":"number","min":12,"max":36},"home_hero_no_label":{"type":"bool"},"home_videos_font":{"type":"choice","options":["inherit","Cairo","Tahoma","Arial","IBM Plex Sans Arabic"]},"home_videos_align":{"type":"choice","options":["start","center","end"]},"home_videos_text_color":{"type":"color"},"home_videos_desc_color":{"type":"color"},"home_videos_desc_size":{"type":"number","min":12,"max":36},"home_videos_heading_size":{"type":"number","min":14,"max":48},"home_videos_no_label":{"type":"bool"},"home_archive_font":{"type":"choice","options":["inherit","Cairo","Tahoma","Arial","IBM Plex Sans Arabic"]},"home_archive_align":{"type":"choice","options":["start","center","end"]},"home_archive_text_color":{"type":"color"},"home_archive_desc_color":{"type":"color"},"home_archive_desc_size":{"type":"number","min":12,"max":36},"home_archive_no_label":{"type":"bool"},"home_articles_font":{"type":"choice","options":["inherit","Cairo","Tahoma","Arial","IBM Plex Sans Arabic"]},"home_articles_align":{"type":"choice","options":["start","center","end"]},"home_articles_text_color":{"type":"color"},"home_articles_desc_color":{"type":"color"},"home_articles_desc_size":{"type":"number","min":12,"max":36},"home_articles_heading_size":{"type":"number","min":14,"max":48},"home_articles_no_label":{"type":"bool"},"home_hero_no_samples":{"type":"bool"},"home_archive_no_samples":{"type":"bool"}}'::jsonb;
 nav constant jsonb := '["index","videos","articles","beyond","live","about","contact"]'::jsonb;
 tools constant jsonb := '["search","language","theme","notifications","profile","menu"]'::jsonb;
 k text; v jsonb; r jsonb; rowkey text; kind text; s text; item jsonb; x text; a text; b text; u text; st text; en text;
 url_pattern constant text := $re$^https://[A-Za-z0-9.-]+(:[0-9]{1,5})?([/?#][^[:space:]\\<>"']*)?$$re$;
 local_pattern constant text := $re$^[A-Za-z0-9_-]+\.html([?#][^[:space:]\\<>"']*)?$$re$;
 logo_pattern constant text := $re$^assets/[A-Za-z0-9_./%-]+\.(webp|png|jpe?g|avif|svg)$$re$;
 date_pattern constant text := $re$^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{3}Z$$re$;
begin
 if p is null or jsonb_typeof(p)<>'object' or octet_length(p::text)>65536 then raise exception 'Invalid settings'; end if;
 for k,v in select key,value from jsonb_each(p) loop
  r:=rules->k;kind:=r->>'type';if r is null then raise exception 'Unsupported field: %',k;end if;
  if kind='bool' then
   if jsonb_typeof(v)<>'boolean' then raise exception 'Invalid boolean: %',k;end if;
  elsif kind in ('text','localized','url','color','choice') then
   if jsonb_typeof(v)<>'string' then raise exception 'Invalid string: %',k;end if;
   s:=v#>>'{}';
   if kind in ('text','localized') and (char_length(s)>160 or btrim(s)='') then raise exception 'Invalid text: %',k;end if;
   if kind='color' and s !~ '^#[0-9a-fA-F]{6}$' then raise exception 'Invalid color: %',k;end if;
   if kind='choice' and not ((r->'options') ? s) then raise exception 'Invalid choice: %',k;end if;
   if kind='url' and (char_length(s)>400 or not (s ~ url_pattern or
     (coalesce((r->>'logo')::boolean,false) and s ~* logo_pattern and position('..' in s)=0) or
     (not coalesce((r->>'logo')::boolean,false) and s ~ local_pattern))) then raise exception 'Invalid URL: %',k;end if;
  elsif kind='number' then
   if jsonb_typeof(v)<>'number' or (v#>>'{}') !~ '^[0-9]+$' then raise exception 'Invalid number: %',k;end if;
   if (v#>>'{}')::numeric < (r->>'min')::numeric or (v#>>'{}')::numeric > (r->>'max')::numeric then raise exception 'Out of range: %',k;end if;
  elsif kind in ('order','toolorder') then
   if jsonb_typeof(v)<>'array' then raise exception 'Invalid order: %',k;end if;
   if kind='order' and (jsonb_array_length(v)<>7 or not(v @> nav and nav @> v)) then raise exception 'Invalid navigation order: %',k;end if;
   if kind='toolorder' and (jsonb_array_length(v)<>6 or not(v @> tools and tools @> v)) then raise exception 'Invalid tools order: %',k;end if;
  elsif kind='homeorder' then
   if jsonb_typeof(v)<>'array' then raise exception 'Invalid homepage order';end if;
   if jsonb_array_length(v)<>4 or not(v @> '["hero","videos","archive","articles"]'::jsonb and '["hero","videos","archive","articles"]'::jsonb @> v) then raise exception 'Invalid homepage order';end if;
  elsif kind='homerows' then
   if jsonb_typeof(v)<>'array' then raise exception 'Invalid homepage list';end if;
   if jsonb_array_length(v)>12 then raise exception 'Too many homepage items';end if;
   for item in select value from jsonb_array_elements(v) loop
    if jsonb_typeof(item)<>'object' then raise exception 'Invalid homepage item';end if;
    if not(item ?& array['ref','type','title','titleEn','description','descriptionEn','category','categoryEn','image','video','href','seconds','fit','sample']) or exists(select 1 from jsonb_object_keys(item) j(key) where key not in ('ref','type','title','titleEn','description','descriptionEn','category','categoryEn','image','video','href','seconds','fit','sample')) then raise exception 'Invalid homepage item keys';end if;
    if exists(select 1 from jsonb_each(item) j where jsonb_typeof(j.value)<>'string') then raise exception 'Invalid homepage value';end if;
    if item->>'ref' !~ '^[A-Za-z0-9_-]{0,80}$' or item->>'type' not in ('image','video','short','article') or item->>'fit' not in ('cover','contain') or item->>'sample' not in ('yes','no') or item->>'seconds' !~ '^([1-9]|[1-5][0-9]|60)$' then raise exception 'Invalid homepage properties';end if;
    if btrim(item->>'title')='' and btrim(item->>'titleEn')='' and btrim(item->>'ref')='' then raise exception 'Missing homepage title';end if;
    foreach rowkey in array array['title','titleEn','category','categoryEn','description','descriptionEn'] loop
     if char_length(item->>rowkey)>(case when rowkey in ('description','descriptionEn') then 500 else 160 end) then raise exception 'Homepage text too long';end if;
    end loop;
    u:=item->>'image';if char_length(u)>400 or (u<>'' and not(u ~ url_pattern or (u ~* logo_pattern and position('..' in u)=0))) then raise exception 'Invalid homepage image';end if;
    u:=item->>'href';if char_length(u)>400 or (u<>'' and not(u ~ url_pattern or u ~ local_pattern)) then raise exception 'Invalid homepage link';end if;
    u:=item->>'video';if char_length(u)>400 or (u<>'' and not((u ~ url_pattern and u ~* $re$\.(mp4|webm)([?#]|$)$re$) or (u ~* $re$^assets/[A-Za-z0-9_./%-]+\.(mp4|webm)$$re$ and position('..' in u)=0))) then raise exception 'Invalid homepage video';end if;
   end loop;
  elsif kind in ('items','submenus') then
   if jsonb_typeof(v)<>'array' then raise exception 'Invalid list: %',k;end if;
   if jsonb_array_length(v)>12 then raise exception 'Too many items: %',k;end if;
   for item in select value from jsonb_array_elements(v) loop
    if jsonb_typeof(item)<>'object' then raise exception 'Invalid item: %',k;end if;
    if kind='items' then
      if not(item ?& array['ar','en','url','start','end']) or exists (select 1 from jsonb_object_keys(item) as j(key) where key not in ('ar','en','url','start','end')) then raise exception 'Invalid ticker item keys';end if;
    else
      if not(item ?& array['parent','ar','en','url']) or exists (select 1 from jsonb_object_keys(item) as j(key) where key not in ('parent','ar','en','url')) then raise exception 'Invalid submenu item keys';end if;
    end if;
    if exists(select 1 from jsonb_each(item) j where jsonb_typeof(j.value)<>'string') then raise exception 'Invalid item values';end if;
    a:=item->>'ar';b:=item->>'en';u:=item->>'url';
    if (btrim(a)='' and btrim(b)='') or char_length(a)>160 or char_length(b)>160 then raise exception 'Invalid list text';end if;
    if char_length(u)>400 or (u<>'' and not(u ~ url_pattern or u ~ local_pattern)) then raise exception 'Invalid list URL';end if;
    if kind='submenus' then
     if u='' or not(nav ? (item->>'parent')) then raise exception 'Invalid submenu';end if;
    else
     st:=item->>'start';en:=item->>'end';
     if (st<>'' and st !~ date_pattern) or (en<>'' and en !~ date_pattern) then raise exception 'Invalid ticker date';end if;
     if st<>'' then perform st::timestamptz;end if;
     if en<>'' then perform en::timestamptz;end if;
     if st<>'' and en<>'' and st::timestamptz>=en::timestamptz then raise exception 'Invalid ticker schedule';end if;
    end if;
   end loop;
  else raise exception 'Unsupported field type';
  end if;
 end loop;
end $studio$;
-- Transactional validation smoke tests: abort migration on an incorrect rule.
do $check$
begin
 perform public.finjan_studio_validate('{"home_order":["articles","hero","archive","videos"],"home_hero_rows":[{"ref":"","type":"video","title":"Test","titleEn":"","description":"","descriptionEn":"","category":"","categoryEn":"","image":"https://example.com/a.png","video":"https://example.com/a.mp4","href":"https://youtu.be/abc","seconds":"5","fit":"cover","sample":"no"}]}'::jsonb);
 begin
   perform public.finjan_studio_validate('{"home_order":["hero","hero","archive","videos"]}'::jsonb);
   raise exception 'Invalid homepage order accepted' using errcode='XX000';
 exception when raise_exception then null; end;
 perform public.finjan_studio_validate('{"videos_ar":"عنوان","header_logo_dark":"assets/images/logo-dark.webp","header_link_contact":"contact.html","header_gap":14,"header_color_dark":"#112233","header_nav_desktop":["index","videos","articles","beyond","live","about","contact"],"header_tools_phone":["search","language","theme","notifications","profile","menu"],"breaking_items":[{"ar":"تجربة","en":"Test","url":"https://example.com/a","start":"2026-12-20T10:00:00.000Z","end":"2026-12-20T12:00:00.000Z"}],"header_submenus":[{"parent":"articles","ar":"تحقيق","en":"","url":"beyond.html"}]}'::jsonb);
 begin
   perform public.finjan_studio_validate('{"header_link_contact":"javascript:alert(1)"}'::jsonb);
   raise exception 'Unsafe URL was accepted' using errcode='XX000';
 exception when raise_exception then null; end;
 begin
   perform public.finjan_studio_validate('{"header_gap":999}'::jsonb);
   raise exception 'Invalid size was accepted' using errcode='XX000';
 exception when raise_exception then null; end;
end $check$;
revoke execute on function public.finjan_studio_validate(jsonb) from public,anon,authenticated;

-- V9.6 video catalog: independent revisioned store, public records only.

do $$ begin
 if to_regprocedure('public.finjan_studio_guard()') is null then raise exception 'Install editorial foundation first'; end if;
end $$;
create table if not exists public.finjan_video_catalog_state(
 id boolean primary key default true check(id),draft jsonb,published jsonb,
 revision bigint not null default 0,published_revision bigint not null default 0,updated_at timestamptz not null default now()
);
insert into public.finjan_video_catalog_state(id) values(true) on conflict do nothing;
create table if not exists public.finjan_video_catalog_versions(
 id bigint generated always as identity primary key,revision bigint not null,actor uuid not null,
 snapshot jsonb,created_at timestamptz not null default now()
);
alter table public.finjan_video_catalog_state enable row level security;
alter table public.finjan_video_catalog_versions enable row level security;
revoke all on public.finjan_video_catalog_state,public.finjan_video_catalog_versions from public,anon,authenticated;

create or replace function public.finjan_video_catalog_validate(p jsonb) returns void
language plpgsql immutable set search_path=pg_catalog,public as $fn$
declare r jsonb;g jsonb;s jsonb;v jsonb;k text;x text; ref text; keys text[];n integer;
 record_keys constant text[]:=array['id','type','status','title','titleEn','description','descriptionEn','category','categoryEn','image','watch','preview','date','duration','parentId','keywords','seoTitle','seoDescription','source','font','titleColor','descriptionColor','titleSize','align','home','standalone','shorts','playlist'];
 group_keys constant text[]:=array['id','status','model','originalId','title','titleEn','description','descriptionEn','image','videoIds','chapters'];
 setting_keys constant text[]:=array['showSamples','showCategory','showDuration','showDescription','showEditorChoice','showHeroLabel','showHeroTitle','showHeroTagline','heroEnabled','heroAutoplay','heroLoop','heroMobile','standaloneEnabled','playlistsEnabled','shortsEnabled','heroVideo','heroPoster','heroTitle','heroTitleEn','heroTagline','heroTaglineEn','heroLabel','heroLabelEn','heroCTA','heroCTAEn','font','titleColor','descriptionColor','accent','titleSize','descriptionSize','align','gap','heroHeight','heroWidth','standaloneCount','standaloneStep','standaloneColumns','playlistsCount','playlistsStep','playlistsColumns','shortsCount','shortsStep','shortsColumns','order','standaloneMode','playlistsMode','shortsMode','standaloneIds','playlistsIds','shortsIds'];
 urlpat constant text:=$re$^https://[A-Za-z0-9.-]+(:[0-9]{1,5})?([/?#][^[:space:]\\<>"']*)?$$re$;
 assetpat constant text:=$re$^assets/[A-Za-z0-9_./%-]+\.(png|jpe?g|webp|avif|svg|mp4|webm)$$re$;
begin
 if p is null or jsonb_typeof(p)<>'object' or octet_length(p::text)>8388608 or not(p ?& array['records','groups','settings']) then raise exception 'Invalid video catalog';end if;
 if exists(select 1 from jsonb_object_keys(p) j(key) where key not in ('records','groups','settings')) or jsonb_typeof(p->'records')<>'array' or jsonb_typeof(p->'groups')<>'array' or jsonb_typeof(p->'settings')<>'object' then raise exception 'Invalid catalog shape';end if;
 if jsonb_array_length(p->'records')>2000 or jsonb_array_length(p->'groups')>400 then raise exception 'Catalog limit exceeded';end if;
 if exists(select 1 from jsonb_array_elements(p->'records') a(item0) group by a.item0->>'id' having count(*)>1) or exists(select 1 from jsonb_array_elements(p->'groups') a(item0) group by a.item0->>'id' having count(*)>1) then raise exception 'Duplicate ID';end if;
 for r in select value from jsonb_array_elements(p->'records') loop
  if jsonb_typeof(r)<>'object' or not(r ?& record_keys) or exists(select 1 from jsonb_object_keys(r) j(key) where not(key=any(record_keys))) then raise exception 'Invalid video fields';end if;
  for k,v in select key,value from jsonb_each(r) loop
   if k in ('home','standalone','shorts','playlist') then if jsonb_typeof(v)<>'boolean' then raise exception 'Invalid placement';end if;
   elsif k='titleSize' then if jsonb_typeof(v)<>'number' or (v#>>'{}') !~ '^[0-9]+$' or (v#>>'{}')::numeric>72 then raise exception 'Invalid title size';end if;
   else
    if jsonb_typeof(v)<>'string' then raise exception 'Invalid video value';end if;x:=v#>>'{}';
    if char_length(x)>(case when k in ('description','descriptionEn') then 3000 when k in ('keywords','seoDescription','source') then 500 when k in ('watch','image','preview') then 400 else 160 end) then raise exception 'Video value too long';end if;
    if k in ('watch','image','preview') and x<>'' and not(x ~ urlpat or (x ~* assetpat and position('..' in x)=0)) then raise exception 'Unsafe video URL';end if;
    if k='preview' and x<>'' and x !~* $re$\.(mp4|webm)([?#]|$)$re$ then raise exception 'Invalid preview type';end if;
    if k='watch' and x<>'' and x !~* $re$\.(mp4|webm)([?#]|$)$re$ and x !~ $re$^https://(www\.|m\.)?(youtube\.com|youtu\.be)/$re$ then raise exception 'Invalid watch URL';end if;
    if k in ('titleColor','descriptionColor') and x<>'' and x !~ '^#[0-9a-fA-F]{6}$' then raise exception 'Invalid color';end if;
   end if;
  end loop;
  if r->>'id' !~ '^[A-Za-z0-9_-]{1,80}$' or r->>'type' not in ('long','short','episode','clip','design','replay') or r->>'status' not in ('draft','published','archived','sample') or r->>'font' not in ('inherit','Cairo','Tahoma','Arial','IBM Plex Sans Arabic') or r->>'align' not in ('inherit','start','center','end') then raise exception 'Invalid video options';end if;
  if r->>'date'<>'' and r->>'date' !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' then raise exception 'Invalid date';end if;
  if r->>'duration'<>'' and r->>'duration' !~ '^([0-9]+:)?[0-9]{1,3}:[0-5][0-9]$' then raise exception 'Invalid duration';end if;
  ref:=r->>'parentId';if ref<>'' and (ref=r->>'id' or not exists(select 1 from jsonb_array_elements(p->'records') a(item0) where a.item0->>'id'=ref and a.item0->>'type'='episode')) then raise exception 'Invalid parent';end if;
  if r->>'status'='published' and ((btrim(r->>'title')='' and btrim(r->>'titleEn')='') or (r->>'watch'='' and r->>'preview'='')) then raise exception 'Published video needs title and source';end if;
 end loop;
 for g in select value from jsonb_array_elements(p->'groups') loop
  if jsonb_typeof(g)<>'object' or not(g ?& group_keys) or exists(select 1 from jsonb_object_keys(g) j(key) where not(key=any(group_keys))) then raise exception 'Invalid playlist fields';end if;
  for k,v in select key,value from jsonb_each(g) where key not in ('videoIds','chapters') loop
    if jsonb_typeof(v)<>'string' or char_length(v#>>'{}')>(case when k in ('description','descriptionEn') then 3000 when k='image' then 400 else 160 end) then raise exception 'Invalid playlist value';end if;
  end loop;
  if g->>'id' !~ '^[A-Za-z0-9_-]{1,80}$' or g->>'model' not in ('episode','playlist') or g->>'status' not in ('draft','published','archived','sample') then raise exception 'Invalid playlist options';end if;
  x:=g->>'image';if x<>'' and not(x ~ urlpat or (x ~* assetpat and position('..' in x)=0)) then raise exception 'Invalid playlist image';end if;
  ref:=g->>'originalId';if ref<>'' and not exists(select 1 from jsonb_array_elements(p->'records') a(item0) where a.item0->>'id'=ref and a.item0->>'type'='episode') then raise exception 'Invalid original episode';end if;
  if jsonb_typeof(g->'videoIds')<>'array' or jsonb_typeof(g->'chapters')<>'array' then raise exception 'Invalid playlist lists';end if;
  if jsonb_array_length(g->'videoIds')>2000 or jsonb_array_length(g->'chapters')>100 then raise exception 'Playlist limit exceeded';end if;
  for v in select value from jsonb_array_elements(g->'videoIds') loop
   if jsonb_typeof(v)<>'string' or not exists(select 1 from jsonb_array_elements(p->'records') a(r0) where r0->>'id'=v#>>'{}') then raise exception 'Unknown playlist video';end if;
  end loop;
  if g->>'status'='published' and ((btrim(g->>'title')='' and btrim(g->>'titleEn')='') or (g->>'model'='episode' and ref='') or (g->>'model'='playlist' and jsonb_array_length(g->'videoIds')=0)) then raise exception 'Incomplete published playlist';end if;
  for v in select value from jsonb_array_elements(g->'chapters') loop
   if jsonb_typeof(v)<>'object' or not(v ?& array['seconds','title','titleEn']) or exists(select 1 from jsonb_object_keys(v) j(key) where key not in ('seconds','title','titleEn')) or jsonb_typeof(v->'seconds')<>'number' or v->>'seconds' !~ '^[0-9]+$' or (v->>'seconds')::numeric>86400 or jsonb_typeof(v->'title')<>'string' or jsonb_typeof(v->'titleEn')<>'string' or char_length(v->>'title')>160 or char_length(v->>'titleEn')>160 then raise exception 'Invalid chapter';end if;
  end loop;
 end loop;
 s:=p->'settings';if not(s ?& setting_keys) or exists(select 1 from jsonb_object_keys(s) j(key) where not(key=any(setting_keys))) then raise exception 'Invalid settings fields';end if;
 for k,v in select key,value from jsonb_each(s) loop
  if k ~ '^(show|heroEnabled|heroAutoplay|heroLoop|heroMobile|standaloneEnabled|playlistsEnabled|shortsEnabled)' then if jsonb_typeof(v)<>'boolean' then raise exception 'Invalid setting';end if;
  elsif k='order' or k ~ 'Ids$' then
   if jsonb_typeof(v)<>'array' then raise exception 'Invalid setting list';end if;
   if jsonb_array_length(v)>2000 or exists(select 1 from jsonb_array_elements(v) a(j) where jsonb_typeof(j)<>'string' or j#>>'{}' !~ '^[A-Za-z0-9_-]{1,80}$') then raise exception 'Invalid selection';end if;
   if k='order' and (jsonb_array_length(v)<>4 or not(v @> '["hero","standalone","playlists","shorts"]'::jsonb)) then raise exception 'Invalid order';end if;
  elsif k ~ '(Size|Count|Step|Columns|Height|Width)$' or k='gap' then if jsonb_typeof(v)<>'number' or v#>>'{}' !~ '^[0-9]+$' or (v#>>'{}')::numeric>1000 then raise exception 'Invalid setting number';end if;
  else
   if jsonb_typeof(v)<>'string' or char_length(v#>>'{}')>400 then raise exception 'Invalid setting text';end if;x:=v#>>'{}';
   if k in ('heroVideo','heroPoster') and x<>'' and not(x ~ urlpat or(x ~* assetpat and position('..' in x)=0)) then raise exception 'Invalid hero media';end if;
   if k='heroVideo' and x<>'' and x !~* $re$\.(mp4|webm)([?#]|$)$re$ then raise exception 'Invalid hero video';end if;
   if k in ('titleColor','descriptionColor','accent') and x<>'' and x !~ '^#[0-9a-fA-F]{6}$' then raise exception 'Invalid design color';end if;
   if k='font' and x not in ('inherit','Cairo','Tahoma','Arial','IBM Plex Sans Arabic') or k='align' and x not in ('start','center','end') or k ~ 'Mode$' and x not in ('manual','latest') then raise exception 'Invalid design option';end if;
  end if;
 end loop;
 if (s->>'titleSize')::numeric not between 14 and 72 or (s->>'descriptionSize')::numeric not between 10 and 40 or (s->>'heroHeight')::numeric not between 240 and 800 or (s->>'heroWidth')::numeric not between 40 and 80 or (s->>'gap')::numeric not between 12 and 40 then raise exception 'Invalid design dimensions';end if;
 foreach k in array array['standalone','playlists','shorts'] loop
  if (s->>(k||'Count'))::numeric not between 1 and 30 or (s->>(k||'Step'))::numeric not between 1 and 30 or (s->>(k||'Columns'))::numeric not between 1 and 6 then raise exception 'Invalid section dimensions';end if;
 end loop;
end $fn$;
create or replace function public.finjan_video_catalog_read() returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $$
declare s public.finjan_video_catalog_state;
begin perform public.finjan_studio_guard();select * into strict s from public.finjan_video_catalog_state where id;return to_jsonb(s);end $$;
create or replace function public.finjan_video_catalog_save(p_data jsonb,p_revision bigint) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $$
declare s public.finjan_video_catalog_state;
begin perform public.finjan_studio_guard();perform public.finjan_video_catalog_validate(p_data);select * into strict s from public.finjan_video_catalog_state where id for update;if s.revision is distinct from p_revision then raise exception 'Revision conflict — reload';end if;update public.finjan_video_catalog_state set draft=p_data,revision=revision+1,updated_at=now() where id returning * into s;return to_jsonb(s);end $$;
create or replace function public.finjan_video_catalog_publish(p_revision bigint) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $$
declare s public.finjan_video_catalog_state;
begin perform public.finjan_studio_guard();select * into strict s from public.finjan_video_catalog_state where id for update;if s.revision is distinct from p_revision or s.draft is null then raise exception 'Save draft first or reload';end if;perform public.finjan_video_catalog_validate(s.draft);insert into public.finjan_video_catalog_versions(revision,actor,snapshot) values(s.published_revision,auth.uid(),s.published);update public.finjan_video_catalog_state set published=draft,published_revision=revision,updated_at=now() where id returning * into s;return to_jsonb(s);end $$;
create or replace function public.finjan_video_catalog_versions_list() returns jsonb language plpgsql stable security definer set search_path=pg_catalog,public as $$
begin perform public.finjan_studio_guard();return (select coalesce(jsonb_agg(to_jsonb(a) order by a.id desc),'[]'::jsonb) from(select id,revision,created_at from public.finjan_video_catalog_versions order by id desc limit 50)a);end $$;
create or replace function public.finjan_video_catalog_restore(p_id bigint,p_revision bigint) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $$
declare s public.finjan_video_catalog_state;v jsonb;
begin perform public.finjan_studio_guard();select * into strict s from public.finjan_video_catalog_state where id for update;if s.revision is distinct from p_revision then raise exception 'Revision conflict';end if;select snapshot into strict v from public.finjan_video_catalog_versions where id=p_id;update public.finjan_video_catalog_state set draft=v,revision=revision+1,updated_at=now() where id returning * into s;return to_jsonb(s);end $$;
create or replace function public.finjan_video_catalog_public() returns jsonb language sql stable security definer set search_path=pg_catalog,public as $$
 select case when published is null then null else jsonb_build_object(
 'settings',published->'settings',
 'records',(select coalesce(jsonb_agg(r),'[]'::jsonb) from jsonb_array_elements(published->'records') r where r->>'status' in ('published','sample') and (r->>'status'<>'sample' or (published->'settings'->>'showSamples')::boolean)),
 'groups',(select coalesce(jsonb_agg(g),'[]'::jsonb) from jsonb_array_elements(published->'groups') g where g->>'status' in ('published','sample') and (g->>'status'<>'sample' or (published->'settings'->>'showSamples')::boolean))) end
 from public.finjan_video_catalog_state where id
$$;
revoke all on function public.finjan_video_catalog_validate(jsonb),public.finjan_video_catalog_read(),public.finjan_video_catalog_save(jsonb,bigint),public.finjan_video_catalog_publish(bigint),public.finjan_video_catalog_versions_list(),public.finjan_video_catalog_restore(bigint,bigint),public.finjan_video_catalog_public() from public,anon,authenticated;
grant execute on function public.finjan_video_catalog_read(),public.finjan_video_catalog_save(jsonb,bigint),public.finjan_video_catalog_publish(bigint),public.finjan_video_catalog_versions_list(),public.finjan_video_catalog_restore(bigint,bigint) to authenticated;
grant execute on function public.finjan_video_catalog_public() to anon,authenticated;
-- Validate example catalog and grants within the transaction.
do $check96$
begin
 perform public.finjan_video_catalog_validate($catalog96${"records":[{"id":"uae","type":"long","status":"sample","title":"المندوب السامي الإماراتي في مصر.. بيعمل إيه؟!","titleEn":"The UAE representative in Egypt","description":"محتوى مؤقت للمعاينة.","descriptionEn":"Temporary preview content.","category":"سياسة","categoryEn":"Politics","image":"assets/video-center/uae.webp","watch":"","preview":"","date":"","duration":"","parentId":"","keywords":"","seoTitle":"","seoDescription":"","source":"","font":"inherit","titleColor":"","descriptionColor":"","titleSize":0,"align":"inherit","home":true,"standalone":true,"shorts":true,"playlist":true},{"id":"egypt","type":"short","status":"sample","title":"تحيا مصر.. بس نلاقيها","titleEn":"Long live Egypt","description":"","descriptionEn":"","category":"","categoryEn":"","image":"assets/video-center/egypt.webp","watch":"","preview":"","date":"","duration":"","parentId":"","keywords":"","seoTitle":"","seoDescription":"","source":"","font":"inherit","titleColor":"","descriptionColor":"","titleSize":0,"align":"inherit","home":true,"standalone":true,"shorts":true,"playlist":true},{"id":"turkey","type":"short","status":"sample","title":"تركيا مقلوبة لمين؟","titleEn":"Turkey and Egypt","description":"","descriptionEn":"","category":"","categoryEn":"","image":"assets/video-center/turkey.webp","watch":"","preview":"","date":"","duration":"","parentId":"","keywords":"","seoTitle":"","seoDescription":"","source":"","font":"inherit","titleColor":"","descriptionColor":"","titleSize":0,"align":"inherit","home":true,"standalone":true,"shorts":true,"playlist":true},{"id":"demo-group","type":"episode","status":"sample","title":"نموذج مجموعة حلقات","titleEn":"Sample episode group","description":"مثال تصميمي فقط، وليس حلقة منشورة.","descriptionEn":"Layout example, not a published episode.","category":"","categoryEn":"","image":"assets/video-center/uae2.webp","watch":"","preview":"","date":"","duration":"","parentId":"","keywords":"","seoTitle":"","seoDescription":"","source":"","font":"inherit","titleColor":"","descriptionColor":"","titleSize":0,"align":"inherit","home":true,"standalone":true,"shorts":true,"playlist":true},{"id":"demo-clip","type":"clip","status":"sample","title":"مقطع متفرع — نموذج توضيحي","titleEn":"Sample related clip","description":"نبذة المقطع تضاف من التحرير.","descriptionEn":"Clip description supplied by the editor.","category":"","categoryEn":"","image":"assets/video-center/uae2.webp","watch":"","preview":"","date":"","duration":"","parentId":"demo-group","keywords":"","seoTitle":"","seoDescription":"","source":"","font":"inherit","titleColor":"","descriptionColor":"","titleSize":0,"align":"inherit","home":true,"standalone":true,"shorts":true,"playlist":true},{"id":"preview-economy","type":"long","status":"sample","title":"اقتصاد الفنكوش.. استثمار ولا نهب منظم؟!","titleEn":"The economics of hollow projects","description":"","descriptionEn":"","category":"","categoryEn":"","image":"assets/video-center/economy.webp","watch":"","preview":"","date":"","duration":"","parentId":"","keywords":"","seoTitle":"","seoDescription":"","source":"","font":"inherit","titleColor":"","descriptionColor":"","titleSize":0,"align":"inherit","home":true,"standalone":true,"shorts":true,"playlist":true},{"id":"preview-prices","type":"short","status":"sample","title":"زيادة جديدة في أسعار الخضار والفاكهة","titleEn":"Rising fruit and vegetable prices","description":"","descriptionEn":"","category":"","categoryEn":"","image":"assets/video-center/prices.webp","watch":"","preview":"","date":"","duration":"","parentId":"","keywords":"","seoTitle":"","seoDescription":"","source":"","font":"inherit","titleColor":"","descriptionColor":"","titleSize":0,"align":"inherit","home":true,"standalone":true,"shorts":true,"playlist":true},{"id":"preview-speech","type":"short","status":"sample","title":"شتم الريس وفضل عايش","titleEn":"Criticizing the president","description":"","descriptionEn":"","category":"","categoryEn":"","image":"assets/video-center/speech.webp","watch":"","preview":"","date":"","duration":"","parentId":"","keywords":"","seoTitle":"","seoDescription":"","source":"","font":"inherit","titleColor":"","descriptionColor":"","titleSize":0,"align":"inherit","home":true,"standalone":true,"shorts":true,"playlist":true}],"groups":[{"id":"demo-group","status":"sample","model":"episode","originalId":"demo-group","title":"نموذج مجموعة حلقات","titleEn":"Sample episode group","description":"مثال تصميمي فقط، وليس حلقة منشورة.","descriptionEn":"Layout example, not a published episode.","image":"assets/video-center/uae2.webp","videoIds":["demo-clip"],"chapters":[]}],"settings":{"showSamples":true,"showCategory":true,"showDuration":true,"showDescription":true,"showEditorChoice":true,"showHeroLabel":true,"showHeroTitle":true,"showHeroTagline":true,"heroEnabled":true,"heroAutoplay":true,"heroLoop":true,"heroMobile":true,"standaloneEnabled":true,"playlistsEnabled":true,"shortsEnabled":true,"heroVideo":"assets/video-hero/loop.mp4","heroPoster":"assets/video-hero/poster.webp","heroTitle":"ما وراء الخبر","heroTitleEn":"Beyond the headlines","heroTagline":"لأن وراء كل خبر حكاية","heroTaglineEn":"Because every headline has a story","heroLabel":"FINJAN MEDIA","heroLabelEn":"FINJAN MEDIA","heroCTA":"استكشف الفيديوهات","heroCTAEn":"Explore videos","font":"inherit","titleColor":"","descriptionColor":"","accent":"#C49A60","titleSize":22,"descriptionSize":15,"align":"start","gap":24,"heroHeight":480,"heroWidth":65,"standaloneCount":3,"standaloneStep":3,"standaloneColumns":3,"playlistsCount":3,"playlistsStep":3,"playlistsColumns":3,"shortsCount":5,"shortsStep":5,"shortsColumns":5,"order":["hero","standalone","playlists","shorts"],"standaloneMode":"latest","playlistsMode":"latest","shortsMode":"latest","standaloneIds":[],"playlistsIds":[],"shortsIds":[]}}$catalog96$::jsonb);
 begin
  perform public.finjan_video_catalog_validate('{"records":[],"groups":[],"settings":{}}'::jsonb);
  raise exception 'Invalid catalog settings accepted' using errcode='XX000';
 exception when raise_exception then null; end;
 if has_table_privilege('anon','public.finjan_video_catalog_state','select')
 or has_table_privilege('authenticated','public.finjan_video_catalog_state','select')
 or has_function_privilege('anon','public.finjan_video_catalog_read()','execute')
 or has_function_privilege('anon','public.finjan_video_catalog_save(jsonb,bigint)','execute') then
 raise exception 'Excessive catalog grants';end if;
end $check96$;
commit;
