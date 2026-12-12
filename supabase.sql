-- 聚餐餐厅投票：Supabase 数据库初始化脚本
-- 在 Supabase Dashboard -> SQL Editor 中完整执行一次。

create table if not exists public.votes (
  user_id uuid primary key references auth.users(id) on delete cascade,
  nickname text not null,
  restaurant_ids integer[] not null,
  updated_at timestamptz not null default now(),
  constraint nickname_not_blank check (length(trim(nickname)) > 0),
  constraint restaurant_ids_count check (cardinality(restaurant_ids) between 1 and 3),
  constraint restaurant_ids_valid check (
    restaurant_ids <@ array[1,2,3,4,5,6,7,8,9]::integer[]
  )
);

alter table public.votes enable row level security;

drop policy if exists "Anyone authenticated can read votes" on public.votes;
create policy "Anyone authenticated can read votes"
  on public.votes for select
  to authenticated
  using (true);

drop policy if exists "Users can insert their own vote" on public.votes;
create policy "Users can insert their own vote"
  on public.votes for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users can update their own vote" on public.votes;
create policy "Users can update their own vote"
  on public.votes for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

grant select, insert, update on public.votes to authenticated;

-- Supabase Dashboard -> Database -> Replication 中启用 votes 表的 Realtime，
-- 以便投票页面能实时刷新票数。
