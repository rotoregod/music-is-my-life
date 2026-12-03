create table if not exists public.community_tracks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  mode text not null check (mode in ('motivation', 'workout', 'encouragement', 'wake-up')),
  title text not null check (char_length(title) between 1 and 160),
  video_id text not null check (video_id ~ '^[A-Za-z0-9_-]{11}$'),
  is_public boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists community_tracks_public_mode_created_idx
  on public.community_tracks (mode, created_at desc)
  where is_public;

alter table public.community_tracks enable row level security;

drop policy if exists "Public and own tracks are readable" on public.community_tracks;
create policy "Public and own tracks are readable"
  on public.community_tracks for select
  using (is_public or (select auth.uid()) = user_id);

drop policy if exists "Users can add own tracks" on public.community_tracks;
create policy "Users can add own tracks"
  on public.community_tracks for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can delete own tracks" on public.community_tracks;
create policy "Users can delete own tracks"
  on public.community_tracks for delete
  to authenticated
  using ((select auth.uid()) = user_id);

grant select on public.community_tracks to anon, authenticated;
grant insert, delete on public.community_tracks to authenticated;

create table if not exists public.banned_tracks (
  user_id uuid not null references auth.users (id) on delete cascade,
  video_id text not null check (video_id ~ '^[A-Za-z0-9_-]{11}$'),
  mode text not null check (mode in ('motivation', 'workout', 'encouragement', 'wake-up')),
  title text not null check (char_length(title) between 1 and 160),
  created_at timestamptz not null default now(),
  primary key (user_id, video_id)
);

alter table public.banned_tracks enable row level security;

drop policy if exists "Users can read own banned tracks" on public.banned_tracks;
create policy "Users can read own banned tracks"
  on public.banned_tracks for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can add own banned tracks" on public.banned_tracks;
create policy "Users can add own banned tracks"
  on public.banned_tracks for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can remove own banned tracks" on public.banned_tracks;
create policy "Users can remove own banned tracks"
  on public.banned_tracks for delete
  to authenticated
  using ((select auth.uid()) = user_id);

grant select, insert, delete on public.banned_tracks to authenticated;
