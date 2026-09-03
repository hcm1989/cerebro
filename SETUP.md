# Cerebro v0.5 — Supabase setup

Unsigned-in Cerebro stays local (Hive only). Family sharing needs one Supabase project. Email/password only — no magic link, no Firebase.

## 1. Create a project

1. Open [https://supabase.com/dashboard](https://supabase.com/dashboard) and create a project.
2. Wait until the database is ready.
3. **Authentication → Providers → Email**: enable Email. Disable magic link / OTP for v0.5.
4. **Authentication → Providers → Email → Confirm email**: turn **off** while testing two devices (otherwise sign-up has no session until the inbox is confirmed).
5. Copy **Project Settings → API**:
   - Project URL → `SUPABASE_URL`
   - `anon` `public` key → `SUPABASE_ANON_KEY`  
   Never put these keys in widgets. They go through `--dart-define` only (`lib/config/supabase_config.dart`).

## 2. SQL (tables, uniqueness, RLS)

Run this in **SQL Editor**. Last write wins on `records.updated_at`. Never duplicate `record_id` + `collection` inside a family.

```sql
create extension if not exists "pgcrypto";

create table if not exists public.families (
  id uuid primary key default gen_random_uuid(),
  name text not null default '',
  invite_code text not null,
  owner_user_id uuid not null,
  baby_profile_id text not null default 'current',
  created_at timestamptz not null default now()
);

create unique index if not exists families_invite_code_uidx
  on public.families (invite_code);

create table if not exists public.family_members (
  family_id uuid not null references public.families (id) on delete cascade,
  user_id uuid not null,
  display_name text not null default '',
  role text not null default 'member',
  created_at timestamptz not null default now(),
  primary key (family_id, user_id)
);

create table if not exists public.records (
  family_id uuid not null references public.families (id) on delete cascade,
  collection text not null,
  record_id text not null,
  updated_at timestamptz not null,
  created_by text not null default '',
  created_by_name text not null default '',
  payload jsonb not null default '{}'::jsonb,
  deleted boolean not null default false,
  primary key (family_id, collection, record_id)
);

create index if not exists records_family_updated_idx
  on public.records (family_id, updated_at);

alter table public.families enable row level security;
alter table public.family_members enable row level security;
alter table public.records enable row level security;

create or replace function public.is_family_member(fid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.family_members
    where family_id = fid and user_id = auth.uid()
  );
$$;

grant execute on function public.is_family_member(uuid) to authenticated;

-- Families: owner inserts; members (and invite lookup) can read.
create policy families_insert on public.families
  for insert to authenticated
  with check (owner_user_id = auth.uid());

create policy families_select on public.families
  for select to authenticated
  using (
    public.is_family_member(id)
    or true
  );

create policy families_update on public.families
  for update to authenticated
  using (owner_user_id = auth.uid())
  with check (owner_user_id = auth.uid());

create policy families_delete on public.families
  for delete to authenticated
  using (owner_user_id = auth.uid());

-- Members: users insert themselves; members of that family can read;
-- owner can delete others.
create policy family_members_insert on public.family_members
  for insert to authenticated
  with check (user_id = auth.uid());

create policy family_members_select on public.family_members
  for select to authenticated
  using (public.is_family_member(family_id));

create policy family_members_update on public.family_members
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy family_members_delete on public.family_members
  for delete to authenticated
  using (
    exists (
      select 1 from public.families f
      where f.id = family_id and f.owner_user_id = auth.uid()
    )
    and user_id <> auth.uid()
  );

-- Records: only members of family_id.
create policy records_member_all on public.records
  for all to authenticated
  using (public.is_family_member(family_id))
  with check (public.is_family_member(family_id));
```

`families_select … or true` lets a signed-in user look up a family by invite code before joining. Treat invite codes as secrets.

Collections stored in `records.collection`:

`feeding`, `sleep`, `diaper`, `weight`, `height`, `water`, `notes`, `symptom`, `medication`, `milestone`, `vaccine`, `appointment`, `mother_meal`, `mother_water`, `mother_walk`, `mother_sleep`, `baby_profile`.

`mother_walk` is the **saved** walk (totals + sampled points). GPS is not live-streamed.

## 3. Realtime on `records`

1. **Database → Replication** (or **Realtime → Tables**): enable the `records` table.
2. SQL:

```sql
alter table public.records replica identity full;

alter publication supabase_realtime add table public.records;
```

Ignore the error if `records` is already in the publication.

## 4. Run the app with dart-define

Never hardcode the service_role key. Anon/publishable key only. From the repo root:

```bash
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

Gitignored file (same keys): copy `supabase.env.json.example` to `supabase.env.json`, then:

```bash
flutter run --dart-define-from-file=supabase.env.json
```

On this machine the SDK may be `D:\Users\develop\flutter\bin\flutter.bat`.

Without dart-defines the app stays unsigned-in and local-only (Hive).

## 5. Two-user test (A creates, B joins, offline feeding, sleep on A)

Use two devices or two emulators (different Hive files). Confirm email must be off.

1. **A** signs up (Home → Account / Welcome) with email+password and a display name.
2. **A** opens Family → Create family. Copy the 8-character invite code.
3. **B** signs up with a different email, Family → Join family, pastes the code. Both screens list A (owner) and B (member).
4. Put **B** in airplane mode. Home chip: **Sem rede (local)** / Offline (local). Log a **Feeding**. It saves to Hive on B only.
5. Turn B’s network back on. Chip: **A sincronizar...** then **Sincronizado**. On **A**, the same feeding appears on History (author = B’s name).
6. On **B**, log a **Sleep**. On **A**, History shows that sleep (author = B). Last write on `updated_at` wins; the same `record_id` is never duplicated.
7. Optional: on B, finish a mother **walk**. A receives the saved record (distance, duration, sampled points) — not a live GPS stream.

Unsigned-in Home still logs Feeding locally. Four tabs only. Local reminders stay on-device (no FCM in v0.5).
