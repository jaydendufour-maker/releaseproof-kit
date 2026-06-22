# ReleaseProof Kit

Working demo and delivery template for a productized service that installs
release-blocking tests into an existing Supabase application.

This is intentionally **not another scanner**. A customer receives executable,
project-specific tests in their own repository and a GitHub Actions gate that
blocks a pull request when a protected business rule regresses.

## Proven locally

- 6 Node tests: public-secret naming, Stripe signature verification,
  duplicate-event protection and safe retry.
- 11 pgTAP tests: RLS enabled, tenant isolation, owner/editor/viewer rights,
  anonymous access and protected payment-event storage.
- Deliberate regression proof: replacing the tenant policy with `using (true)`
  makes the gate fail on cross-tenant reads and outsider reads.

## Run it

Requirements: Node 20+, npm, Docker.

```bash
npm install
npx supabase start
npx tsc
npm run gate
npm run demo:regression
npx supabase stop --no-backup
```

`demo:regression` first proves the safe policy is green, injects a known data
leak, proves the gate goes red, and restores the safe local database.

## Repository map

- `supabase/migrations/` — safe multi-tenant demo schema and policies.
- `supabase/tests/database/` — role and tenant access matrix.
- `supabase/fixtures/` — deliberate known-bad policy used only in local proof.
- `src/` and `tests/` — environment and webhook verification examples.
- `.github/workflows/` — secret-free isolated CI gate.
- `client-kit/` — intake, authorization, offer, report and delivery templates.
- `site/` — local one-page offer, ready to publish only after validation.

## Safe operating rules

- Only test assets covered by written authorization.
- Prefer local, clone, sandbox or staging; production is read-only by default.
- Never accept passwords or live secrets through chat, email or intake forms.
- Never perform DoS, flooding, destructive writes or cross-customer testing.
- This is secure QA and regression protection, not certification or a guarantee
  that an application has no vulnerabilities.

## Current status

The technical kit is ready. No public repository, site, marketplace gig or
account has been created from it. Those actions require Jayden's account login
and a final review of identity, payout and public copy.
