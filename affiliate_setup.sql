-- دكاني · التسويق بالعمولة — الصق هذا كاملاً في Supabase > SQL Editor > New query ثم Run
create table public.referrals (
  id bigint generated always as identity primary key,
  code text not null,
  email text,
  plan text,
  created_at timestamptz default now()
);
alter table public.referrals enable row level security;
create policy "anon insert referrals" on public.referrals for insert to anon,authenticated with check (true);
create policy "admin read referrals" on public.referrals for select using (public.is_admin());
