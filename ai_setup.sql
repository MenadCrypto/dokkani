-- دكاني · تفعيل المساعد الذكي (Gemini) — الصق هذا كاملاً في Supabase > SQL Editor > New query ثم Run
-- الخطوة الوحيدة المطلوبة منك: في السطر المعلَّم أدناه، امسح "ضع-المفتاح-هنا" وضع مفتاحك بين علامتي الاقتباس
-- نفّذه مرة واحدة فقط بعد وضع المفتاح (للتغيير لاحقاً: ضع المفتاح الجديد ونفّذ من جديد)
create table if not exists settings (key text primary key, value text);
alter table settings enable row level security;
drop policy if exists "settings_public_read" on settings;
create policy "settings_public_read" on settings for select using (true);
insert into settings(key,value) values('aiKey','ضع-المفتاح-هنا')
on conflict(key) do update set value=excluded.value;
