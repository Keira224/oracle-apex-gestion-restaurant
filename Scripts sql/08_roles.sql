PROMPT ===== 08_ROLES.SQL : Rôles Oracle =====

-- A exécuter en SYSDBA dans XEPDB1 (les objets appartiennent au schéma RESTO)
ALTER SESSION SET CURRENT_SCHEMA = RESTO;

-- Rôles (niveau base)
BEGIN
  EXECUTE IMMEDIATE 'CREATE ROLE role_client';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -1921 THEN RAISE; END IF; -- ORA-01921: role name already exists
END;
/
BEGIN
  EXECUTE IMMEDIATE 'CREATE ROLE role_serveur';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -1921 THEN RAISE; END IF;
END;
/
BEGIN
  EXECUTE IMMEDIATE 'CREATE ROLE role_cuisinier';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -1921 THEN RAISE; END IF;
END;
/
BEGIN
  EXECUTE IMMEDIATE 'CREATE ROLE role_manager';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -1921 THEN RAISE; END IF;
END;
/
BEGIN
  EXECUTE IMMEDIATE 'CREATE ROLE role_livreur';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -1921 THEN RAISE; END IF;
END;
/

-- CLIENT : consulte menu + crée commandes/lignes + réserve
GRANT SELECT ON categories TO role_client;
GRANT SELECT ON plats TO role_client;
GRANT SELECT, INSERT, UPDATE ON commandes TO role_client;
GRANT SELECT, INSERT, UPDATE ON lignes_commande TO role_client;
GRANT SELECT, INSERT, UPDATE ON reservations_tables TO role_client;

-- SERVEUR : gère commandes sur place, réservations
GRANT SELECT, INSERT, UPDATE ON commandes TO role_serveur;
GRANT SELECT, INSERT, UPDATE ON lignes_commande TO role_serveur;
GRANT SELECT, INSERT, UPDATE ON reservations_tables TO role_serveur;
GRANT SELECT ON clients TO role_serveur;
GRANT SELECT ON plats TO role_serveur;

-- CUISINIER : consulte commandes + lignes (préparation)
GRANT SELECT, UPDATE ON commandes TO role_cuisinier;
GRANT SELECT ON lignes_commande TO role_cuisinier;
GRANT SELECT ON plats TO role_cuisinier;

-- LIVREUR : livraisons + positions
GRANT SELECT, INSERT, UPDATE ON livraisons TO role_livreur;
GRANT SELECT, INSERT ON positions_livraison TO role_livreur;
GRANT SELECT ON commandes TO role_livreur;

-- MANAGER : tout gérer (admin)
GRANT ALL ON categories TO role_manager;
GRANT ALL ON plats TO role_manager;
GRANT ALL ON clients TO role_manager;
GRANT ALL ON tables_restaurant TO role_manager;
GRANT ALL ON reservations_tables TO role_manager;
GRANT ALL ON commandes TO role_manager;
GRANT ALL ON lignes_commande TO role_manager;
GRANT ALL ON promotions TO role_manager;
GRANT ALL ON allergenes TO role_manager;
GRANT ALL ON plats_allergenes TO role_manager;
GRANT ALL ON regimes TO role_manager;
GRANT ALL ON plats_regimes TO role_manager;
GRANT ALL ON horaires_ouverture TO role_manager;
GRANT ALL ON livraisons TO role_manager;
GRANT ALL ON positions_livraison TO role_manager;

-- Vues (lecture)
GRANT SELECT ON v_ca_journalier_par_categorie TO role_manager;
GRANT SELECT ON v_top_plats_par_client TO role_manager;
GRANT SELECT ON v_plats_populaires TO role_manager;

PROMPT ===== FIN 08_ROLES.SQL =====
