# BJSIG Roadmap

## Completed

- [x] Add interactive photos to the public module catalog and detail pages.
- [x] Verify pointer motion, mobile scrolling, reduced motion and module navigation.
- [x] Correct laptop proportions and opening across phone, tablet and desktop sizes.
- [x] Verify all demo views, internal scrolling, reduced motion and screen resizing (320–2560px).
- [x] Make the SaaS administrator dashboard responsive across phone, tablet and desktop layouts.
- [x] Add administrator dashboard UX improvements for search, health filters, attention prioritization and empty states.
- [x] Add unit tests covering tenant search, health filtering, archived-tenant exclusion, attention prioritization and no-match states.
- [x] Design and document the weekly SaaS health and storage report.
- [x] Configure the weekly SaaS health report for Mondays at 09:00 in `America/Santiago`.
- [x] Open Pull Request #11 with the dashboard, testing and reporting improvements.
- [x] Verify Pull Request #11 is mergeable, clean and free of conflicts; CI checks passed.

## Next

- [ ] Merge Pull Request #11 into `main` after maintainer approval.
- [ ] Confirm the first scheduled report execution and validate its data sources.
- [ ] Review weekly report findings and turn recurring storage or health issues into administrator actions.

## Current iteration

- [x] Extract the tenant directory presentation while preserving shared handlers and dialogs.
- [x] Verify directory callback contracts (13 tests), run regression checks (125 tests), and confirm preview build/type checks.
- [ ] Verify the signed-in tenant directory end-to-end (no authorized app session available in this sandbox).
- [ ] Run repository-wide lint, correct findings in the recently extracted SaaS panel files, and rerun affected regression tests.
- [ ] Deliver this iteration through a review branch and PR (requires repository publishing outside this sandbox).
