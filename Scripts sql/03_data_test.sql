PROMPT ===== 03_DATA_TEST.SQL : Données de test =====
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD';

-- CATEGORIES
INSERT INTO categories(nom, description) VALUES ('Entrées', 'Petites portions pour commencer');
INSERT INTO categories(nom, description) VALUES ('Plats', 'Plats principaux');
INSERT INTO categories(nom, description) VALUES ('Desserts', 'Douceurs');
INSERT INTO categories(nom, description) VALUES ('Boissons', 'Boissons fraîches et chaudes');
INSERT INTO categories(nom, description) VALUES ('Fast', 'Menu rapide');

-- PLATS (10-15)
INSERT INTO plats(categorie_id, nom, description, prix, temps_preparation, disponible)
VALUES (1, 'Salade maison', 'Salade, tomates, oignons', 15000, 10, 'O');

INSERT INTO plats(categorie_id, nom, description, prix, temps_preparation, disponible)
VALUES (1, 'Soupe du jour', 'Soupe chaude', 12000, 8, 'O');

INSERT INTO plats(categorie_id, nom, description, prix, temps_preparation, disponible)
VALUES (2, 'Poulet braisé', 'Poulet + accompagnement', 35000, 25, 'O');

INSERT INTO plats(categorie_id, nom, description, prix, temps_preparation, disponible)
VALUES (2, 'Poisson grillé', 'Poisson + riz', 40000, 30, 'O');

INSERT INTO plats(categorie_id, nom, description, prix, temps_preparation, disponible)
VALUES (2, 'Pâtes carbonara', 'Pâtes, crème, fromage', 30000, 20, 'O');

INSERT INTO plats(categorie_id, nom, description, prix, temps_preparation, disponible)
VALUES (3, 'Tarte aux pommes', 'Dessert du chef', 18000, 12, 'O');

INSERT INTO plats(categorie_id, nom, description, prix, temps_preparation, disponible)
VALUES (3, 'Glace vanille', '2 boules', 10000, 2, 'O');

INSERT INTO plats(categorie_id, nom, description, prix, temps_preparation, disponible)
VALUES (4, 'Jus naturel', 'Jus de fruits', 8000, 1, 'O');

INSERT INTO plats(categorie_id, nom, description, prix, temps_preparation, disponible)
VALUES (4, 'Café', 'Expresso', 5000, 2, 'O');

INSERT INTO plats(categorie_id, nom, description, prix, temps_preparation, disponible)
VALUES (5, 'Burger poulet', 'Burger + frites', 25000, 15, 'O');

INSERT INTO plats(categorie_id, nom, description, prix, temps_preparation, disponible)
VALUES (5, 'Pizza Margherita', 'Tomate, fromage', 45000, 18, 'O');

-- CLIENTS (5)
INSERT INTO clients(nom, prenom, telephone, adresse, email) VALUES
('Diallo', 'Moussa', '622000001', 'Conakry', 'moussa@example.com');

INSERT INTO clients(nom, prenom, telephone, adresse, email) VALUES
('Bah', 'Aminata', '622000002', 'Conakry', 'aminata@example.com');

INSERT INTO clients(nom, prenom, telephone, adresse, email) VALUES
('Camara', 'Ibrahima', '622000003', 'Conakry', 'ibrahima@example.com');

INSERT INTO clients(nom, prenom, telephone, adresse, email) VALUES
('Sylla', 'Fatou', '622000004', 'Conakry', 'fatou@example.com');

INSERT INTO clients(nom, prenom, telephone, adresse, email) VALUES
('Keita', 'Oumar', '622000005', 'Conakry', 'oumar@example.com');

-- TABLES RESTAURANT (5)
INSERT INTO tables_restaurant(numero, capacite, emplacement, statut) VALUES (1, 2, 'Salle A', 'LIBRE');
INSERT INTO tables_restaurant(numero, capacite, emplacement, statut) VALUES (2, 4, 'Salle A', 'LIBRE');
INSERT INTO tables_restaurant(numero, capacite, emplacement, statut) VALUES (3, 4, 'Salle B', 'LIBRE');
INSERT INTO tables_restaurant(numero, capacite, emplacement, statut) VALUES (4, 6, 'Terrasse', 'LIBRE');
INSERT INTO tables_restaurant(numero, capacite, emplacement, statut) VALUES (5, 8, 'VIP', 'LIBRE');

-- HORAIRES (Lun..Dim : 10:00-22:00)
BEGIN
  FOR d IN 1..7 LOOP
    INSERT INTO horaires_ouverture(jour_semaine, heure_ouverture, heure_fermeture)
    VALUES (d, '10:00', '22:00');
  END LOOP;
END;
/

-- ALLERGENES / REGIMES
INSERT INTO allergenes(nom) VALUES ('Arachide');
INSERT INTO allergenes(nom) VALUES ('Lactose');
INSERT INTO allergenes(nom) VALUES ('Gluten');

INSERT INTO regimes(nom) VALUES ('VEGAN');
INSERT INTO regimes(nom) VALUES ('HALAL');
INSERT INTO regimes(nom) VALUES ('SANS_GLUTEN');

-- Exemple d’associations (pâtes = gluten + lactose)
INSERT INTO plats_allergenes(plat_id, allergene_id) VALUES (5, 2);
INSERT INTO plats_allergenes(plat_id, allergene_id) VALUES (5, 3);

-- Burger poulet = halal (exemple)
INSERT INTO plats_regimes(plat_id, regime_id) VALUES (10, 2);

-- PROMOTIONS (2-3)
INSERT INTO promotions(code, type_remise, valeur, date_debut, date_fin, actif)
VALUES ('WELCOME5000', 'FIXE', 5000, SYSDATE-10, SYSDATE+30, 'O');

INSERT INTO promotions(code, type_remise, valeur, date_debut, date_fin, actif)
VALUES ('PROMO10', 'POURCENT', 10, SYSDATE-10, SYSDATE+30, 'O');

COMMIT;
PROMPT ===== FIN 03_DATA_TEST.SQL =====
