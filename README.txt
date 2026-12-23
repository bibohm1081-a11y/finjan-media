Finjan V9.8.1 — Full editorial team access
Requires the existing V9.8.0 website and existing Supabase manager function.
1. Back up the database and current website files.
2. Run the whole sql/finjan-v9.8.1-team.sql file once in the SQL Editor (database administrator). Do not highlight or run only some lines.
   The result should have owner_configured, team_private, guest_grant_blocked = true.
   If any error appears, STOP and send it; the migration is transactional.
3. Upload only editorial.html, js/finjan-studio.js and css/finjan-studio.css to the corresponding paths; keep all other website files, including V9.8.0.
4. Log in as bibohm1081@gmail.com. Open Accounts & permissions. Enter the exact email of an existing, verified account; approve full edit/publish access.
5. Sign in on a separate browser as the newly granted account, verify the editorial link and each connected module; revoke it from the owner account and check that it can no longer edit or publish.
The owner is bound to the verified account UUID, not a client email. Only the owner can grant or revoke. No passwords or public account directory. Existing pre-migration managers retain their previous permissions; these are listed but not managed by this update. New members use the same central manager check and the same connected modules. Units that were still planned remain planned. Any old service with an independent permission mechanism must be verified separately. Revocation takes effect on subsequent server permission checks, not retroactive removal of already displayed data.
Tests: JavaScript syntax; mock RPC and DOM owner add/revoke, editor normal modules, visitor denied; SQL delimiter and migration structure check. Live SQL execution and real-account end-to-end testing are not available here. The preflight checks for the existing UUID manager column and owner account; no migration should be forced if it fails.
