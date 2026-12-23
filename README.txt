Finjan V9.8.2 — Publication safety and regression review
Prerequisite: V9.8.1 (including its SQL migration and site files).
No new SQL. Upload only editorial.html, css/finjan-studio.css and js/finjan-article-editor.js to matching paths. Keep all other files. Ctrl+F5 after deployment.
Changes:
- The publication review compares the saved candidate to the previous published release. It shows eligible article counts for homepage, featured area and listing before/after (prior to display filters/order), and lists removed public articles and placement removals.
- Removing content or emptying a previously populated section requires explicit acknowledgment. Intentional unpublishing is still possible. Cancel leaves the public release unchanged.
- Publication is tied to the reviewed revision and snapshot. A changed draft requires another review; concurrent server revisions still use the existing CAS check.
- After publication, compare the public catalog RPC response against the expected public records and settings. If verification fails after successful publication, the status distinguishes the two. This does not substitute for checking the live page layout or CDN.
- When a server draft is null but a published version exists, initialize from the published version rather than replacing it with static seed data.
- No changes to previously published content, permissions, storage or database schema.
Tests on local files: JS syntax; release safety/acknowledgment/cancel, private exclusion, public endpoint verification and failed verification; existing autosave/recovery/revision-conflict regressions; local review and layout/grouping, document IO actual DOCX package generation, article renderer and team UI tests. RPC and UI DOM tests use simulated server/state. Chromium launch was attempted but its installed executable is missing. Actual Supabase and authenticated site were not tested.
Post-deployment checklist: open article editor, edit a single article, save; refresh and verify the edit; compare published and draft previews; review publication and ensure unaffected articles remain; cancel; publish when ready; open homepage, listing, article in a private window; verify account authorization using a delegated account and revocation in a separate session.
