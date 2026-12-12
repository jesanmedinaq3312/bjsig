<!-- LOVABLE:BEGIN -->

> [!IMPORTANT]
> This project is connected to [Lovable](https://lovable.dev). Avoid rewriting
> published git history — force pushing, or rebasing/amending/squashing commits
> that are already pushed — as it rewrites history on Lovable's side and the
> user will likely lose their project history.
>
> Commits you push to the connected branch sync back to Lovable and show up in
> the editor, so keep the branch in a working state.

<!-- LOVABLE:END -->

## Supabase environment and test authorization

As of 11 December 2026, BJSIG has one Supabase branch: `main`. There is no second or staging branch. Do not use this instance for tests, synthetic fixtures, E2E, RLS, or runtime validation. A production correction migration may be applied only after explicit owner approval for that exact migration and local validation. The owner reports that the project currently contains no real data, but that does not authorize test writes. If the data state or approval changes, clarify the scope before further operations.

Do not create another Supabase project or branch, upgrade the plan, enable billable features, or incur costs without new explicit authorization. The prior free-project limit and paid-branch quote explain why this repo has no staging branch.

SQLite may be used locally with synthetic data as a **contract model** for tenant/RUT cases. SQLite does not run PostgreSQL RLS, `CREATE POLICY`, Supabase Auth, or JWT claims. SQLite results do not validate RLS or prove that a migration works. Do not run remote RLS/E2E tests against the sole Supabase `main` instance; never use `service_role` as a test actor. CI tenant jobs must remain disabled unless an isolated test environment is explicitly authorized.

The Supabase `main` instruction concerns the database environment only. Source-code changes still must not be pushed directly to Git `main`; use a Git branch and PR as stated below.

## Project-specific implementation notes

- Serve bundled landing photos with small/full WebP srcSet candidates; this reduces mobile downloads without changing configurable remote assets.
- Public product pages share ParallaxImage with opt-in interactive motion; import the custom element only after hydration, preserve a plain-image fallback, and honor reduced motion so unsupported devices keep usable content.
- The landing laptop uses a fixed 16:10 screen ratio and container-based demo layout with internal scrolling; animate the complete lid independently of its base to preserve device proportions at every viewport size.
- Place the homepage privacy notice in document flow below the header on small screens and as a compact desktop overlay; this prevents it from covering mobile content.
- Keep semantic linting on the generated preview auth broker but leave its formatting to the generator; platform regeneration otherwise repeatedly breaks CI.
- Application diagnostics use the shared logger and its bounded sanitizer, with child scopes for subsystem context; this keeps browser/Worker logs searchable without emitting raw credentials or request payloads.
- Preserve HTTP 429 retry metadata with the shared rate-limit error so worker authentication can pause submissions without weakening server-side protection.
- Do not add or reintroduce Turnstile/CAPTCHA in worker or administrator authentication. Preserve server-side IP/account rate limits, generic recovery responses, password policy, session/MFA checks and RLS; client guards never replace these controls.
- Gate all activity-log requests, including unload requests, on the current token's AAL2 claim and on no prior server MFA_REQUIRED rejection of that same token; keep MFA_REQUIRED separate from permission denial; this avoids repeated pre-MFA requests and permanent audit shutdown while leaving server verification authoritative.
- Keep dynamic-SQL cross-tenant catalog reads restricted to `service_role` and invoke them only via authenticated server functions that verify non-anonymous platform-owner status and AAL2 MFA before using `supabaseAdmin`; this prevents client-side execution of privileged dynamic SQL while preserving multi-tenant governance counts.

Do not push directly to `main`. Publish changes on a branch and PR for review.

## SaaS panel architecture

- Keep the tenant directory in `TenantDirectoryPanel` with explicit typed callbacks; the coordinator retains mutations, shared state and dialogs so visual extraction does not duplicate security or lifecycle logic.
