V7.8 — manager navigation and profile cleanup
1. Run sql/manager-bootstrap.sql after V7.6 and V7.7 SQL. Requires verified administrator account. Does not change AI worker permissions.
2. Upload editorial.html to repo root and js/finjan-hub.js to js/ (replace). Do not upload rollback directory or SQL to website. Hard refresh.
3. Test signed-in manager, ordinary account, guest, direct editorial URL, sign-out, profile navigation on desktop/mobile. Server RPC controls menu visibility; linked tools retain their own authorization. No live testing performed.
Profile: activity/library tabs, quick links, overview cards and direct hash routes removed. Saved items and activity tables, existing content save functionality, privacy export/delete are preserved. Full permission management deferred.
Rollback: replace js/finjan-hub.js with rollback/js/finjan-hub.js; remove editorial.html. To revoke manager navigation run update public.finjan_site_managers set enabled=false for intended user. Separate contact roles can be revoked independently.
