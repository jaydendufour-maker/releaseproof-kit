# Client intake

Do not include passwords, API keys, production exports or customer data.

## Fit questions

1. Repository URL and framework.
2. Is the backend customer-owned Supabase or Lovable Cloud?
3. Are database migrations committed to the repository?
4. Is a local, test or staging environment available?
5. Which roles exist: anonymous, user, admin, owner, editor, viewer, custom?
6. What are the three most damaging unauthorized actions?
7. Does the app use Stripe or another payment provider? Which event types?
8. Which Edge Functions/API routes perform privileged writes?
9. Is the repository personal or organization-owned on GitHub?
10. Who owns and can authorize testing of every listed asset?

## Business invariant table

| Actor | Action | Resource | Expected | Consequence if wrong |
|---|---|---|---|---|
| User A | Read | User B records | Deny | Privacy breach |
| Viewer | Update | Workspace document | Deny | Unauthorized change |
| Webhook | Replay same event | Credits/order | No duplicate | Financial loss |

## Access method

- GitHub: temporary collaborator or customer-managed branch/PR workflow.
- Supabase: local migrations preferred. If dashboard access is necessary, use a
  temporary least-privilege project-scoped role where the plan permits it.
- Stripe: sandbox/test mode only. Customer stores secrets in their own secret
  manager; never paste them into chat.
- Production: read-only verification only when explicitly included in the
  signed Rules of Engagement.
