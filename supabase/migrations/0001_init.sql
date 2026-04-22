-- ============================================================
-- 북트래커 초기 스키마
-- ============================================================

-- books: 카카오 API에서 가져온 책 정보 (공유 테이블)
create table books (
  id           uuid primary key default gen_random_uuid(),
  isbn         text unique not null,
  title        text not null,
  authors      text[] not null default '{}',
  publisher    text,
  thumbnail    text,
  contents     text,
  published_at text,
  created_at   timestamptz not null default now()
);

-- library_items: 유저별 독서 기록
create table library_items (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references auth.users(id) on delete cascade,
  book_id    uuid not null references books(id) on delete cascade,
  status     text not null check (status in ('wishlist', 'reading', 'completed')),
  rating     smallint check (rating between 1 and 5),
  memo       text,
  added_at   timestamptz not null default now(),
  started_at timestamptz,
  finished_at timestamptz,
  updated_at timestamptz not null default now(),
  unique (user_id, book_id)
);

-- quotes: 책에서 발췌한 인용문(필사)
create table quotes (
  id              uuid primary key default gen_random_uuid(),
  library_item_id uuid not null references library_items(id) on delete cascade,
  content         text not null,
  page            integer,
  created_at      timestamptz not null default now()
);

-- ============================================================
-- updated_at 자동 갱신 트리거
-- ============================================================

create or replace function update_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

create trigger library_items_updated_at
  before update on library_items
  for each row execute function update_updated_at();

-- ============================================================
-- RLS (Row Level Security)
-- ============================================================

alter table books enable row level security;
alter table library_items enable row level security;
alter table quotes enable row level security;

-- books: 인증된 유저는 누구나 읽기 가능, 쓰기는 서버(service role)만
create policy "books_read" on books
  for select to authenticated using (true);

create policy "books_insert" on books
  for insert to authenticated with check (true);

-- library_items: 본인 것만 CRUD
create policy "library_items_select" on library_items
  for select to authenticated using (auth.uid() = user_id);

create policy "library_items_insert" on library_items
  for insert to authenticated with check (auth.uid() = user_id);

create policy "library_items_update" on library_items
  for update to authenticated using (auth.uid() = user_id);

create policy "library_items_delete" on library_items
  for delete to authenticated using (auth.uid() = user_id);

-- quotes: library_item 소유자만 CRUD
create policy "quotes_select" on quotes
  for select to authenticated
  using (
    exists (
      select 1 from library_items
      where library_items.id = quotes.library_item_id
        and library_items.user_id = auth.uid()
    )
  );

create policy "quotes_insert" on quotes
  for insert to authenticated
  with check (
    exists (
      select 1 from library_items
      where library_items.id = quotes.library_item_id
        and library_items.user_id = auth.uid()
    )
  );

create policy "quotes_update" on quotes
  for update to authenticated
  using (
    exists (
      select 1 from library_items
      where library_items.id = quotes.library_item_id
        and library_items.user_id = auth.uid()
    )
  );

create policy "quotes_delete" on quotes
  for delete to authenticated
  using (
    exists (
      select 1 from library_items
      where library_items.id = quotes.library_item_id
        and library_items.user_id = auth.uid()
    )
  );
