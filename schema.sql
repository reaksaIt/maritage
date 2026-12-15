-- ចម្លងទាំងអស់នេះ ទៅដាក់ក្នុង Supabase › SQL Editor › Run
create table if not exists public.gifts (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists gifts_user_idx on public.gifts(user_id);

alter table public.gifts enable row level security;

-- ផ្តល់សិទ្ធិឲ្យអ្នកប្រើដែលបានចូលគណនី (RLS ខាងក្រោមកំណត់ឲ្យឃើញតែទិន្នន័យខ្លួនឯង)
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.gifts to authenticated;

-- អ្នកប្រើម្នាក់ៗ ឃើញ និងកែបានតែទិន្នន័យរបស់ខ្លួនប៉ុណ្ណោះ
create policy "own select" on public.gifts for select to authenticated using (user_id = auth.uid());
create policy "own insert" on public.gifts for insert to authenticated with check (user_id = auth.uid());
create policy "own update" on public.gifts for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own delete" on public.gifts for delete to authenticated using (user_id = auth.uid());

create or replace function public.touch_updated_at() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;
drop trigger if exists gifts_touch on public.gifts;
create trigger gifts_touch before update on public.gifts for each row execute function public.touch_updated_at();

-- ឲ្យ API ផ្ទុកការកំណត់ថ្មីភ្លាមៗ
notify pgrst, 'reload schema';

-- ===== ប្រវត្តិរូប (ឈ្មោះកូនកំលោះ/កូនក្រមុំ ថ្ងៃរៀបការ រូបប្រវត្តិរូប និងរូប Cover) =====
create table if not exists public.profiles (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
grant select, insert, update, delete on public.profiles to authenticated;
create policy "own profile select" on public.profiles for select to authenticated using (user_id = auth.uid());
create policy "own profile insert" on public.profiles for insert to authenticated with check (user_id = auth.uid());
create policy "own profile update" on public.profiles for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own profile delete" on public.profiles for delete to authenticated using (user_id = auth.uid());
notify pgrst, 'reload schema';
