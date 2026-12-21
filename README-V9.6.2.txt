V9.6.2 — Large media uploads (includes V9.6.1 video workspace)
1. Run sql/finjan-studio-v9.6.2.sql once in Supabase SQL Editor.
2. In Storage Settings, verify Global file size limit is at least 50 MB (your plan controls the maximum).
3. Upload editorial.html, css/finjan-studio.css, js/finjan-video-editor.js and js/finjan-media-library.js to their existing repository paths. Do not upload the SQL or this README to the website.
4. Refresh the editorial studio and test a small image, then a large file.
The bucket's active limit is read from the server (max 100 MiB images, 1 GiB videos in the editor). On a paid plan, increase the global limit first and then the finjan-studio-media bucket limit in Storage settings, within storage and bandwidth quotas. No plan upgrade is automatic.
Uploads over 6 MiB use TUS chunks with progress and recovery during the open upload; closing the dialog cancels the current request. Only public media should be uploaded. Existing content and access policies are unchanged. Local tests use mocked storage; real account verification is still needed.
