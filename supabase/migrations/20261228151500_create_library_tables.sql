-- Kullanıcının listeleri: favoriler, izlenecekler ve geçmiş.
create table public.saved_movies (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  list text not null check (list in ('favorites', 'watchlist', 'history')),
  movie_id integer not null,
  movie jsonb not null,
  added_at timestamptz not null default now(),
  primary key (user_id, list, movie_id)
);

-- Kullanıcının filmlere verdiği puan ve notlar.
create table public.movie_reviews (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  movie_id integer not null,
  movie jsonb not null,
  rating smallint not null check (rating between 1 and 10),
  note text not null default '' check (char_length(note) <= 500),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, movie_id)
);

-- Tablolara yalnızca giriş yapmış kullanıcılar ulaşabilir.
revoke all on public.saved_movies, public.movie_reviews from anon, authenticated;
grant select, insert, update, delete
  on public.saved_movies, public.movie_reviews to authenticated;

-- RLS: herkes yalnızca kendi satırlarını görür ve değiştirir.
alter table public.saved_movies enable row level security;
alter table public.movie_reviews enable row level security;

create policy "Kendi listesini yonetir" on public.saved_movies
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Kendi puanlarini yonetir" on public.movie_reviews
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
