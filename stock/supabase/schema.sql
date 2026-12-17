-- EUPStock : schéma Supabase (PostgreSQL)
-- Accès sans compte : chaque requête doit porter l'en-tête x-stock-code.
-- Le code n'est stocké que sous forme d'empreinte SHA-256, dans un schéma non exposé par l'API.
-- Il est choisi une seule fois depuis l'appli (fonction definir_code), puis ne peut plus être remplacé par l'API.

create extension if not exists pgcrypto with schema extensions;

-- ---------- code d'accès ----------
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create table if not exists private.config (
  id int primary key default 1 check (id = 1),
  code_hash text not null
);

create or replace function public.code_ok() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from private.config c
    where c.code_hash = encode(extensions.digest(
      coalesce(current_setting('request.headers', true)::json ->> 'x-stock-code', ''), 'sha256'), 'hex')
  );
$$;

create or replace function public.code_defini() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from private.config);
$$;

create or replace function public.definir_code(code text) returns boolean
language plpgsql security definer set search_path = '' as $$
begin
  if exists (select 1 from private.config) then return false; end if;
  if code is null or length(code) < 6 then raise exception 'Code trop court (6 caractères minimum)'; end if;
  insert into private.config (id, code_hash) values (1, encode(extensions.digest(code, 'sha256'), 'hex'));
  return true;
end $$;

revoke all on function public.code_ok() from public;
revoke all on function public.code_defini() from public;
revoke all on function public.definir_code(text) from public;
grant execute on function public.code_ok() to anon, authenticated;
grant execute on function public.code_defini() to anon, authenticated;
grant execute on function public.definir_code(text) to anon, authenticated;

-- ---------- données ----------
create table if not exists public.produits (
  id text primary key,
  nom text not null,
  fournisseur text not null default '',
  categorie text not null default '',
  seuil int not null default 0,
  ean text unique,
  maj timestamptz not null default now()
);

create table if not exists public.unites (
  id text primary key,                 -- n° de série, ou « u-… » pour une boîte sans n° de série
  serial text not null default '',
  dev_eui text not null default '',
  produit_id text not null references public.produits(id) on delete cascade,
  statut text not null default 'stock' check (statut in ('stock','sorti','perdu')),
  ref text not null default '',
  destination text not null default '',
  entre_le timestamptz,
  sorti_le timestamptz,
  maj timestamptz not null default now()
);
create index if not exists unites_produit_statut on public.unites (produit_id, statut);

create table if not exists public.mouvements (
  id text primary key,
  type text not null check (type in ('reception','sortie','ajustement')),
  produit_id text,
  produit_nom text not null default '',
  serials text[] not null default '{}',
  qte int not null,
  ref text not null default '',
  destination text not null default '',
  motif text not null default '',
  par text not null default '',
  date timestamptz not null default now()
);
create index if not exists mouvements_date on public.mouvements (date desc);

-- début de DevEUI / ProfileID / début de n° -> produit (reconnaissance automatique)
create table if not exists public.apprentissage (
  cle text primary key,
  produit_id text not null default ''
);

-- ---------- règles d'accès : tout passe par le code ----------
do $$
declare t text;
begin
  foreach t in array array['produits','unites','mouvements','apprentissage'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists "acces par code" on public.%I', t);
    execute format('create policy "acces par code" on public.%I for all to anon, authenticated using (public.code_ok()) with check (public.code_ok())', t);
    execute format('grant select, insert, update, delete on public.%I to anon, authenticated', t);
  end loop;
end $$;
