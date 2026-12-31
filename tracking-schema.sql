create table if not exists public.responses (
  session_id uuid primary key,
  response text not null check (response in ('YES', 'NO')),
  created_at timestamptz not null default now()
);

alter table public.responses enable row level security;

revoke all on table public.responses from public, anon, authenticated;
grant insert on table public.responses to anon;

drop policy if exists "Allow anonymous answer submissions" on public.responses;
create policy "Allow anonymous answer submissions"
  on public.responses
  for insert
  to anon
  with check (response in ('YES', 'NO'));
