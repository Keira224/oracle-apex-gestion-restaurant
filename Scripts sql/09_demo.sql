SET SERVEROUTPUT ON
SET DEFINE OFF
SET SQLBLANKLINES ON
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD';

BEGIN
  DBMS_OUTPUT.PUT_LINE('===== 09_DEMO.SQL : Demo complete =====');
  DBMS_OUTPUT.PUT_LINE('--- DEMO COMMANDE + LIGNES + PROMO + LIVRAISON + POINTS ---');
END;
/
DECLARE
  v_client_id   NUMBER;
  v_commande_id NUMBER;
  v_plat1_id    NUMBER;
  v_plat2_id    NUMBER;
BEGIN
  SELECT id INTO v_client_id
    FROM clients
   WHERE telephone = '622000001';

  SELECT id INTO v_plat1_id
    FROM plats
   WHERE nom = 'Salade maison';

  SELECT id INTO v_plat2_id
    FROM plats
   WHERE nom = 'Poulet braisé';

  creer_commande(v_client_id, 'LIVRAISON', 'PROMO10', v_commande_id);
  DBMS_OUTPUT.PUT_LINE('Commande creee, ID=' || v_commande_id);

  ajouter_ligne_commande(v_commande_id, v_plat1_id, 2, NULL);
  ajouter_ligne_commande(v_commande_id, v_plat2_id, 1, 'Sans oignon');

  finaliser_commande(v_commande_id);
  creer_livraison(v_commande_id, 'Livreur Test');
  maj_position_livraison(v_commande_id, 9.5370, -13.6785);

  UPDATE commandes
     SET statut = 'LIVREE'
   WHERE id = v_commande_id;

  COMMIT;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    DBMS_OUTPUT.PUT_LINE('Erreur: client ou plats introuvables. Verifie 03_data_test.sql.');
    ROLLBACK;
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Erreur demo: ' || SQLERRM);
    ROLLBACK;
END;
/

BEGIN
  DBMS_OUTPUT.PUT_LINE('--- VERIFICATIONS COMMANDE / POINTS ---');
END;
/
SELECT *
  FROM (
    SELECT id, client_id, type, statut, montant, remise
      FROM commandes
     ORDER BY id DESC
  )
 WHERE ROWNUM = 1;

SELECT id, points_fidelite
  FROM clients
 WHERE telephone = '622000001';

BEGIN
  DBMS_OUTPUT.PUT_LINE('--- DEMO RESERVATION TABLE ---');
END;
/
DECLARE
  v_client_id NUMBER;
BEGIN
  SELECT id INTO v_client_id
    FROM clients
   WHERE telephone = '622000001';

  BEGIN
    reserver_table(v_client_id, 2, TRUNC(SYSDATE) + 1, '19:30', 4);
    DBMS_OUTPUT.PUT_LINE('Reservation creee pour demain 19:30.');
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('Reservation non creee: ' || SQLERRM);
  END;
END;
/

SELECT *
  FROM reservations_tables
 WHERE client_id = (SELECT id FROM clients WHERE telephone = '622000001')
 ORDER BY date_reservation DESC;

BEGIN
  DBMS_OUTPUT.PUT_LINE('--- VUES (APERCU) ---');
END;
/
SELECT * FROM v_ca_journalier_par_categorie WHERE ROWNUM <= 10;
SELECT * FROM v_plats_populaires WHERE ROWNUM <= 10;
SELECT * FROM v_top_plats_par_client
 WHERE client_id = (SELECT id FROM clients WHERE telephone = '622000001');

BEGIN
  DBMS_OUTPUT.PUT_LINE('===== FIN 09_DEMO.SQL =====');
END;
/
