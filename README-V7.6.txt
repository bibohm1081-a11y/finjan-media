FINJAN V7.6 — Contact & Communications Manager
1. Run sql/contact-v7.6.sql in Supabase SQL Editor (requires V7.0 + V7.3).
2. Edit sql/grant-contact-staff.sql with the verified administrator email; run it. Confirm a row is returned. Only explicitly granted accounts may access the RPCs. To revoke: update public.finjan_contact_staff set enabled=false where user_id='UUID';
3. Upload contact-manager.html to repository root, JS to js/, CSS to css/. Do not replace any existing files. No Cloudflare changes.
4. Open /finjan-media/contact-manager.html while signed in. Test with authorized and non-authorized accounts. Search/paging, status, priority, self assignment, append-only audit and notes, documenting external replies. Does not send email. No attachment download or scanning; metadata only. Attachments remain disabled unless separately enabled.
5. No public navigation change; add link in final editor integration later. To roll back remove three new frontend files; revoke staff access using SQL above (preserves history). Do not delete messages.
Tests: node --check passed. SQL and browser/auth integration not executed against live database. Verify with test message and unauthorized account before production use.
