# Offer — Supabase Release Gate Installation

## Public title

I will install release-blocking Supabase RLS, auth and Stripe tests in your app

## One-sentence promise

I turn your most important access and payment rules into automated tests that
run on every pull request, so a future AI-generated change cannot silently ship
a cross-tenant leak or duplicate a payment event.

## Pilot package — $149 fixed

For the first two portfolio clients only.

- One existing GitHub repository.
- One customer-owned Supabase project with local migrations or a safe staging
  path.
- Up to three sensitive business flows.
- CRUD role matrix for up to three application roles and two tenants.
- Stripe signature and duplicate-event tests when Stripe already exists.
- Browser-exposed secret and environment naming policy.
- GitHub Actions gate installed in the customer repository.
- One pull request fixing Critical/High issues necessary for the tests.
- Deliberate regression demonstration: safe version passes, known-bad change is
  blocked.
- Written handoff and seven-day warranty on the installed tests.

Delivery target: three business days after access and scope are complete.

## Standard package after the pilots — $399 fixed

The pilot scope plus up to ten protected invariants, five roles, storage/Edge
Function checks where applicable and one retest after customer changes.

## Explicit exclusions

- No claim of “fully secure”, certification, SOC 2, PCI or legal compliance.
- No destructive production testing, denial of service or load testing.
- No redesign, feature build or broad refactor unless separately scoped.
- No recovery of compromised accounts or incident forensics.
- No storage of production data, passwords, private keys or customer secrets.
- Lovable Cloud projects without repository/database control may require a
  different scope and are not automatically eligible.

## Acceptance criteria

1. Agreed tests run from a clean checkout without personal credentials.
2. The safe branch is green.
3. At least one controlled known-bad regression is rejected.
4. Customer receives all test code, workflow and documentation in their repo.
