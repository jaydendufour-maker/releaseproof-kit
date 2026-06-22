begin;

create extension if not exists pgtap with schema extensions;
select plan(11);

select results_eq(
  $$
    select count(*)::bigint
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relname in ('organizations', 'memberships', 'documents', 'payment_events')
      and c.relrowsecurity
  $$,
  array[4::bigint],
  'RLS is enabled on every exposed demo table'
);

insert into auth.users (id, email) values
  ('11111111-1111-4111-8111-111111111111', 'owner-a@example.test'),
  ('22222222-2222-4222-8222-222222222222', 'editor-b@example.test'),
  ('33333333-3333-4333-8333-333333333333', 'viewer-b@example.test'),
  ('44444444-4444-4444-8444-444444444444', 'outsider@example.test');

insert into public.organizations (id, name) values
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Tenant A'),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'Tenant B');

insert into public.memberships (organization_id, user_id, role) values
  ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', '11111111-1111-4111-8111-111111111111', 'owner'),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', '22222222-2222-4222-8222-222222222222', 'editor'),
  ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', '33333333-3333-4333-8333-333333333333', 'viewer');

insert into public.documents (id, organization_id, title, created_by) values
  ('aaaaaaaa-0000-4000-8000-000000000001', 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Tenant A secret', '11111111-1111-4111-8111-111111111111'),
  ('bbbbbbbb-0000-4000-8000-000000000001', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'Tenant B secret', '22222222-2222-4222-8222-222222222222');

set local role authenticated;
set local request.jwt.claim.sub = '11111111-1111-4111-8111-111111111111';

select results_eq(
  'select count(*) from public.organizations',
  array[1::bigint],
  'Tenant A owner sees only Tenant A'
);

select results_eq(
  'select count(*) from public.documents',
  array[1::bigint],
  'Tenant A owner cannot read Tenant B documents'
);

select lives_ok(
  $$insert into public.documents (organization_id, title, created_by)
    values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Allowed', '11111111-1111-4111-8111-111111111111')$$,
  'Tenant A owner can create a Tenant A document'
);

select throws_ok(
  $$insert into public.documents (organization_id, title, created_by)
    values ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'Blocked', '11111111-1111-4111-8111-111111111111')$$,
  '42501',
  'new row violates row-level security policy for table "documents"',
  'Tenant A owner cannot insert into Tenant B'
);

select results_eq(
  $$update public.documents set title = 'Cross-tenant overwrite'
    where organization_id = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
    returning 1$$,
  $$select 1 where false$$,
  'Tenant A owner cannot update Tenant B'
);

set local request.jwt.claim.sub = '22222222-2222-4222-8222-222222222222';

select lives_ok(
  $$insert into public.documents (organization_id, title, created_by)
    values ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'Editor write', '22222222-2222-4222-8222-222222222222')$$,
  'Tenant B editor can write within Tenant B'
);

set local request.jwt.claim.sub = '33333333-3333-4333-8333-333333333333';

select throws_ok(
  $$insert into public.documents (organization_id, title, created_by)
    values ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'Viewer write', '33333333-3333-4333-8333-333333333333')$$,
  '42501',
  'new row violates row-level security policy for table "documents"',
  'Tenant B viewer cannot write'
);

set local request.jwt.claim.sub = '44444444-4444-4444-8444-444444444444';

select results_eq(
  'select count(*) from public.documents',
  array[0::bigint],
  'Outsider cannot read any tenant documents'
);

select throws_ok(
  $$insert into public.payment_events (provider_event_id, event_type, processing_state)
    values ('evt_client_attack', 'checkout.session.completed', 'complete')$$,
  '42501',
  'permission denied for table payment_events',
  'Authenticated clients cannot forge payment events'
);

set local role anon;
reset request.jwt.claim.sub;

select throws_ok(
  'select count(*) from public.documents',
  '42501',
  'permission denied for table documents',
  'Anonymous clients have no document grant'
);

select * from finish();
rollback;
