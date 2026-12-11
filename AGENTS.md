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

As of 10 December 2026, BJSIG has one Supabase branch: `main`. There is no second or staging branch. The owner reports that the project currently contains no real data and authorizes development, schema/data changes, synthetic test fixtures, test migrations, and validation against this `main` branch. This replaces earlier instructions that prohibited working or testing against the existing project. Keep test activity distinguishable from application deployment, and clean up synthetic fixtures when practical. If real data are introduced or the owner changes this authorization, stop and clarify before further test writes.

Do not create another Supabase project or branch, upgrade the plan, enable billable features, or incur costs without new explicit authorization. The prior free-project limit and paid-branch quote explain why this repo has no staging branch; they do not prohibit the currently authorized work on `main`.

SQLite may be used locally with synthetic data as a **contract model** for tenant/RUT cases. SQLite does not run PostgreSQL RLS, `CREATE POLICY`, Supabase Auth, or JWT claims. SQLite results do not validate RLS or prove that a migration works. For remote RLS tests, use synthetic QA identities/data on Supabase `main` under the current owner authorization; never use `service_role` as the test actor. CI tenant jobs may be enabled only with QA credentials and synthetic test data, not real-user credentials.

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
