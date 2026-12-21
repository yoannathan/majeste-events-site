-- ============================================================================
-- MAJESTÉ EVENTS – LE VISIONNAIRE
-- Schéma PostgreSQL complet pour Supabase + Politiques RLS
-- Douala, Cameroun | L'excellence au service de vos événements
-- ============================================================================

create extension if not exists "pgcrypto";

-- 1. Types énumérés
create type user_role as enum ('super_admin', 'gestionnaire', 'commercial');

create type quote_status as enum (
  'nouvelle_demande',
  'en_cours_etude',
  'devis_envoye',
  'en_attente_confirmation',
  'accepte',
  'refuse',
  'termine'
);

create type reservation_status as enum (
  'en_attente',
  'confirmee',
  'modification_proposee',
  'annulee',
  'terminee'
);

-- 2. Profils administrateurs (liés à auth.users)
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null unique,
  role user_role not null default 'commercial',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3. Paramètres globaux du site (tout est configurable depuis l'administration)
create table public.site_settings (
  id integer primary key default 1 check (id = 1),
  company_name text not null default 'MAJESTÉ EVENTS',
  tagline text not null default 'Le Visionnaire',
  signature text not null default 'L''excellence au service de vos événements',
  slogan_footer text not null default 'Votre satisfaction, notre fierté — Chaque détail compte, chaque moment est précieux.',
  founder_name text not null default 'Sa Majesté Ghomsi',
  founder_bio text default '',
  about_story text default '',
  about_vision text default '',
  address text default 'Douala, Cameroun (adresse exacte à configurer)',
  hours text not null default 'Du Lundi au Dimanche',
  service_zones text not null default 'Douala, Yaoundé et région de l''Ouest (intervention possible dans les autres villes)',
  email_contact text default '',
  whatsapp_brice_name text not null default 'Ghomsi Brice',
  whatsapp_brice_phone text not null default '+237 696 79 84 25',
  whatsapp_charles_name text not null default 'Mbafack Charles',
  whatsapp_charles_phone text not null default '+237 687 38 41 81',
  social_facebook text default '',
  social_instagram text default '',
  social_tiktok text default '',
  social_youtube text default '',
  logo_url text default '',
  updated_at timestamptz not null default now()
);

-- 4. Prestations (A à G)
create table public.services (
  id uuid primary key default gen_random_uuid(),
  category_code text not null, -- A..G
  category_name text not null,
  slug text not null unique,
  name text not null,
  description text not null,
  included_items text[] not null default '{}',
  conditions text default '',
  price_fcfa numeric(12, 0), -- NULL = Sur devis (configurable)
  images text[] not null default '{}',
  video_url text default '',
  is_active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 5. Portfolio / Réalisations
create table public.portfolio_items (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text not null, -- Mariages, Anniversaires, Cérémonies officielles, Événements d'entreprise, Cérémonies funéraires, Décoration, Reportages audiovisuels
  city text default 'Douala',
  event_date date,
  description text not null,
  images text[] not null default '{}',
  video_url text default '',
  is_published boolean not null default true,
  is_featured boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 6. Témoignages clients (aucun témoignage fictif par défaut)
create table public.testimonials (
  id uuid primary key default gen_random_uuid(),
  client_name text not null,
  event_type text not null,
  city text default '',
  content text not null,
  is_published boolean not null default false,
  created_at timestamptz not null default now()
);

-- 7. Catalogue de location de matériel
create table public.equipment (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null,
  description text not null,
  daily_price_fcfa numeric(12, 0), -- NULL = Tarif à configurer
  total_quantity integer not null default 1 check (total_quantity >= 0),
  conditions text default '',
  images text[] not null default '{}',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 8. Clients (CRM)
create table public.clients (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  phone text not null,
  whatsapp text default '',
  email text default '',
  city text default '',
  status text not null default 'prospect', -- prospect | client_actif | vip | archive
  internal_notes text default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 9. Demandes de devis
create table public.quotes (
  id uuid primary key default gen_random_uuid(),
  reference_number text not null unique,
  client_id uuid references public.clients(id) on delete set null,
  client_name text not null,
  phone text not null,
  whatsapp text default '',
  email text default '',
  event_type text not null,
  event_date date,
  location text default '',
  city text not null default 'Douala',
  guest_count integer,
  estimated_budget text default '',
  requested_services text[] not null default '{}',
  description text not null,
  attachment_urls text[] not null default '{}',
  status quote_status not null default 'nouvelle_demande',
  quoted_amount_fcfa numeric(12, 0),
  internal_notes text default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 10. Réservations de prestations & matériel (toujours en attente de validation)
create table public.reservations (
  id uuid primary key default gen_random_uuid(),
  reference_number text not null unique,
  client_id uuid references public.clients(id) on delete set null,
  reservation_type text not null check (reservation_type in ('prestation', 'materiel')),
  service_id uuid references public.services(id) on delete set null,
  client_name text not null,
  phone text not null,
  email text default '',
  start_date date not null,
  end_date date not null check (end_date >= start_date),
  city text default 'Douala',
  notes text default '',
  estimated_total_fcfa numeric(12, 0),
  payment_method text default 'hors_ligne', -- hors_ligne | mtn_momo (futur) | orange_money (futur)
  status reservation_status not null default 'en_attente',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.reservation_items (
  id uuid primary key default gen_random_uuid(),
  reservation_id uuid not null references public.reservations(id) on delete cascade,
  equipment_id uuid not null references public.equipment(id) on delete restrict,
  quantity integer not null check (quantity > 0),
  unit_price_fcfa numeric(12, 0)
);

-- 11. Messages de contact
create table public.contact_messages (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  phone text not null,
  email text default '',
  subject text default '',
  message text not null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

-- 12. Notifications tableau de bord
create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  type text not null, -- quote | reservation | contact | status_change
  title text not null,
  message text not null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

-- 13. Fonction RPC de vérification de disponibilité anti-conflit
create or replace function public.check_equipment_availability(
  p_equipment_id uuid,
  p_start_date date,
  p_end_date date
)
returns integer
language plpgsql
security definer
as $$
declare
  v_total integer;
  v_reserved integer;
begin
  select total_quantity into v_total
  from public.equipment
  where id = p_equipment_id and is_active = true;

  if v_total is null then
    return 0;
  end if;

  select coalesce(sum(ri.quantity), 0) into v_reserved
  from public.reservation_items ri
  join public.reservations r on r.id = ri.reservation_id
  where ri.equipment_id = p_equipment_id
    and r.status in ('en_attente', 'confirmee', 'modification_proposee')
    and r.start_date <= p_end_date
    and r.end_date >= p_start_date;

  return greatest(0, v_total - v_reserved);
end;
$$;

-- 14. Fonction helper de rôle courant
create or replace function public.current_user_role()
returns user_role
language sql
stable
security definer
as $$
  select role from public.profiles where id = auth.uid() and is_active = true;
$$;

-- 15. Activation RLS sur toutes les tables
alter table public.profiles enable row level security;
alter table public.site_settings enable row level security;
alter table public.services enable row level security;
alter table public.portfolio_items enable row level security;
alter table public.testimonials enable row level security;
alter table public.equipment enable row level security;
alter table public.clients enable row level security;
alter table public.quotes enable row level security;
alter table public.reservations enable row level security;
alter table public.reservation_items enable row level security;
alter table public.contact_messages enable row level security;
alter table public.notifications enable row level security;

-- Lecture publique contrôlée
create policy "Public read settings" on public.site_settings for select using (true);
create policy "Public read active services" on public.services for select using (is_active = true or public.current_user_role() is not null);
create policy "Public read published portfolio" on public.portfolio_items for select using (is_published = true or public.current_user_role() is not null);
create policy "Public read published testimonials" on public.testimonials for select using (is_published = true or public.current_user_role() is not null);
create policy "Public read active equipment" on public.equipment for select using (is_active = true or public.current_user_role() is not null);

-- Soumission publique des formulaires (sans lecture publique des données privées)
create policy "Public insert quotes" on public.quotes for insert with check (true);
create policy "Public insert reservations" on public.reservations for insert with check (true);
create policy "Public insert reservation_items" on public.reservation_items for insert with check (true);
create policy "Public insert contact" on public.contact_messages for insert with check (true);

-- Gestion back-office selon les rôles
create policy "Staff read quotes" on public.quotes for select using (public.current_user_role() in ('super_admin', 'gestionnaire', 'commercial'));
create policy "Staff update quotes" on public.quotes for update using (public.current_user_role() in ('super_admin', 'gestionnaire', 'commercial'));
create policy "Admin delete quotes" on public.quotes for delete using (public.current_user_role() = 'super_admin');

create policy "Staff read reservations" on public.reservations for select using (public.current_user_role() in ('super_admin', 'gestionnaire', 'commercial'));
create policy "Manager update reservations" on public.reservations for update using (public.current_user_role() in ('super_admin', 'gestionnaire'));
create policy "Staff read clients" on public.clients for all using (public.current_user_role() in ('super_admin', 'gestionnaire', 'commercial'));
create policy "Manager write services" on public.services for all using (public.current_user_role() in ('super_admin', 'gestionnaire'));
create policy "Manager write portfolio" on public.portfolio_items for all using (public.current_user_role() in ('super_admin', 'gestionnaire'));
create policy "Manager write equipment" on public.equipment for all using (public.current_user_role() in ('super_admin', 'gestionnaire'));
create policy "Admin write settings" on public.site_settings for all using (public.current_user_role() = 'super_admin');
create policy "Admin manage profiles" on public.profiles for all using (public.current_user_role() = 'super_admin' or id = auth.uid());
create policy "Staff read notifications" on public.notifications for all using (public.current_user_role() in ('super_admin', 'gestionnaire', 'commercial'));
create policy "Staff read contact_messages" on public.contact_messages for all using (public.current_user_role() in ('super_admin', 'gestionnaire', 'commercial'));
