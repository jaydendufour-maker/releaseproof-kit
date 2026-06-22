create table public.organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_at timestamptz not null default now()
);

create table public.memberships (
  organization_id uuid not null references public.organizations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner', 'editor', 'viewer')),
  created_at timestamptz not null default now(),
  primary key (organization_id, user_id)
);

create table public.documents (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  title text not null,
  body text not null default '',
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.payment_events (
  provider_event_id text primary key,
  event_type text not null,
  processing_state text not null check (processing_state in ('processing', 'complete', 'failed')),
  processed_at timestamptz,
  created_at timestamptz not null default now()
);

create index memberships_user_id_idx on public.memberships(user_id);
create index documents_organization_id_idx on public.documents(organization_id);

alter table public.organizations enable row level security;
alter table public.memberships enable row level security;
alter table public.documents enable row level security;
alter table public.payment_events enable row level security;

create or replace function public.is_org_member(target_org uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.memberships m
    where m.organization_id = target_org
      and m.user_id = (select auth.uid())
  );
$$;

create or replace function public.can_write_org(target_org uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.memberships m
    where m.organization_id = target_org
      and m.user_id = (select auth.uid())
      and m.role in ('owner', 'editor')
  );
$$;

revoke all on function public.is_org_member(uuid) from public;
revoke all on function public.can_write_org(uuid) from public;
grant execute on function public.is_org_member(uuid) to authenticated;
grant execute on function public.can_write_org(uuid) to authenticated;

grant select on public.organizations, public.memberships, public.documents to authenticated;
grant insert, update, delete on public.documents to authenticated;
revoke all on public.payment_events from anon, authenticated;

create policy organizations_select_member
on public.organizations
for select
to authenticated
using (public.is_org_member(id));

create policy memberships_select_member
on public.memberships
for select
to authenticated
using (public.is_org_member(organization_id));

create policy documents_select_member
on public.documents
for select
to authenticated
using (public.is_org_member(organization_id));

create policy documents_insert_writer
on public.documents
for insert
to authenticated
with check (
  public.can_write_org(organization_id)
  and created_by = (select auth.uid())
);

create policy documents_update_writer
on public.documents
for update
to authenticated
using (public.can_write_org(organization_id))
with check (public.can_write_org(organization_id));

create policy documents_delete_writer
on public.documents
for delete
to authenticated
using (public.can_write_org(organization_id));
