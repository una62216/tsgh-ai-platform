-- 三軍總醫院人工智慧環境建置平台：正式版後端 schema
-- 在 Supabase SQL Editor 執行。執行後請關閉公開註冊，
-- 並在 Auth 後台建立管理員帳號，再把 user id 加入 public.admins。

create extension if not exists pgcrypto;

create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text not null unique,
  role text not null default 'admin' check (role in ('admin','editor')),
  created_at timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.admins where user_id = auth.uid()
  );
$$;

create table if not exists public.announcements (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 200),
  body text not null default '' check (char_length(body) <= 10000),
  category text not null default '公告' check (char_length(category) <= 50),
  is_visible boolean not null default true,
  published_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.sessions (
  id uuid primary key default gen_random_uuid(),
  session_date date not null,
  start_time time not null default '12:00',
  end_time time not null default '13:00',
  venue text not null default '第二演講廳' check (char_length(venue) <= 100),
  lecturer_name text check (char_length(lecturer_name) <= 100),
  lecturer_unit text check (char_length(lecturer_unit) <= 100),
  article_title text check (char_length(article_title) <= 500),
  needs_lecturer boolean not null default true,
  is_visible boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.articles (
  id uuid primary key default gen_random_uuid(),
  roc_year integer not null check (roc_year between 100 and 200),
  session_date date,
  journal text check (char_length(journal) <= 200),
  title text not null check (char_length(title) between 1 and 1000),
  lecturer_name text check (char_length(lecturer_name) <= 100),
  lecturer_unit text check (char_length(lecturer_unit) <= 100),
  article_url text check (char_length(article_url) <= 1000),
  is_candidate boolean not null default false,
  is_visible boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.discussion_posts (
  id uuid primary key default gen_random_uuid(),
  category text not null check (char_length(category) between 1 and 100),
  title text not null check (char_length(title) between 1 and 200),
  summary text not null check (char_length(summary) between 1 and 300),
  author_name text not null check (char_length(author_name) between 1 and 100),
  author_unit text not null check (char_length(author_unit) between 1 and 100),
  contact_ext text check (char_length(contact_ext) <= 20),
  preferred_time text check (char_length(preferred_time) <= 100),
  urgency text not null default '一般' check (urgency in ('一般','較急','緊急')),
  status text not null default 'visible' check (status in ('visible','hidden','deleted')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.discussion_replies (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.discussion_posts(id) on delete cascade,
  author_name text not null check (char_length(author_name) between 1 and 100),
  contact_ext text check (char_length(contact_ext) <= 20),
  body text not null check (char_length(body) between 1 and 3000),
  status text not null default 'visible' check (status in ('visible','hidden','deleted')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 私密：講師報名（含 LINE ID），訪客只能新增、不能讀取
create table if not exists public.lecturer_applications (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 100),
  unit text not null check (char_length(unit) between 1 and 100),
  title text check (char_length(title) <= 100),
  contact_ext text check (char_length(contact_ext) <= 20),
  line_id text check (char_length(line_id) <= 100),
  email text check (char_length(email) <= 200),
  apply_type text not null check (apply_type in ('正式申請','先列候補')),
  preferred_session text not null check (char_length(preferred_session) <= 200),
  backup_session text check (char_length(backup_session) <= 200),
  article_title text check (char_length(article_title) <= 1000),
  journal text check (char_length(journal) <= 200),
  article_url text check (char_length(article_url) <= 1000),
  note text check (char_length(note) <= 5000),
  review_status text not null default '待本中心審核'
    check (review_status in ('待本中心審核','已核准','列候補','不採用')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 私密：提需求完整詳細內容，訪客只能新增、不能讀取
create table if not exists public.requirement_details (
  id uuid primary key default gen_random_uuid(),
  post_id uuid references public.discussion_posts(id) on delete set null,
  category text not null check (char_length(category) between 1 and 100),
  title text not null check (char_length(title) between 1 and 200),
  author_name text not null check (char_length(author_name) between 1 and 100),
  author_unit text not null check (char_length(author_unit) between 1 and 100),
  contact_ext text check (char_length(contact_ext) <= 20),
  preferred_time text check (char_length(preferred_time) <= 100),
  urgency text not null default '一般' check (urgency in ('一般','較急','緊急')),
  summary text not null check (char_length(summary) between 1 and 300),
  detail text not null check (char_length(detail) between 1 and 10000),
  handling_status text not null default '待處理'
    check (handling_status in ('待處理','處理中','已完成')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.admins enable row level security;
alter table public.announcements enable row level security;
alter table public.sessions enable row level security;
alter table public.articles enable row level security;
alter table public.discussion_posts enable row level security;
alter table public.discussion_replies enable row level security;
alter table public.lecturer_applications enable row level security;
alter table public.requirement_details enable row level security;

-- 管理員名單：只有管理員可讀寫
create policy "admins manage admins" on public.admins
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- 公開內容：訪客讀可見項目，管理員全權管理
create policy "public read announcements" on public.announcements
  for select to anon, authenticated using (is_visible or public.is_admin());
create policy "admins manage announcements" on public.announcements
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "public read sessions" on public.sessions
  for select to anon, authenticated using (is_visible or public.is_admin());
create policy "admins manage sessions" on public.sessions
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "public read articles" on public.articles
  for select to anon, authenticated using (is_visible or public.is_admin());
create policy "admins manage articles" on public.articles
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- 討論：訪客可新增與讀取可見內容；修改／隱藏／刪除僅管理員
create policy "public read posts" on public.discussion_posts
  for select to anon, authenticated using (status = 'visible' or public.is_admin());
create policy "public insert posts" on public.discussion_posts
  for insert to anon, authenticated with check (status = 'visible');
create policy "admins manage posts" on public.discussion_posts
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "public read replies" on public.discussion_replies
  for select to anon, authenticated using (status = 'visible' or public.is_admin());
create policy "public insert replies" on public.discussion_replies
  for insert to anon, authenticated with check (status = 'visible');
create policy "admins manage replies" on public.discussion_replies
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- 私密表單：訪客只能新增；讀取／更新／刪除僅管理員
create policy "public insert lecturer applications" on public.lecturer_applications
  for insert to anon, authenticated with check (review_status = '待本中心審核');
create policy "admins manage lecturer applications" on public.lecturer_applications
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "public insert requirement details" on public.requirement_details
  for insert to anon, authenticated with check (handling_status = '待處理');
create policy "admins manage requirement details" on public.requirement_details
  for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Data API 權限（RLS 仍會逐列控管；私密表只給 anon 新增、不給讀取）
grant usage on schema public to anon, authenticated;
grant select on public.announcements, public.sessions, public.articles to anon, authenticated;
grant select, insert on public.discussion_posts, public.discussion_replies to anon, authenticated;
grant insert on public.lecturer_applications, public.requirement_details to anon, authenticated;
grant select, insert, update, delete on public.admins, public.announcements, public.sessions,
  public.articles, public.discussion_posts, public.discussion_replies,
  public.lecturer_applications, public.requirement_details to authenticated;
