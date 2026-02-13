# Documentation Technique SQL

> Documentation générée automatiquement à partir du code source.

## PROCEDURES

| Nom de l'objet | Description | Fichier Source |
| :--- | :--- | :--- |
| **CREER_COMMANDE** | 1) Créer une commande (retourne l'ID) | `05_procedures.sql` |
| **AJOUTER_LIGNE_COMMANDE** | 2) Ajouter une ligne de commande (prix auto depuis PLATS) | `05_procedures.sql` |
| **FINALISER_COMMANDE** | 3) Finaliser une commande : calcul total + application promo + update montant/remise | `05_procedures.sql` |
| **RESERVER_TABLE** | 4) Réserver une table avec gestion d'affluence + horaires Règles: - capacité >= nb_personnes - pas déjà réservée au même créneau (date+heure) si EN_ATTENTE/CONFIRMEE - heure dans horaires d’ouverture du jour - affluence: si >= 80% des tables déjà CONFIRMEE sur ce créneau -> EN_ATTENTE sinon CONFIRMEE | `05_procedures.sql` |
| **TERMINER_RESERVATION** | 5) Mettre fin à une réservation (libération logique) | `05_procedures.sql` |
| **CREER_LIVRAISON** | 6) Tracking livraison : créer livraison pour une commande | `05_procedures.sql` |
| **MAJ_POSITION_LIVRAISON** | 7) Tracking livraison : enregistrer position | `05_procedures.sql` |
| **RAPPORT_PLATS_PLUS_COMMANDES** | 8) Rapport plats les plus commandés (curseur) | `05_procedures.sql` |
| **SUGGERER_PLATS_CLIENT** | 9) Suggestions : top plats du client (historique) | `05_procedures.sql` |
| **SUGGERER_PLATS_ASSOCIES** | 10) Suggestions : plats souvent commandés avec un plat donné (co-occurence simple) | `05_procedures.sql` |

## FUNCTIONS

| Nom de l'objet | Description | Fichier Source |
| :--- | :--- | :--- |
| **JOUR_SEMAINE_ISO** | Jour ISO: 1=Lundi .. 7=Dimanche (fiable, indépendant de NLS) | `04_functions.sql` |
| **CALCULER_TOTAL_COMMANDE** | Total brut d’une commande (somme lignes) | `04_functions.sql` |
| **ESTIMER_TEMPS_PREPARATION** | Estimation du temps de préparation total (somme quantite * temps_preparation) | `04_functions.sql` |

## TRIGGERS

| Nom de l'objet | Description | Fichier Source |
| :--- | :--- | :--- |
| **TRG_TABLE_STATUT_RESERVATION** | A) Trigger statut table lors réservation/libération | `06_triggers.sql` |
| **TRG_POINTS_FIDELITE** | B) Trigger points fidélité (1 point par 1000 FCFA) à la livraison | `06_triggers.sql` |
| **TRG_LC_PLAT_DISPONIBLE** | C) Sécurité métier : empêcher de commander un plat indisponible (au niveau DB) | `06_triggers.sql` |

## VIEWS

| Nom de l'objet | Description | Fichier Source |
| :--- | :--- | :--- |
| **V_CA_JOURNALIER_PAR_CATEGORIE** | Vue CA journalier par catégorie (net = lignes - part de remise) | `07_views.sql` |
| **V_TOP_PLATS_PAR_CLIENT** | Vue top plats par client (historique) | `07_views.sql` |
| **V_PLATS_POPULAIRES** | Vue plats populaires (global) | `07_views.sql` |

