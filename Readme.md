# Projet 7 – Gestion de Restaurant avec Commandes en Ligne

- **Base de données** : Oracle XE 21c (Docker)
- **Auteur** : Ousmane Keira

## Instructions d’exécution

1. [ ] Lancer le conteneur Oracle XE
2. [ ] Se connecter à SQL*Plus ou SQL Developer
3. [ ] Exécuter les scripts dans l’ordre suivant :

```text
01_schema.sql
02_constraints.sql
03_data_test.sql
04_functions.sql
05_procedures.sql
06_triggers.sql
07_views.sql
08_roles.sql
```

## Schema (ERD)
```mermaid
---
id: 7402594c-8949-403d-9588-a6a80158f234
---
erDiagram
  CATEGORIES ||--o{ PLATS : "categorie_id"
  CLIENTS ||--o{ COMMANDES : "client_id"
  CLIENTS ||--o{ RESERVATIONS_TABLES : "client_id"
  TABLES_RESTAURANT ||--o{ RESERVATIONS_TABLES : "table_numero"
  COMMANDES ||--o{ LIGNES_COMMANDE : "commande_id"
  PLATS ||--o{ LIGNES_COMMANDE : "plat_id"
  PROMOTIONS ||--o{ COMMANDES : "code_promo"
  COMMANDES ||--|| LIVRAISONS : "commande_id"
  LIVRAISONS ||--o{ POSITIONS_LIVRAISON : "livraison_id"

  PLATS ||--o{ PLATS_ALLERGENES : "plat_id"
  ALLERGENES ||--o{ PLATS_ALLERGENES : "allergene_id"

  PLATS ||--o{ PLATS_REGIMES : "plat_id"
  REGIMES ||--o{ PLATS_REGIMES : "regime_id"
```
