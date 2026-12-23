Finjan V9.9.2 — visual design tabs only
Requires V9.9 investigation editor and earlier updates. No new SQL.
Replace editorial.html, css/finjan-studio.css and the four js files at their existing paths. Do not delete any unrelated files. Hard refresh after deployment.
Applies only to Page Design in the videos, articles and investigations modules. Existing content forms, libraries, editor features, save/publish functions, database and public page files are unchanged. Homepage/header/footer already have their existing visual editor and are not modified.
- The design tab always includes a private draft preview next to organized settings. Icon-based tool group navigation; field icons; desktop/tablet/phone viewport toggles (1280/768/390 actual iframe CSS viewport width, scaled to fit), and optional expand preview.
- Investigations settings are grouped into title/text, layout, featured selection, background, color/type, visibility, and mobile. No schema changes or new design settings.
- Article tabs switch the preview between listing and article reading for reading/related tools. Video uses the actual video page. Existing preview messaging and validation are retained. Invalid drafts may pause preview until corrected; an empty investigation catalog will preview an empty section.
- On narrow screens controls and preview stack; on wide screens they sit side by side. No change to public layouts.
Tested: JavaScript syntax, simulated UI for three design tabs, device dimensions, same iframe across design groups, real postMessage payload after changing valid settings, return to library, and article/beyond library and publish regression. No live browser/Supabase testing available here.
