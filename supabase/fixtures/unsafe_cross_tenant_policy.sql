drop policy documents_select_member on public.documents;

create policy documents_select_member
on public.documents
for select
to authenticated
using (true);
