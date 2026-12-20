-- FINJAN V9.3: expand the existing server-side allowlist; no content/table changes.
begin;
do $$ begin
 if to_regprocedure('public.finjan_studio_validate(jsonb)') is null then raise exception 'V9.1 must be installed first'; end if;
end $$;
create or replace function public.finjan_studio_validate(p jsonb) returns void
language plpgsql immutable set search_path=pg_catalog,public as $studio$
declare
 rules constant jsonb := '{"videos_ar":{"type":"text"},"videos_en":{"type":"text"},"articles_ar":{"type":"text"},"articles_en":{"type":"text"},"archive_ar":{"type":"text"},"archive_en":{"type":"text"},"videos_hide":{"type":"bool"},"articles_hide":{"type":"bool"},"archive_hide":{"type":"bool"},"tagline_ar":{"type":"text"},"tagline_en":{"type":"text"},"nav_index_ar":{"type":"text"},"nav_index_en":{"type":"text"},"nav_videos_ar":{"type":"text"},"nav_videos_en":{"type":"text"},"nav_articles_ar":{"type":"text"},"nav_articles_en":{"type":"text"},"nav_beyond_ar":{"type":"text"},"nav_beyond_en":{"type":"text"},"nav_live_ar":{"type":"text"},"nav_live_en":{"type":"text"},"nav_about_ar":{"type":"text"},"nav_about_en":{"type":"text"},"nav_contact_ar":{"type":"text"},"nav_contact_en":{"type":"text"},"header_logo_dark":{"type":"url","logo":true},"header_logo_light":{"type":"url","logo":true},"header_logo_desktop":{"type":"number","min":100,"max":230},"header_nav_desktop":{"type":"order"},"header_tools_desktop":{"type":"toolorder"},"header_logo_tablet":{"type":"number","min":70,"max":170},"header_nav_tablet":{"type":"order"},"header_tools_tablet":{"type":"toolorder"},"header_logo_phone":{"type":"number","min":55,"max":130},"header_nav_phone":{"type":"order"},"header_tools_phone":{"type":"toolorder"},"header_logo_align":{"type":"choice","options":["start","center","end"]},"header_gap":{"type":"number","min":2,"max":32},"header_height":{"type":"number","min":72,"max":130},"header_unsticky":{"type":"bool"},"header_no_motion":{"type":"bool"},"header_solid_scroll":{"type":"bool"},"header_hide_search":{"type":"bool"},"header_hide_language":{"type":"bool"},"header_hide_theme":{"type":"bool"},"header_hide_notifications":{"type":"bool"},"header_color_dark":{"type":"color"},"header_color_light":{"type":"color"},"header_color_border":{"type":"color"},"header_submenus":{"type":"submenus"},"header_link_index":{"type":"url"},"header_link_videos":{"type":"url"},"header_link_articles":{"type":"url"},"header_link_beyond":{"type":"url"},"header_link_live":{"type":"url"},"header_link_about":{"type":"url"},"header_link_contact":{"type":"url"},"breaking_hide":{"type":"bool"},"breaking_items":{"type":"items"},"breaking_label_ar":{"type":"localized"},"breaking_label_en":{"type":"localized"},"breaking_speed":{"type":"number","min":10,"max":120},"breaking_paused":{"type":"bool"},"breaking_background":{"type":"color"},"breaking_foreground":{"type":"color"},"breaking_label_bg":{"type":"color"},"breaking_label_fg":{"type":"color"},"updates_hide":{"type":"bool"},"updates_items":{"type":"items"},"updates_label_ar":{"type":"localized"},"updates_label_en":{"type":"localized"},"updates_speed":{"type":"number","min":10,"max":120},"updates_paused":{"type":"bool"},"updates_background":{"type":"color"},"updates_foreground":{"type":"color"},"updates_label_bg":{"type":"color"},"updates_label_fg":{"type":"color"},"header_ticker_order":{"type":"choice","options":["breaking","updates"]}}'::jsonb;
 nav constant jsonb := '["index","videos","articles","beyond","live","about","contact"]'::jsonb;
 tools constant jsonb := '["search","language","theme","notifications","profile","menu"]'::jsonb;
 k text; v jsonb; r jsonb; kind text; s text; item jsonb; x text; a text; b text; u text; st text; en text;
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
commit;
