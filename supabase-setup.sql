-- ════════════════════════════════════════════════════════════════
--  НАЛАШТУВАННЯ SUPABASE ДЛЯ «МІЙ СЛОВНИК»
-- ════════════════════════════════════════════════════════════════
--
--  Що зробити (один раз, ~5 хвилин):
--
--  1. Зайди на https://supabase.com → Sign in (можна через GitHub) →
--     New project. Дай назву, придумай пароль до бази, обери регіон
--     (напр. Frankfurt/EU). Зачекай ~1–2 хв, поки проєкт створиться.
--
--  2. Відкрий зліва "SQL Editor" → New query → встав УВЕСЬ цей файл →
--     натисни Run. Має зʼявитися "Success".
--
--  3. (Для зручності) Authentication → зліва "Sign In / Providers" →
--     Email → вимкни "Confirm email" і збережи. Тоді реєстрація
--     спрацює одразу, без підтвердження поштою. Якщо лишиш увімкненим —
--     після реєстрації треба підтвердити лист і лише потім увійти.
--
--  4. Settings (⚙) → "API keys" / "Data API":
--       • Project URL        → встав у index.html у SUPABASE_URL
--       • anon / public key   → встав у index.html у SUPABASE_ANON_KEY
--     (anon-ключ публічний — його безпечно тримати в коді сторінки,
--      бо доступ до даних обмежено політиками RLS нижче.)
--
--  Готово. Відкрий застосунок, зареєструйся по email+пароль, і твій
--  словник синхронізуватиметься між усіма пристроями, де ти увійдеш.
-- ════════════════════════════════════════════════════════════════

-- Таблиця слів. id = нормалізоване слово-джерело (нижній регістр),
-- тож одне й те саме слово з різних пристроїв не дублюється.
create table if not exists public.words (
  user_id    uuid   not null references auth.users (id) on delete cascade,
  id         text   not null,
  da         text   not null,
  uk         text   not null,
  box        int    not null default 1,
  due        bigint not null default 0,
  created    bigint not null default 0,
  updated_at bigint not null default 0,
  primary key (user_id, id)
);

-- Row Level Security: кожен бачить і змінює ЛИШЕ свої рядки.
alter table public.words enable row level security;

drop policy if exists "words_select_own" on public.words;
drop policy if exists "words_insert_own" on public.words;
drop policy if exists "words_update_own" on public.words;
drop policy if exists "words_delete_own" on public.words;

create policy "words_select_own" on public.words
  for select using (auth.uid() = user_id);

create policy "words_insert_own" on public.words
  for insert with check (auth.uid() = user_id);

create policy "words_update_own" on public.words
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "words_delete_own" on public.words
  for delete using (auth.uid() = user_id);
