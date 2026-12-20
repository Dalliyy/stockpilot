# StockPilot

Application web de gestion de stock : React, Vite et Supabase.

## Lancer en local
1. Installer Node.js 20 ou plus récent.
2. `npm install`
3. Copier `.env.example` vers `.env`.
4. Renseigner `VITE_SUPABASE_URL` et `VITE_SUPABASE_ANON_KEY` avec la clé publishable Supabase (jamais `service_role`).
5. `npm run dev`.

## Fonctionnalités présentes dans le starter
- Authentification Supabase (inscription / connexion).
- Création et sélection d'entreprise.
- Dashboard avec indicateurs, activité récente et alertes de seuil.
- CRUD de base des produits et fournisseurs.
- Entrées / sorties de stock historisées.
- Base multi-entreprises protégée par RLS.

## Base Supabase utilisée
Projet connecté : `stockpilot`.
Tables : `profiles`, `companies`, `company_members`, `products`, `inventory_movements`, `orders`, `order_items`, `suppliers`.

La fonction SQL `create_stock_order(p_company_id, p_customer_name, p_items)` enregistre une commande de vente, vérifie les stocks, décrémente les quantités et crée les mouvements dans une seule transaction. Elle est définie dans `supabase/migrations/20261220091642_add_atomic_stock_order_rpc.sql`.

## État
Le schéma Supabase a été appliqué et vérifié. Le front-end fourni est un premier socle fonctionnel, pas encore une version de production : le module de commandes dans l'interface, les tests automatisés, les migrations historiques complètes, le déploiement et la configuration des variables d'environnement restent à terminer.
