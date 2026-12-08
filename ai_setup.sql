-- دكاني · تفعيل المساعد الذكي (Gemini) — الصق هذا كاملاً في Supabase > SQL Editor (في استعلام جديد +) ثم Run
-- بدون أي تعديل: الكود ينشئ جدول الإعدادات فقط، والمفتاح يوضع بعد ذلك من لوحة الإدارة في الموقع
create table if not exists settings (key text primary key, value text);
alter table settings enable row level security;
drop policy if exists "settings_public_read" on settings;
create policy "settings_public_read" on settings for select using (true);
drop policy if exists "settings_admin_write" on settings;
create policy "settings_admin_write" on settings for all to authenticated using (true) with check (true);
