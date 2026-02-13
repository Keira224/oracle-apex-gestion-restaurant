PROMPT ===== 04_FUNCTIONS.SQL : Fonctions =====

-- Jour ISO: 1=Lundi .. 7=Dimanche (fiable, indépendant de NLS)
CREATE OR REPLACE FUNCTION jour_semaine_iso(p_date IN DATE)
RETURN NUMBER
IS
BEGIN
  RETURN 1 + MOD(TRUNC(p_date) - TRUNC(p_date, 'IW'), 7);
END;
/
SHOW ERRORS

-- Total brut d’une commande (somme lignes)
CREATE OR REPLACE FUNCTION calculer_total_commande(p_commande_id IN NUMBER)
RETURN NUMBER
IS
  v_total NUMBER(12,2);
BEGIN
  SELECT NVL(SUM(quantite * prix_unitaire), 0)
    INTO v_total
    FROM lignes_commande
   WHERE commande_id = p_commande_id;

  RETURN v_total;
END;
/
SHOW ERRORS

-- Estimation du temps de préparation total (somme quantite * temps_preparation)
CREATE OR REPLACE FUNCTION estimer_temps_preparation(p_commande_id IN NUMBER)
RETURN NUMBER
IS
  v_minutes NUMBER;
BEGIN
  SELECT NVL(SUM(lc.quantite * p.temps_preparation), 0)
    INTO v_minutes
    FROM lignes_commande lc
    JOIN plats p ON p.id = lc.plat_id
   WHERE lc.commande_id = p_commande_id;

  RETURN v_minutes;
END;
/
SHOW ERRORS

PROMPT ===== FIN 04_FUNCTIONS.SQL =====
