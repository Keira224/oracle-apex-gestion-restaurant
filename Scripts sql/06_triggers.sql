PROMPT ===== 06_TRIGGERS.SQL : Triggers =====

-- A) Trigger statut table lors réservation/libération
CREATE OR REPLACE TRIGGER trg_table_statut_reservation
AFTER INSERT OR UPDATE OF statut ON reservations_tables
FOR EACH ROW
DECLARE
  v_count NUMBER;
BEGIN
  -- Si confirmée -> table réservée
  IF :NEW.statut = 'CONFIRMEE' THEN
    IF TRUNC(:NEW.date_reservation) = TRUNC(SYSDATE) THEN
      UPDATE tables_restaurant
         SET statut = 'RESERVEE'
       WHERE numero = :NEW.table_numero;
    END IF;
  END IF;

  -- Si annulée/terminée -> si plus aucune réservation active sur ce créneau, libérer
  IF :NEW.statut IN ('ANNULEE','TERMINEE') THEN
    IF TRUNC(:NEW.date_reservation) = TRUNC(SYSDATE) THEN
      SELECT COUNT(*)
        INTO v_count
        FROM reservations_tables
       WHERE table_numero = :NEW.table_numero
         AND TRUNC(date_reservation) = TRUNC(:NEW.date_reservation)
         AND heure = :NEW.heure
         AND statut IN ('EN_ATTENTE','CONFIRMEE');

      IF v_count = 0 THEN
        UPDATE tables_restaurant
           SET statut = 'LIBRE'
         WHERE numero = :NEW.table_numero;
      END IF;
    END IF;
  END IF;
END;
/
SHOW ERRORS

-- B) Trigger points fidélité (1 point par 1000 FCFA) à la livraison
CREATE OR REPLACE TRIGGER trg_points_fidelite
AFTER UPDATE OF statut ON commandes
FOR EACH ROW
DECLARE
  v_points NUMBER;
BEGIN
  IF :NEW.statut = 'LIVREE' AND :OLD.statut <> 'LIVREE' THEN
    v_points := FLOOR(NVL(:NEW.montant,0) / 1000);

    UPDATE clients
       SET points_fidelite = points_fidelite + v_points
     WHERE id = :NEW.client_id;
  END IF;
END;
/
SHOW ERRORS

-- C) Sécurité métier : empêcher de commander un plat indisponible (au niveau DB)
CREATE OR REPLACE TRIGGER trg_lc_plat_disponible
BEFORE INSERT OR UPDATE OF plat_id ON lignes_commande
FOR EACH ROW
DECLARE
  v_dispo plats.disponible%TYPE;
BEGIN
  SELECT disponible INTO v_dispo FROM plats WHERE id = :NEW.plat_id;

  IF v_dispo <> 'O' THEN
    RAISE_APPLICATION_ERROR(-20011, 'Plat indisponible : insertion/modification refusée.');
  END IF;
END;
/
SHOW ERRORS

PROMPT ===== FIN 06_TRIGGERS.SQL =====
