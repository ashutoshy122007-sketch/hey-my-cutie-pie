create table if not exists public.responses (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null,
  response text not null check (response in ('YES', 'NO')),
  created_at timestamptz not null default now()
);

alter table public.responses enable row level security;

-- Migrate the earlier one-response-per-browser schema without deleting rows.
alter table public.responses add column if not exists id uuid;
update public.responses set id = gen_random_uuid() where id is null;
alter table public.responses alter column id set default gen_random_uuid();
alter table public.responses alter column id set not null;
alter table public.responses alter column session_id set not null;
alter table public.responses alter column response set not null;
alter table public.responses alter column created_at set not null;

do $$
declare
  id_attnum smallint;
  current_primary_key text;
begin
  select attnum into id_attnum
  from pg_attribute
  where attrelid = 'public.responses'::regclass
    and attname = 'id'
    and not attisdropped;

  select conname into current_primary_key
  from pg_constraint
  where conrelid = 'public.responses'::regclass
    and contype = 'p';

  if current_primary_key is not null and not exists (
    select 1
    from pg_constraint
    where conrelid = 'public.responses'::regclass
      and contype = 'p'
      and conkey = array[id_attnum]::smallint[]
  ) then
    execute format('alter table public.responses drop constraint %I', current_primary_key);
    current_primary_key := null;
  end if;

  if current_primary_key is null then
    alter table public.responses add constraint responses_pkey primary key (id);
  end if;
end;
$$;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conrelid = 'public.responses'::regclass
      and conname = 'responses_response_check'
  ) then
    alter table public.responses
      add constraint responses_response_check check (response in ('YES', 'NO'));
  end if;
end;
$$;

revoke all on table public.responses from public, anon, authenticated;
grant insert on table public.responses to anon;

drop policy if exists "Allow anonymous response inserts" on public.responses;
drop policy if exists "Allow anonymous answer submissions" on public.responses;
create policy "Allow anonymous response inserts"
  on public.responses
  for insert
  to anon
  with check (response in ('YES', 'NO'));
