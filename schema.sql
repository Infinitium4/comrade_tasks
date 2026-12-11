-- Mon planning : à coller dans Supabase > SQL Editor > New query, puis "Run"

-- Tables
create table if not exists public.tasks (
  id         text primary key,
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title      text not null,
  date       text not null default '',      -- 'AAAA-MM-JJ' ou vide
  cat        text not null default '',      -- cours / stage / taf / perso
  doc        text not null default '',      -- id du doc lié
  done       boolean not null default false,
  created    bigint not null
);

create table if not exists public.docs (
  id         text primary key,
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title      text not null default '',
  body       text not null default '',
  created    bigint not null,
  updated    bigint not null
);

create index if not exists tasks_user_idx on public.tasks(user_id);
create index if not exists docs_user_idx  on public.docs(user_id);

-- Sécurité : chacun ne voit et ne modifie que ses lignes
alter table public.tasks enable row level security;
alter table public.docs  enable row level security;

create policy "mes taches" on public.tasks for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "mes docs" on public.docs for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

-- Temps réel : une modif sur le tel apparaît direct sur le PC
alter publication supabase_realtime add table public.tasks, public.docs;

-- Ping pour la GitHub Action (évite la mise en pause). Renvoie juste un nombre.
create or replace function public.ping() returns bigint
language sql security definer set search_path = '' as $$
  select count(*) from public.tasks;
$$;
revoke all on function public.ping() from public;
grant execute on function public.ping() to anon, authenticated;

-- ===== Coffre à mots de passe =====
-- Tout est chiffré dans le navigateur (AES-GCM, clé dérivée du mot de passe maître).
-- La base ne stocke que du texte chiffré : ni Supabase ni toi en SQL ne pouvez lire les mots de passe.
create table if not exists public.vault_meta (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  salt    text not null,
  iter    int  not null,
  iv      text not null,
  ct      text not null
);
create table if not exists public.secrets (
  id       text primary key,
  user_id  uuid not null default auth.uid() references auth.users(id) on delete cascade,
  iv       text not null,
  ct       text not null,
  created  bigint not null,
  updated  bigint not null
);
create index if not exists secrets_user_idx on public.secrets(user_id);

alter table public.vault_meta enable row level security;
alter table public.secrets    enable row level security;

create policy "mon coffre" on public.vault_meta for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "mes secrets" on public.secrets for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

alter publication supabase_realtime add table public.secrets;

-- ===== Mise à jour : dossiers pour les docs =====
-- À lancer une fois si ta base existe déjà (sans risque si relancé).
alter table public.docs add column if not exists tag text not null default '';
