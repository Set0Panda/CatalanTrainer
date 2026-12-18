-- Catalan Trainer: account sync.
-- Uses the same Supabase project as the Queen's Gambit Trainer, so one account works in both apps.
-- Run all of this once in that project: SQL Editor -> New query -> paste -> Run. Safe to run again.
-- "Delete my account" uses the delete_my_account() function the Queen's Gambit schema already created:
-- it removes the sign-in, and the cascade below removes this app's row too.
-- One row per person holding their training progress. Row-level security means each signed-in person can
-- read and change only their own row; the public "anon" key on its own can read nothing.

create table if not exists public.cat_progress (
  user_id    uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

-- about 2 MB per person: drills, records and a few hundred of your own games with their analysis
alter table public.cat_progress drop constraint if exists cat_progress_size;
alter table public.cat_progress add constraint cat_progress_size check (octet_length(data::text) <= 2000000);

alter table public.cat_progress enable row level security;

drop policy if exists "read own progress"   on public.cat_progress;
drop policy if exists "add own progress"    on public.cat_progress;
drop policy if exists "change own progress" on public.cat_progress;
drop policy if exists "delete own progress" on public.cat_progress;
create policy "read own progress"   on public.cat_progress for select to authenticated using (auth.uid() = user_id);
create policy "add own progress"    on public.cat_progress for insert to authenticated with check (auth.uid() = user_id);
create policy "change own progress" on public.cat_progress for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "delete own progress" on public.cat_progress for delete to authenticated using (auth.uid() = user_id);

revoke all on public.cat_progress from anon;
grant select, insert, update, delete on public.cat_progress to authenticated;

-- keep updated_at honest whatever the app sends
create or replace function public.cat_touch() returns trigger language plpgsql as $$
begin new.updated_at := now(); return new; end $$;
drop trigger if exists cat_touch on public.cat_progress;
create trigger cat_touch before insert or update on public.cat_progress for each row execute function public.cat_touch();

