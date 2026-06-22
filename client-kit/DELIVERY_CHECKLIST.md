# Delivery checklist

## Before work

- [ ] Fixed-price milestone funded or crypto escrow visibly funded.
- [ ] Rules of Engagement completed and approved by asset owner.
- [ ] Exact repositories, projects, domains and test window listed.
- [ ] Local/staging path chosen; production restrictions explicit.
- [ ] Synthetic users in at least two tenants available.
- [ ] No secrets/passwords received through messages or documents.
- [ ] Baseline branch and migration state recorded.

## Build

- [ ] Map roles, resources and destructive business outcomes.
- [ ] Add positive and negative CRUD tests for each protected invariant.
- [ ] Verify RLS is enabled on all exposed public/storage tables.
- [ ] Test anonymous, authenticated and privileged paths separately.
- [ ] Test webhook signatures and duplicate delivery when payments exist.
- [ ] Check that privileged keys never use public frontend prefixes.
- [ ] Add least-privilege GitHub workflow with pinned dependencies/actions.
- [ ] Keep CI independent of personal credentials.

## Proof

- [ ] Safe branch is green from a clean checkout.
- [ ] Controlled regression makes the exact expected tests fail.
- [ ] Restore safe state and confirm green again.
- [ ] Critical/High fixes have evidence and regression coverage.
- [ ] Residual risks and untested areas are documented honestly.

## Handoff and cleanup

- [ ] Deliver one reviewed PR plus report.
- [ ] Customer knows how to add a new invariant.
- [ ] Temporary accounts, branches, exports and local customer data removed.
- [ ] Customer revokes temporary GitHub/Supabase access.
- [ ] Seven-day test warranty start/end recorded.
