PROMPT ===== 05_PROCEDURES.SQL : Procédures =====

-- 1) Créer une commande (retourne l'ID)
CREATE OR REPLACE PROCEDURE creer_commande(
  p_client_id IN NUMBER,
  p_type      IN VARCHAR2,
  p_code_promo IN VARCHAR2 DEFAULT NULL,
  p_commande_id OUT NUMBER
)
IS
BEGIN
  INSERT INTO commandes(client_id, type, code_promo)
  VALUES (p_client_id, UPPER(p_type), p_code_promo)
  RETURNING id INTO p_commande_id;
END;
/
SHOW ERRORS

-- 2) Ajouter une ligne de commande (prix auto depuis PLATS)
CREATE OR REPLACE PROCEDURE ajouter_ligne_commande(
  p_commande_id IN NUMBER,
  p_plat_id     IN NUMBER,
  p_quantite    IN NUMBER,
  p_instructions IN VARCHAR2 DEFAULT NULL
)
IS
  v_prix   plats.prix%TYPE;
  v_dispo  plats.disponible%TYPE;
BEGIN
  SELECT prix, disponible
    INTO v_prix, v_dispo
    FROM plats
   WHERE id = p_plat_id;

  IF v_dispo <> 'O' THEN
    RAISE_APPLICATION_ERROR(-20010, 'Plat indisponible, impossible de commander.');
  END IF;

  INSERT INTO lignes_commande(commande_id, plat_id, quantite, prix_unitaire, instructions)
  VALUES (p_commande_id, p_plat_id, p_quantite, v_prix, p_instructions);
END;
/
SHOW ERRORS

-- 3) Finaliser une commande : calcul total + application promo + update montant/remise
CREATE OR REPLACE PROCEDURE finaliser_commande(p_commande_id IN NUMBER)
IS
  v_total   NUMBER(12,2);
  v_remise  NUMBER(12,2) := 0;
  v_code    commandes.code_promo%TYPE;
  v_type    promotions.type_remise%TYPE;
  v_valeur  promotions.valeur%TYPE;
BEGIN
  v_total := calculer_total_commande(p_commande_id);

  SELECT code_promo
    INTO v_code
    FROM commandes
   WHERE id = p_commande_id
   FOR UPDATE;

  IF v_code IS NOT NULL THEN
    BEGIN
      SELECT type_remise, valeur
        INTO v_type, v_valeur
        FROM promotions
       WHERE code = v_code
         AND actif = 'O'
         AND SYSDATE BETWEEN date_debut AND date_fin;

      IF v_type = 'FIXE' THEN
        v_remise := LEAST(v_valeur, v_total);
      ELSE
        v_remise := ROUND(v_total * (v_valeur/100), 2);
      END IF;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        v_remise := 0; -- promo invalide -> pas de remise
    END;
  END IF;

  UPDATE commandes
     SET remise  = v_remise,
         montant = GREATEST(v_total - v_remise, 0)
   WHERE id = p_commande_id;
END;
/
SHOW ERRORS

-- 4) Réserver une table avec gestion d'affluence + horaires
-- Règles:
-- - capacité >= nb_personnes
-- - pas déjà réservée au même créneau (date+heure) si EN_ATTENTE/CONFIRMEE
-- - heure dans horaires d’ouverture du jour
-- - affluence: si >= 80% des tables déjà CONFIRMEE sur ce créneau -> EN_ATTENTE sinon CONFIRMEE
CREATE OR REPLACE PROCEDURE reserver_table(
  p_client_id     IN NUMBER,
  p_table_numero  IN NUMBER,
  p_date          IN DATE,
  p_heure         IN VARCHAR2,
  p_nb_personnes  IN NUMBER
)
IS
  v_capacite     NUMBER;
  v_open         VARCHAR2(5);
  v_close        VARCHAR2(5);
  v_jour_iso     NUMBER;
  v_total_tables NUMBER;
  v_conf_count   NUMBER;
  v_conf_table_slot NUMBER;
BEGIN
  -- capacité table
  SELECT capacite
    INTO v_capacite
    FROM tables_restaurant
   WHERE numero = p_table_numero
   FOR UPDATE;

  IF v_capacite < p_nb_personnes THEN
    RAISE_APPLICATION_ERROR(-20001, 'Capacité insuffisante pour cette table.');
  END IF;

  -- pas de réservation dans le passé (date/heure)
  IF TRUNC(p_date) < TRUNC(SYSDATE)
     OR (TRUNC(p_date) = TRUNC(SYSDATE)
         AND p_heure < TO_CHAR(SYSDATE, 'HH24:MI')) THEN
    RAISE_APPLICATION_ERROR(-20004, 'Réservation dans le passé interdite.');
  END IF;

  -- horaires du jour (ISO 1..7)
  v_jour_iso := jour_semaine_iso(p_date);

  SELECT heure_ouverture, heure_fermeture
    INTO v_open, v_close
    FROM horaires_ouverture
   WHERE jour_semaine = v_jour_iso;

  IF NOT (p_heure >= v_open AND p_heure <= v_close) THEN
    RAISE_APPLICATION_ERROR(-20002, 'Réservation en dehors des horaires d''ouverture.');
  END IF;

  -- conflit table+slot
  SELECT COUNT(*)
    INTO v_conf_table_slot
    FROM reservations_tables
   WHERE table_numero = p_table_numero
     AND TRUNC(date_reservation) = TRUNC(p_date)
     AND heure = p_heure
     AND statut IN ('EN_ATTENTE','CONFIRMEE');

  IF v_conf_table_slot > 0 THEN
    RAISE_APPLICATION_ERROR(-20003, 'Table déjà réservée pour ce créneau.');
  END IF;

  -- affluence: % des tables éligibles déjà confirmées sur slot
  SELECT COUNT(*)
    INTO v_total_tables
    FROM tables_restaurant
   WHERE capacite >= p_nb_personnes;

  IF v_total_tables = 0 THEN
    RAISE_APPLICATION_ERROR(-20005, 'Aucune table ne peut accueillir ce nombre de personnes.');
  END IF;

  SELECT COUNT(*)
    INTO v_conf_count
    FROM reservations_tables r
    JOIN tables_restaurant t ON t.numero = r.table_numero
   WHERE TRUNC(r.date_reservation) = TRUNC(p_date)
     AND r.heure = p_heure
     AND r.statut = 'CONFIRMEE'
     AND t.capacite >= p_nb_personnes;

  INSERT INTO reservations_tables(client_id, table_numero, date_reservation, heure, nb_personnes, statut)
  VALUES (
    p_client_id,
    p_table_numero,
    TRUNC(p_date),
    p_heure,
    p_nb_personnes,
    CASE WHEN v_conf_count >= CEIL(v_total_tables * 0.8) THEN 'EN_ATTENTE' ELSE 'CONFIRMEE' END
  );
END;
/
SHOW ERRORS

-- 5) Mettre fin à une réservation (libération logique)
CREATE OR REPLACE PROCEDURE terminer_reservation(p_reservation_id IN NUMBER)
IS
BEGIN
  UPDATE reservations_tables
     SET statut = 'TERMINEE'
   WHERE id = p_reservation_id;
END;
/
SHOW ERRORS

-- 6) Tracking livraison : créer livraison pour une commande
CREATE OR REPLACE PROCEDURE creer_livraison(
  p_commande_id IN NUMBER,
  p_livreur_nom IN VARCHAR2 DEFAULT NULL
)
IS
  v_type commandes.type%TYPE;
  v_exists NUMBER;
BEGIN
  SELECT type INTO v_type
    FROM commandes
   WHERE id = p_commande_id;

  IF v_type <> 'LIVRAISON' THEN
    RAISE_APPLICATION_ERROR(-20020, 'Commande non livrable.');
  END IF;

  SELECT COUNT(*) INTO v_exists
    FROM livraisons
   WHERE commande_id = p_commande_id;

  IF v_exists > 0 THEN
    RAISE_APPLICATION_ERROR(-20021, 'Une livraison existe déjà pour cette commande.');
  END IF;

  INSERT INTO livraisons(commande_id, livreur_nom, statut)
  VALUES (p_commande_id, p_livreur_nom, 'EN_ROUTE');
END;
/
SHOW ERRORS

-- 7) Tracking livraison : enregistrer position
CREATE OR REPLACE PROCEDURE maj_position_livraison(
  p_commande_id IN NUMBER,
  p_latitude IN NUMBER,
  p_longitude IN NUMBER
)
IS
  v_liv_id livraisons.id%TYPE;
BEGIN
  BEGIN
    SELECT id INTO v_liv_id
      FROM livraisons
     WHERE commande_id = p_commande_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20022, 'Livraison introuvable pour cette commande.');
  END;

  INSERT INTO positions_livraison(livraison_id, latitude, longitude)
  VALUES (v_liv_id, p_latitude, p_longitude);

  UPDATE livraisons
     SET date_maj = SYSDATE
   WHERE id = v_liv_id;
END;
/
SHOW ERRORS

-- 8) Rapport plats les plus commandés (curseur)
CREATE OR REPLACE PROCEDURE rapport_plats_plus_commandes(p_top IN NUMBER DEFAULT 10)
IS
  CURSOR c_top IS
    SELECT p.id, p.nom, SUM(lc.quantite) qte
      FROM lignes_commande lc
      JOIN plats p ON p.id = lc.plat_id
     GROUP BY p.id, p.nom
     ORDER BY qte DESC;

  v_count NUMBER := 0;
BEGIN
  DBMS_OUTPUT.PUT_LINE('--- TOP ' || p_top || ' PLATS LES PLUS COMMANDES ---');

  FOR r IN c_top LOOP
    v_count := v_count + 1;
    DBMS_OUTPUT.PUT_LINE(v_count || '. ' || r.nom || ' => ' || r.qte);
    EXIT WHEN v_count >= p_top;
  END LOOP;
END;
/
SHOW ERRORS

-- 9) Suggestions : top plats du client (historique)
CREATE OR REPLACE PROCEDURE suggerer_plats_client(p_client_id IN NUMBER, p_top IN NUMBER DEFAULT 5)
IS
  v_count NUMBER := 0;
BEGIN
  DBMS_OUTPUT.PUT_LINE('--- Suggestions (historique) client ' || p_client_id || ' ---');

  FOR r IN (
    SELECT p.id, p.nom, SUM(lc.quantite) qte
      FROM commandes c
      JOIN lignes_commande lc ON lc.commande_id = c.id
      JOIN plats p ON p.id = lc.plat_id
     WHERE c.client_id = p_client_id
       AND c.statut <> 'ANNULEE'
       AND p.disponible = 'O'
     GROUP BY p.id, p.nom
     ORDER BY qte DESC
  ) LOOP
    v_count := v_count + 1;
    DBMS_OUTPUT.PUT_LINE(v_count || '. ' || r.nom || ' (qte=' || r.qte || ')');
    EXIT WHEN v_count >= p_top;
  END LOOP;
END;
/
SHOW ERRORS

-- 10) Suggestions : plats souvent commandés avec un plat donné (co-occurence simple)
CREATE OR REPLACE PROCEDURE suggerer_plats_associes(p_plat_id IN NUMBER, p_top IN NUMBER DEFAULT 5)
IS
  v_count NUMBER := 0;
BEGIN
  DBMS_OUTPUT.PUT_LINE('--- Suggestions (associées) pour plat_id=' || p_plat_id || ' ---');

  FOR r IN (
    SELECT p2.id, p2.nom, COUNT(*) score
      FROM lignes_commande lc1
      JOIN lignes_commande lc2 ON lc2.commande_id = lc1.commande_id AND lc2.plat_id <> lc1.plat_id
      JOIN plats p2 ON p2.id = lc2.plat_id
     WHERE lc1.plat_id = p_plat_id
       AND p2.disponible = 'O'
     GROUP BY p2.id, p2.nom
     ORDER BY score DESC
  ) LOOP
    v_count := v_count + 1;
    DBMS_OUTPUT.PUT_LINE(v_count || '. ' || r.nom || ' (score=' || r.score || ')');
    EXIT WHEN v_count >= p_top;
  END LOOP;
END;
/
SHOW ERRORS

PROMPT ===== FIN 05_PROCEDURES.SQL =====
