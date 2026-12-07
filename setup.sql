-- دكاني · DOKKANI — الصق هذا كاملاً في Supabase > SQL Editor > New query ثم Run
create table public.profiles (
 id uuid primary key references auth.users on delete cascade,
 email text,
 subscription_until date not null default current_date,
 is_admin boolean not null default false,
 created_at timestamptz default now()
);
create table public.codes (
 code text primary key,
 months int not null,
 used_by uuid references auth.users,
 used_at timestamptz,
 created_at timestamptz default now()
);
create table public.stores (
 id uuid primary key default gen_random_uuid(),
 user_id uuid references auth.users on delete cascade,
 slug text unique not null,
 name text,
 data jsonb not null,
 created_at timestamptz default now(),
 updated_at timestamptz default now()
);
alter table public.profiles enable row level security;
alter table public.codes enable row level security;
alter table public.stores enable row level security;
create policy "own profile" on public.profiles for select using (auth.uid()=id);
create policy "own stores" on public.stores for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
create policy "public read stores" on public.stores for select using (true);

create or replace function public.redeem_code(p_code text) returns date
language plpgsql security definer as $$
declare c record; new_until date; cur date;
begin
 select * into c from public.codes where code=upper(p_code) and used_by is null for update;
 if not found then raise exception 'الكود غير صالح أو مستعمل من قبل'; end if;
 select subscription_until into cur from public.profiles where id=auth.uid();
 new_until := greatest(current_date, cur) + (c.months || ' months')::interval;
 update public.profiles set subscription_until=new_until where id=auth.uid();
 update public.codes set used_by=auth.uid(), used_at=now() where code=c.code;
 return new_until;
end $$;

create or replace function public.is_admin() returns boolean
language sql stable security definer as
$$ select coalesce((select is_admin from public.profiles where id=auth.uid()),false) $$;

create or replace function public.admin_create_code(p_months int) returns text
language plpgsql security definer as $$
declare c text;
begin
 if not public.is_admin() then raise exception 'غير مسموح'; end if;
 c := 'DK-' || upper(substr(md5(random()::text||clock_timestamp()::text),1,8));
 insert into public.codes(code,months) values (c,p_months);
 return c;
end $$;

create or replace function public.admin_extend(p_user uuid, p_months int) returns void
language plpgsql security definer as $$
begin
 if not public.is_admin() then raise exception 'غير مسموح'; end if;
 update public.profiles set subscription_until = greatest(current_date, subscription_until) + (p_months||' months')::interval where id=p_user;
end $$;

create or replace function public.admin_list_users() returns table(id uuid,email text,subscription_until date)
language sql security definer as $$
 select id,email,subscription_until from public.profiles order by created_at desc
$$;

create or replace function public.admin_list_codes() returns table(code text,months int,used_by uuid,used_at timestamptz)
language sql security definer as $$
 select code,months,used_by,used_at from public.codes order by created_at desc
$$;

create or replace function public.handle_new_user() returns trigger
language plpgsql security definer as $$
begin
 insert into public.profiles(id,email) values (new.id,new.email);
 return new;
end $$;
create trigger on_auth_user_created after insert on auth.users
for each row execute function public.handle_new_user();

-- اجعل حسابك مديراً (غيّر البريد إن لزم):
update public.profiles set is_admin=true where email='menadlarbi10@gmail.com';

create table public.orders (
 id bigint generated always as identity primary key,
 slug text not null,
 payload jsonb not null,
 suspicious boolean default false,
 created_at timestamptz default now()
);
alter table public.orders enable row level security;
create policy "anon insert orders" on public.orders for insert to anon,authenticated with check (true);
create policy "owner read orders" on public.orders for select to authenticated using (exists(select 1 from public.stores s where s.slug=orders.slug and s.user_id=auth.uid()));
