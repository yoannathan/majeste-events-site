# Documentation Technique & Déploiement — MAJESTÉ EVENTS (Le Visionnaire)

## 1. Architecture cible de production
- **Frontend** : Next.js (App Router), React, TypeScript, Tailwind CSS
- **Backend & Base de données** : Supabase (PostgreSQL, Supabase Auth, Supabase Storage, Row Level Security)
- **Paiements futurs (Roadmap)** : Intégration MTN MoMo & Orange Money Cameroun après validation commerciale des prestataires API.
- **Hébergement recommandé** : Vercel (frontend Next.js) + Supabase Cloud (base PostgreSQL + Auth + Storage).

## 2. Identité de marque & Direction artistique
- Or principal : `#C89A35`
- Or champagne : `#E4C987`
- Noir profond : `#151515`
- Blanc ivoire : `#FAF8F3`
- Beige élégant : `#EDE4D5`
- Typographies : `Cormorant Garamond` / `Playfair Display` (titres), `Inter` / `Manrope` (corps), `Great Vibes` (accent décoratif modéré).

## 3. Sécurité & Contrôle d’accès (RBAC + RLS)
Trois rôles applicatifs sont prévus dans `public.profiles` :
1. **`super_admin`** : accès intégral (paramètres du site, utilisateurs, suppressions, contenus, devis, réservations).
2. **`gestionnaire`** : gestion des prestations, portfolio, équipements, réservations, devis et clients.
3. **`commercial`** : consultation et suivi des demandes de devis, contacts et fiches clients.

Toutes les tables sensibles (`quotes`, `reservations`, `clients`, `contact_messages`, `notifications`, `profiles`) sont protégées par des politiques **Row Level Security (RLS)**. Les visiteurs publics ne peuvent jamais lire les données privées d'autres clients.

## 4. Gestion des conflits de location
La fonction RPC PostgreSQL `check_equipment_availability(p_equipment_id, p_start_date, p_end_date)` calcule en temps réel la quantité disponible en soustrayant les réservations actives chevauchantes (`en_attente`, `confirmee`, `modification_proposee`). Toute réservation reste **en attente de validation manuelle** par MAJESTÉ EVENTS.

## 5. Procédure de déploiement
1. Créer un projet sur **Supabase** et exécuter `supabase/schema.sql` dans l’éditeur SQL.
2. Créer les buckets **Supabase Storage** : `public-media` (public) et `quote-attachments` (privé).
3. Configurer les variables d’environnement Next.js :
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`
   - `SUPABASE_SERVICE_ROLE_KEY` (serveur uniquement, jamais exposée côté client)
   - `RESEND_API_KEY` (optionnel, notifications e-mail)
4. Créer le premier compte Super Administrateur via Supabase Auth puis insérer son rôle `super_admin` dans `public.profiles`.
5. Déployer le dépôt sur **Vercel** et connecter le domaine officiel.
6. Activer **Google Search Console**, soumettre `sitemap.xml` et vérifier `robots.txt`.

## 6. Mots-clés SEO ciblés
- Organisation événementielle Douala
- Wedding planner Cameroun
- Décoration mariage Douala
- Location matériel événementiel Douala
- Service traiteur Douala
- Sonorisation événementielle Cameroun
- Photographe événementiel Douala
