FINJAN AI Next Generation V2 — production integration, stage 1 (V5.0)
Upload js/main.js, js/finjan-ai.js, js/finjan-ai-design.js into repository js/.
Upload css/finjan-ai.css into css/. finjan-mark.svg is the standalone logo, optional root upload; the UI uses the same paths inline to animate the star.
Do not replace worker.js, finjan-auth.js, finjan-ai-config.js, or database. Public release stays disabled as before.
This is a real front-end integration, not a mock. The existing API and login path are preserved. It is not yet a complete implementation of all 31 specification sections.
Node syntax validation passed. Browser testing was blocked by the local environment; verify in the deployed site before wider use.
Known pending: streaming and actual server cancellation; full mode/attachment menus and history management; citation/visualization expansion; settings publication and editor authorization; real mobile keyboard and cross-browser tests; integration with every existing layout. Stop currently stops display only; the request may continue on server. Draft is local session storage, not cross-device. Last conversation restore uses account-scoped local session ID and fetches with authorization. Design preferences are local only.
Rollback: restore the 3 original files from the separate backup ZIP. No database changes necessary.
