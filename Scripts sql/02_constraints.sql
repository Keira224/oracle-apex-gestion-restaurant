PROMPT ===== 02_CONSTRAINTS.SQL : PK/FK/UNIQUE/CHECK + Index =====

-- Uniques
ALTER TABLE clients ADD CONSTRAINT uq_clients_telephone UNIQUE (telephone);
ALTER TABLE clients ADD CONSTRAINT uq_clients_email UNIQUE (email);

ALTER TABLE allergenes ADD CONSTRAINT uq_allergenes_nom UNIQUE (nom);
ALTER TABLE regimes   ADD CONSTRAINT uq_regimes_nom UNIQUE (nom);

ALTER TABLE promotions ADD CONSTRAINT uq_promotions_code UNIQUE (code);

-- Checks
ALTER TABLE plats ADD CONSTRAINT ck_plats_prix CHECK (prix >= 0);
ALTER TABLE plats ADD CONSTRAINT ck_plats_temps CHECK (temps_preparation >= 0);
ALTER TABLE plats ADD CONSTRAINT ck_plats_dispo CHECK (disponible IN ('O','N'));

ALTER TABLE tables_restaurant ADD CONSTRAINT ck_tables_capacite CHECK (capacite > 0);
ALTER TABLE tables_restaurant ADD CONSTRAINT ck_tables_statut CHECK (statut IN ('LIBRE','RESERVEE','OCCUPEE'));

ALTER TABLE reservations_tables ADD CONSTRAINT ck_res_nb_personnes CHECK (nb_personnes > 0);
ALTER TABLE reservations_tables ADD CONSTRAINT ck_res_statut CHECK (statut IN ('EN_ATTENTE','CONFIRMEE','ANNULEE','TERMINEE'));
ALTER TABLE reservations_tables ADD CONSTRAINT ck_res_heure_format
  CHECK (REGEXP_LIKE(heure, '^([01][0-9]|2[0-3]):[0-5][0-9]$'));

ALTER TABLE commandes ADD CONSTRAINT ck_cmd_type CHECK (type IN ('SUR_PLACE','EMPORTER','LIVRAISON'));
ALTER TABLE commandes ADD CONSTRAINT ck_cmd_statut CHECK (statut IN ('EN_COURS','PRETE','LIVREE','ANNULEE'));
ALTER TABLE commandes ADD CONSTRAINT ck_cmd_montant CHECK (montant >= 0);
ALTER TABLE commandes ADD CONSTRAINT ck_cmd_remise CHECK (remise >= 0);
ALTER TABLE commandes ADD CONSTRAINT fk_cmd_code_promo FOREIGN KEY (code_promo) REFERENCES promotions(code);

ALTER TABLE lignes_commande ADD CONSTRAINT ck_lc_quantite CHECK (quantite > 0);
ALTER TABLE lignes_commande ADD CONSTRAINT ck_lc_prix CHECK (prix_unitaire >= 0);

ALTER TABLE promotions ADD CONSTRAINT ck_promo_type CHECK (type_remise IN ('FIXE','POURCENT'));
ALTER TABLE promotions ADD CONSTRAINT ck_promo_valeur CHECK (valeur >= 0);
ALTER TABLE promotions ADD CONSTRAINT ck_promo_actif CHECK (actif IN ('O','N'));
ALTER TABLE promotions ADD CONSTRAINT ck_promo_dates CHECK (date_fin >= date_debut);

ALTER TABLE horaires_ouverture ADD CONSTRAINT ck_hor_jour CHECK (jour_semaine BETWEEN 1 AND 7);
ALTER TABLE horaires_ouverture ADD CONSTRAINT ck_hor_ouverture CHECK (REGEXP_LIKE(heure_ouverture, '^([01][0-9]|2[0-3]):[0-5][0-9]$'));
ALTER TABLE horaires_ouverture ADD CONSTRAINT ck_hor_fermeture CHECK (REGEXP_LIKE(heure_fermeture, '^([01][0-9]|2[0-3]):[0-5][0-9]$'));

ALTER TABLE livraisons ADD CONSTRAINT ck_liv_statut CHECK (statut IN ('EN_ROUTE','ARRIVEE','ECHEC'));

-- Foreign Keys
ALTER TABLE plats
  ADD CONSTRAINT fk_plats_cat FOREIGN KEY (categorie_id) REFERENCES categories(id);

ALTER TABLE reservations_tables
  ADD CONSTRAINT fk_res_client FOREIGN KEY (client_id) REFERENCES clients(id);

ALTER TABLE reservations_tables
  ADD CONSTRAINT fk_res_table FOREIGN KEY (table_numero) REFERENCES tables_restaurant(numero);

ALTER TABLE commandes
  ADD CONSTRAINT fk_cmd_client FOREIGN KEY (client_id) REFERENCES clients(id);

ALTER TABLE lignes_commande
  ADD CONSTRAINT fk_lc_cmd FOREIGN KEY (commande_id) REFERENCES commandes(id) ON DELETE CASCADE;

ALTER TABLE lignes_commande
  ADD CONSTRAINT fk_lc_plat FOREIGN KEY (plat_id) REFERENCES plats(id);

ALTER TABLE plats_allergenes
  ADD CONSTRAINT pk_plats_allergenes PRIMARY KEY (plat_id, allergene_id);

ALTER TABLE plats_allergenes
  ADD CONSTRAINT fk_pa_plat FOREIGN KEY (plat_id) REFERENCES plats(id) ON DELETE CASCADE;

ALTER TABLE plats_allergenes
  ADD CONSTRAINT fk_pa_allergene FOREIGN KEY (allergene_id) REFERENCES allergenes(id) ON DELETE CASCADE;

ALTER TABLE plats_regimes
  ADD CONSTRAINT pk_plats_regimes PRIMARY KEY (plat_id, regime_id);

ALTER TABLE plats_regimes
  ADD CONSTRAINT fk_pr_plat FOREIGN KEY (plat_id) REFERENCES plats(id) ON DELETE CASCADE;

ALTER TABLE plats_regimes
  ADD CONSTRAINT fk_pr_regime FOREIGN KEY (regime_id) REFERENCES regimes(id) ON DELETE CASCADE;

ALTER TABLE livraisons
  ADD CONSTRAINT uq_liv_cmd UNIQUE (commande_id);

ALTER TABLE livraisons
  ADD CONSTRAINT fk_liv_cmd FOREIGN KEY (commande_id) REFERENCES commandes(id) ON DELETE CASCADE;

ALTER TABLE positions_livraison
  ADD CONSTRAINT fk_pl_liv FOREIGN KEY (livraison_id) REFERENCES livraisons(id) ON DELETE CASCADE;

-- Index (performance)
CREATE INDEX idx_plats_categorie      ON plats(categorie_id);
CREATE INDEX idx_res_date_heure       ON reservations_tables(TRUNC(date_reservation), heure);
CREATE INDEX idx_res_table_date_heure ON reservations_tables(table_numero, TRUNC(date_reservation), heure);
CREATE INDEX idx_cmd_client_date      ON commandes(client_id, date_commande);
CREATE INDEX idx_lc_cmd               ON lignes_commande(commande_id);
CREATE INDEX idx_lc_plat              ON lignes_commande(plat_id);
CREATE INDEX idx_liv_date_maj         ON livraisons(date_maj);

PROMPT ===== FIN 02_CONSTRAINTS.SQL =====
