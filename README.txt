Finjan Desk 9.7.6 — first redesign build (review candidate)
- Replaces the writing workspace, not the article database. No SQL changes.
- Upload files at their corresponding locations in the existing site. Preserve other site files; do not delete anything.
- Includes V9.7.5 reader and element support to preserve recent table/image/shape features.
- Page sheets group complete existing article blocks; long individual blocks can extend beyond A4. Continuous line-level pagination and a unified rich-editor engine remain future work.
- Layout preference is device-local. The article publishing schema and save callback remain unchanged.
- Not migrated to React/Next/TipTap; requires a separate migration stage with compatibility and data tests.
- Drawing, mail merge, review comments/change tracking, real editable rulers and advanced features not yet implemented. Browser rendering validation unavailable in the build environment; review the standalone preview before installing, then test the logged-in site on a draft.
