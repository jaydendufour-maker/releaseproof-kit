# Proposal templates

## RLS/security job

You do not need another generic scan. Your key requirement is a repeatable test
that proves each role can access only the intended rows after every future
change.

For your project I would first map two users across two tenants, reproduce the
current policy behavior locally or in staging, then install positive and
negative CRUD tests in GitHub Actions. I will deliver the focused RLS fix as a
PR and demonstrate that a deliberately unsafe policy is blocked by the gate.

I will not request passwords or live customer data. Before testing, we will
document the exact authorized repository/project and prohibited actions.

I work asynchronously: scope, progress and delivery stay documented in Upwork
messages. No video or phone interview is required.

Relevant proof: my sanitized demo runs 11 role/tenant tests and catches an
injected cross-tenant leak automatically.

## Broken auth/payment job

The immediate bug matters, but the durable deliverable is a test that prevents
the same failure returning. I would reproduce the auth/payment path with test
accounts, fix the smallest root cause, then add negative auth and webhook
signature/replay tests to the repository's pull-request checks.

My proposed first milestone is deliberately small: diagnosis, one focused fix,
and executable regression proof. No redesign or broad rewrite.

## Questions to customize every proposal

1. Is the backend customer-owned Supabase or Lovable Cloud?
2. Are migrations already in Git?
3. Is there staging/test data?
4. What exact unauthorized action causes the greatest damage?
5. Does the listed budget include implementation or only a report?

Never send these templates unchanged. Reference one concrete detail from the
job and remove irrelevant paragraphs.
