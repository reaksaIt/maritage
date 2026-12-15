-- ===== បញ្ជីរួមសម្រាប់គ្រួសារ (Shared ledger) =====
-- ដំណើរការម្ដងគត់ ក្នុង Supabase › SQL Editor › Run

-- 1) បញ្ជី (ledger) មួយ ក្នុងម្ចាស់ម្នាក់ (រក្សាប្រវត្តិរូប ឈ្មោះកូនកំលោះ/កូនក្រមុំ រូប Cover ផង)
create table if not exists public.ledgers (
  id uuid primary key default gen_random_uuid(),
  owner uuid not null unique default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- 2) សមាជិកដែលត្រូវបានអញ្ជើញតាមអ៊ីមែល
create table if not exists public.ledger_members (
  ledger_id uuid not null references public.ledgers(id) on delete cascade,
  email text not null check (email = lower(email)),
  role text not null default 'editor',
  added_at timestamptz not null default now(),
  primary key (ledger_id, email)
);

-- 3) ភ្ជាប់ចំណងដៃនីមួយៗ ទៅនឹងបញ្ជី
alter table public.gifts add column if not exists ledger_id uuid references public.ledgers(id) on delete cascade;
create index if not exists gifts_ledger_idx on public.gifts(ledger_id);

-- 4) មុខងារពិនិត្យសិទ្ធិ
create or replace function public.is_ledger_owner(l uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from ledgers where id = l and owner = auth.uid());
$$;
create or replace function public.is_ledger_member(l uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from ledgers where id = l and owner = auth.uid())
      or exists (select 1 from ledger_members where ledger_id = l and email = lower(coalesce(auth.jwt()->>'email','')));
$$;
grant execute on function public.is_ledger_owner(uuid), public.is_ledger_member(uuid) to authenticated;

-- 5) ផ្ទេរទិន្នន័យចាស់៖ បង្កើតបញ្ជីមួយសម្រាប់អ្នកប្រើម្នាក់ៗ ដែលមានទិន្នន័យរួចហើយ
insert into public.ledgers (owner, data)
select u.id, coalesce(p.data, '{}'::jsonb)
from (select user_id as id from public.gifts union select user_id from public.profiles) u
left join public.profiles p on p.user_id = u.id
where u.id is not null
on conflict (owner) do nothing;
update public.gifts g set ledger_id = l.id from public.ledgers l where l.owner = g.user_id and g.ledger_id is null;

-- 6) សិទ្ធិ (RLS)
alter table public.ledgers enable row level security;
alter table public.ledger_members enable row level security;
grant select, insert, update, delete on public.ledgers, public.ledger_members to authenticated;

drop policy if exists "own select" on public.gifts;
drop policy if exists "own insert" on public.gifts;
drop policy if exists "own update" on public.gifts;
drop policy if exists "own delete" on public.gifts;
drop policy if exists "ledger select" on public.gifts;
drop policy if exists "ledger insert" on public.gifts;
drop policy if exists "ledger update" on public.gifts;
drop policy if exists "ledger delete" on public.gifts;
-- សមាជិក៖ មើល បញ្ចូល កែ បាន | លុប៖ តែម្ចាស់
create policy "ledger select" on public.gifts for select to authenticated using (public.is_ledger_member(ledger_id));
create policy "ledger insert" on public.gifts for insert to authenticated with check (public.is_ledger_member(ledger_id));
create policy "ledger update" on public.gifts for update to authenticated using (public.is_ledger_member(ledger_id)) with check (public.is_ledger_member(ledger_id));
create policy "ledger delete" on public.gifts for delete to authenticated using (public.is_ledger_owner(ledger_id));

drop policy if exists "ledgers select" on public.ledgers;
drop policy if exists "ledgers insert" on public.ledgers;
drop policy if exists "ledgers update" on public.ledgers;
drop policy if exists "ledgers delete" on public.ledgers;
create policy "ledgers select" on public.ledgers for select to authenticated using (public.is_ledger_member(id));
create policy "ledgers insert" on public.ledgers for insert to authenticated with check (owner = auth.uid());
create policy "ledgers update" on public.ledgers for update to authenticated using (owner = auth.uid()) with check (owner = auth.uid());
create policy "ledgers delete" on public.ledgers for delete to authenticated using (owner = auth.uid());

drop policy if exists "members select" on public.ledger_members;
drop policy if exists "members insert" on public.ledger_members;
drop policy if exists "members delete" on public.ledger_members;
create policy "members select" on public.ledger_members for select to authenticated using (public.is_ledger_member(ledger_id));
create policy "members insert" on public.ledger_members for insert to authenticated with check (public.is_ledger_owner(ledger_id));
create policy "members delete" on public.ledger_members for delete to authenticated using (public.is_ledger_owner(ledger_id) or email = lower(coalesce(auth.jwt()->>'email','')));

notify pgrst, 'reload schema';
