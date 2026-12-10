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

## Supabase cost and test boundary

The owner will not pay for Supabase and explicitly asked agents not to try paid staging again. Do not create or attempt any Supabase project or branch that incurs charges, upgrade the organization plan, enable billable features, or retry a paid alternative after a free quota block. If a genuinely free route is blocked, stop and use local tests. Do not assume another remote resource is acceptable unless the owner explicitly requests that no-cost route. Never initiate payment.

The BJSIG organization reached its free-project limit. A new project was rejected. Supabase quoted a branch at US$0.01344/hour, which the owner declined. No project or branch was created and no charge occurred. When the free limit blocks staging, stop rather than retrying through Branching, an upgrade, or billing.

Treat the existing `BJSIG` project as production. Do not use it for test fixtures, test migrations, authenticated E2E, or data reads/writes for validation.

SQLite may be used locally with synthetic data as a **contract model** for tenant/RUT cases. SQLite does not run PostgreSQL RLS, `CREATE POLICY`, Supabase Auth, or JWT claims. SQLite results do not validate RLS or prove that the migration works. Actual RLS validation requires an isolated, no-cost local PostgreSQL/Supabase runtime; if none is available, leave RLS validation pending.

Keep `MULTITENANT_E2E_ENABLED` and `SUPABASE_RLS_AUDIT_ENABLED` unset. Do not create GitHub secrets to point these jobs at `BJSIG`. Never use `service_role` as the actor in RLS tests.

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
