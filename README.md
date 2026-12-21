# StockPilot

Application web de gestion de stock : React, Vite et Supabase.

## Lancer en local
1. Installer Node.js 20 ou plus récent.
2. `npm install`
3. Copier `.env.example` vers `.env`.
4. Renseigner `VITE_SUPABASE_URL` et `VITE_SUPABASE_ANON_KEY` avec la clé publishable Supabase (jamais `service_role`).
5. `npm run dev`.

## Fonctionnalités
- Authentification Supabase (inscription / connexion).
- Création et sélection d'entreprise.
- Dashboard avec indicateurs, activité récente et alertes de seuil.
- Gestion des produits et fournisseurs.
- Entrées et sorties de stock enregistrées avec mise à jour atomique de l'historique.
- Création de commandes de vente avec vérification et décrément atomiques du stock.
- Historique des commandes par entreprise.
- Base multi-entreprises protégée par RLS.

## Base Supabase utilisée
Projet connecté : `stockpilot`.
Tables : `profiles`, `companies`, `company_members`, `products`, `inventory_movements`, `orders`, `order_items`, `suppliers`.

La fonction SQL `create_stock_order(p_company_id, p_customer_name, p_items)` enregistre une commande de vente, vérifie les stocks, décrémente les quantités et crée les mouvements dans une seule transaction. La fonction `record_inventory_movement(p_company_id, p_product_id, p_delta, p_reason)` applique la même garantie aux mouvements manuels.

## État
Le site est publié sur GitHub Pages et son build est vérifié par GitHub Actions. L'interface de commandes enregistre des commandes à un produit par ligne via le RPC sécurisé. Aucun test de bout en bout avec création de données réelles n'est inclus dans le dépôt.
