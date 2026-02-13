PROMPT ===== 07_VIEWS.SQL : Vues =====

-- Vue CA journalier par catégorie (net = lignes - part de remise)
CREATE OR REPLACE VIEW v_ca_journalier_par_categorie AS
WITH total_cmd AS (
  SELECT commande_id,
         SUM(quantite * prix_unitaire) total_brut
    FROM lignes_commande
   GROUP BY commande_id
)
SELECT TRUNC(c.date_commande) AS jour,
       cat.id AS categorie_id,
       cat.nom AS categorie_nom,
       SUM(
         (lc.quantite * lc.prix_unitaire)
         - CASE
             WHEN t.total_brut = 0 THEN 0
             ELSE NVL(c.remise, 0) * ((lc.quantite * lc.prix_unitaire) / t.total_brut)
           END
       ) AS chiffre_affaires
  FROM commandes c
  JOIN lignes_commande lc ON lc.commande_id = c.id
  JOIN plats p ON p.id = lc.plat_id
  JOIN categories cat ON cat.id = p.categorie_id
  JOIN total_cmd t ON t.commande_id = c.id
 WHERE c.statut <> 'ANNULEE'
 GROUP BY TRUNC(c.date_commande), cat.id, cat.nom;

-- Vue top plats par client (historique)
CREATE OR REPLACE VIEW v_top_plats_par_client AS
SELECT c.client_id,
       cl.nom AS client_nom,
       cl.prenom AS client_prenom,
       p.id AS plat_id,
       p.nom AS plat_nom,
       SUM(lc.quantite) AS qte_totale,
       SUM(lc.quantite * lc.prix_unitaire) AS total_depense
  FROM commandes c
  JOIN clients cl ON cl.id = c.client_id
  JOIN lignes_commande lc ON lc.commande_id = c.id
  JOIN plats p ON p.id = lc.plat_id
 WHERE c.statut <> 'ANNULEE'
 GROUP BY c.client_id, cl.nom, cl.prenom, p.id, p.nom;

-- Vue plats populaires (global)
CREATE OR REPLACE VIEW v_plats_populaires AS
SELECT p.id AS plat_id,
       p.nom AS plat_nom,
       SUM(lc.quantite) AS qte_totale,
       COUNT(DISTINCT lc.commande_id) AS nb_commandes
  FROM lignes_commande lc
  JOIN commandes c ON c.id = lc.commande_id
  JOIN plats p ON p.id = lc.plat_id
 WHERE c.statut <> 'ANNULEE'
 GROUP BY p.id, p.nom;

PROMPT ===== FIN 07_VIEWS.SQL =====
