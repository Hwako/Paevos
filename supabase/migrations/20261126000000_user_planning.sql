-- User-owned planning data. Bank and subscription data will be added only with
-- their server-side integrations; clients must not write provider credentials.
begin;

create table public.savings_goals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null check (length(btrim(name)) between 1 and 100),
  target_cents bigint not null check (target_cents > 0),
  saved_cents bigint not null default 0 check (saved_cents >= 0),
  monthly_cents bigint not null default 0 check (monthly_cents >= 0),
  icon text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.budget_categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null check (length(btrim(name)) between 1 and 100),
  monthly_limit_cents bigint not null check (monthly_limit_cents >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index savings_goals_user_id_idx on public.savings_goals (user_id);
create index budget_categories_user_id_idx on public.budget_categories (user_id);
create unique index budget_categories_user_name_idx on public.budget_categories (user_id, lower(btrim(name)));

alter table public.savings_goals enable row level security;
alter table public.budget_categories enable row level security;
revoke all on public.savings_goals, public.budget_categories from anon;
grant select, insert, update, delete on public.savings_goals, public.budget_categories to authenticated;

create policy savings_goals_select on public.savings_goals for select to authenticated using ((select auth.uid()) = user_id);
create policy savings_goals_insert on public.savings_goals for insert to authenticated with check ((select auth.uid()) = user_id);
create policy savings_goals_update on public.savings_goals for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy savings_goals_delete on public.savings_goals for delete to authenticated using ((select auth.uid()) = user_id);

create policy budget_categories_select on public.budget_categories for select to authenticated using ((select auth.uid()) = user_id);
create policy budget_categories_insert on public.budget_categories for insert to authenticated with check ((select auth.uid()) = user_id);
create policy budget_categories_update on public.budget_categories for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy budget_categories_delete on public.budget_categories for delete to authenticated using ((select auth.uid()) = user_id);

create function public.set_planning_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at = now();
  return new;
end;
$$;
revoke execute on function public.set_planning_updated_at() from public, anon, authenticated;
create trigger savings_goals_updated_at before update on public.savings_goals for each row execute function public.set_planning_updated_at();
create trigger budget_categories_updated_at before update on public.budget_categories for each row execute function public.set_planning_updated_at();

commit;
