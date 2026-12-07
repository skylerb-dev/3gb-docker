-- Donnees d'exemple (fictives). Executer apres creation.sql et sequences_triggers.sql.

-- 1. Categories
INSERT INTO categorie_voiture (nom, desciption) VALUES ('Economique', 'Petites voitures peu gourmandes pour la ville');
INSERT INTO categorie_voiture (nom, desciption) VALUES ('Compacte', 'Berlines compactes confortables');
INSERT INTO categorie_voiture (nom, desciption) VALUES ('SUV', 'Vehicules utilitaires sport spacieux');
INSERT INTO categorie_voiture (nom, desciption) VALUES ('Luxe', 'Vehicules haut de gamme');

-- 2. Clients
INSERT INTO client (nom, prenom, telephone, courriel, numero_permis, date_expiration_permis)
VALUES ('Tremblay', 'Julie', '514-555-0101', 'julie.tremblay@exemple.com', 'T1234-567890-01', DATE '2028-05-14');
INSERT INTO client (nom, prenom, telephone, courriel, numero_permis, date_expiration_permis)
VALUES ('Roy', 'Marc', '514-555-0102', 'marc.roy@exemple.com', 'R2345-678901-02', DATE '2027-09-30');
INSERT INTO client (nom, prenom, telephone, courriel, numero_permis, date_expiration_permis)
VALUES ('Lavoie', 'Sarah', '438-555-0103', 'sarah.lavoie@exemple.com', 'L3456-789012-03', DATE '2029-01-20');
INSERT INTO client (nom, prenom, telephone, courriel, numero_permis, date_expiration_permis)
VALUES ('Gauthier', 'Pierre', '450-555-0104', 'pierre.gauthier@exemple.com', 'G4567-890123-04', DATE '2027-03-08');
INSERT INTO client (nom, prenom, telephone, courriel, numero_permis, date_expiration_permis)
VALUES ('Cote', 'Nadia', '514-555-0105', 'nadia.cote@exemple.com', 'C5678-901234-05', DATE '2030-11-02');

-- 3. Employes (mots de passe fictifs)
INSERT INTO employe (nom, prenom, courriel, mot_de_passe, type_emploi)
VALUES ('Gagnon', 'Marie', 'marie.gagnon@exemple.com', 'MotDePasse#1', 'Agent');
INSERT INTO employe (nom, prenom, courriel, mot_de_passe, type_emploi)
VALUES ('Bouchard', 'Luc', 'luc.bouchard@exemple.com', 'MotDePasse#2', 'Agent');
INSERT INTO employe (nom, prenom, courriel, mot_de_passe, type_emploi)
VALUES ('Pelletier', 'Sophie', 'sophie.pelletier@exemple.com', 'MotDePasse#3', 'Gestionnaire');

-- 4. Voitures
INSERT INTO voiture (marque, modele, annee, immatriculation, prix_journalier, statut, categorie_voiture_id_categorie)
VALUES ('Toyota', 'Yaris', 2022, 'AB1 234', 45.00, 'Disponible', (SELECT id_categorie FROM categorie_voiture WHERE nom = 'Economique'));
INSERT INTO voiture (marque, modele, annee, immatriculation, prix_journalier, statut, categorie_voiture_id_categorie)
VALUES ('Honda', 'Fit', 2021, 'CD2 567', 48.00, 'Disponible', (SELECT id_categorie FROM categorie_voiture WHERE nom = 'Economique'));
INSERT INTO voiture (marque, modele, annee, immatriculation, prix_journalier, statut, categorie_voiture_id_categorie)
VALUES ('Hyundai', 'Elantra', 2023, 'EF3 890', 55.00, 'Disponible', (SELECT id_categorie FROM categorie_voiture WHERE nom = 'Compacte'));
INSERT INTO voiture (marque, modele, annee, immatriculation, prix_journalier, statut, categorie_voiture_id_categorie)
VALUES ('Kia', 'Forte', 2022, 'GH4 123', 52.00, 'Disponible', (SELECT id_categorie FROM categorie_voiture WHERE nom = 'Compacte'));
INSERT INTO voiture (marque, modele, annee, immatriculation, prix_journalier, statut, categorie_voiture_id_categorie)
VALUES ('Toyota', 'RAV4', 2023, 'JK5 456', 85.00, 'Disponible', (SELECT id_categorie FROM categorie_voiture WHERE nom = 'SUV'));
INSERT INTO voiture (marque, modele, annee, immatriculation, prix_journalier, statut, categorie_voiture_id_categorie)
VALUES ('Ford', 'Escape', 2022, 'LM6 789', 80.00, 'Loue', (SELECT id_categorie FROM categorie_voiture WHERE nom = 'SUV'));
INSERT INTO voiture (marque, modele, annee, immatriculation, prix_journalier, statut, categorie_voiture_id_categorie)
VALUES ('BMW', '530i', 2023, 'NP7 012', 150.00, 'Disponible', (SELECT id_categorie FROM categorie_voiture WHERE nom = 'Luxe'));
INSERT INTO voiture (marque, modele, annee, immatriculation, prix_journalier, statut, categorie_voiture_id_categorie)
VALUES ('Mercedes', 'C300', 2022, 'QR8 345', 160.00, 'Maintenance', (SELECT id_categorie FROM categorie_voiture WHERE nom = 'Luxe'));

-- 5. Locations (chaque date_debut est unique, ce qui sert a les retrouver plus bas)
INSERT INTO location (date_debut, date_fin_prevue, date_enregistrement, prix_total, statut, client_id_client, employe_id_employe, voiture_id_voiture)
VALUES (DATE '2026-10-01', DATE '2026-10-05', DATE '2026-09-28', 180.00, 'Terminee',
        (SELECT id_client FROM client WHERE courriel = 'julie.tremblay@exemple.com'),
        (SELECT id_employe FROM employe WHERE courriel = 'marie.gagnon@exemple.com'),
        (SELECT id_voiture FROM voiture WHERE immatriculation = 'AB1 234'));
INSERT INTO location (date_debut, date_fin_prevue, date_enregistrement, prix_total, statut, client_id_client, employe_id_employe, voiture_id_voiture)
VALUES (DATE '2026-10-10', DATE '2026-10-17', DATE '2026-10-08', 385.00, 'Terminee',
        (SELECT id_client FROM client WHERE courriel = 'marc.roy@exemple.com'),
        (SELECT id_employe FROM employe WHERE courriel = 'marie.gagnon@exemple.com'),
        (SELECT id_voiture FROM voiture WHERE immatriculation = 'EF3 890'));
INSERT INTO location (date_debut, date_fin_prevue, date_enregistrement, prix_total, statut, client_id_client, employe_id_employe, voiture_id_voiture)
VALUES (DATE '2026-10-20', DATE '2026-10-23', DATE '2026-10-18', 255.00, 'Terminee',
        (SELECT id_client FROM client WHERE courriel = 'sarah.lavoie@exemple.com'),
        (SELECT id_employe FROM employe WHERE courriel = 'luc.bouchard@exemple.com'),
        (SELECT id_voiture FROM voiture WHERE immatriculation = 'JK5 456'));
INSERT INTO location (date_debut, date_fin_prevue, date_enregistrement, prix_total, statut, client_id_client, employe_id_employe, voiture_id_voiture)
VALUES (DATE '2026-11-15', DATE '2026-11-18', DATE '2026-11-12', 450.00, 'Terminee',
        (SELECT id_client FROM client WHERE courriel = 'pierre.gauthier@exemple.com'),
        (SELECT id_employe FROM employe WHERE courriel = 'luc.bouchard@exemple.com'),
        (SELECT id_voiture FROM voiture WHERE immatriculation = 'NP7 012'));
INSERT INTO location (date_debut, date_fin_prevue, date_enregistrement, prix_total, statut, client_id_client, employe_id_employe, voiture_id_voiture)
VALUES (DATE '2026-11-20', DATE '2026-11-27', DATE '2026-11-19', 560.00, 'En cours',
        (SELECT id_client FROM client WHERE courriel = 'julie.tremblay@exemple.com'),
        (SELECT id_employe FROM employe WHERE courriel = 'marie.gagnon@exemple.com'),
        (SELECT id_voiture FROM voiture WHERE immatriculation = 'LM6 789'));
INSERT INTO location (date_debut, date_fin_prevue, date_enregistrement, prix_total, statut, client_id_client, employe_id_employe, voiture_id_voiture)
VALUES (DATE '2026-12-05', DATE '2026-12-08', DATE '2026-11-22', 144.00, 'Reservee',
        (SELECT id_client FROM client WHERE courriel = 'nadia.cote@exemple.com'),
        (SELECT id_employe FROM employe WHERE courriel = 'luc.bouchard@exemple.com'),
        (SELECT id_voiture FROM voiture WHERE immatriculation = 'CD2 567'));

-- 6. Paiements
INSERT INTO paiement (montant, date_paiement, mode_paiement, statut, location_id_location)
VALUES (180.00, DATE '2026-10-01', 'Carte', 'Paye', (SELECT id_location FROM location WHERE date_debut = DATE '2026-10-01'));
INSERT INTO paiement (montant, date_paiement, mode_paiement, statut, location_id_location)
VALUES (385.00, DATE '2026-10-10', 'Debit', 'Paye', (SELECT id_location FROM location WHERE date_debut = DATE '2026-10-10'));
INSERT INTO paiement (montant, date_paiement, mode_paiement, statut, location_id_location)
VALUES (255.00, DATE '2026-10-20', 'Carte', 'Paye', (SELECT id_location FROM location WHERE date_debut = DATE '2026-10-20'));
INSERT INTO paiement (montant, date_paiement, mode_paiement, statut, location_id_location)
VALUES (450.00, DATE '2026-11-15', 'Carte', 'Paye', (SELECT id_location FROM location WHERE date_debut = DATE '2026-11-15'));
INSERT INTO paiement (montant, date_paiement, mode_paiement, statut, location_id_location)
VALUES (280.00, DATE '2026-11-20', 'Comptant', 'Paye', (SELECT id_location FROM location WHERE date_debut = DATE '2026-11-20'));

-- 7. Retours de voiture
INSERT INTO ret_voiture (date_retour, etat_voiture, frais_dommage, frais_retard, commentaire, location_id_location)
VALUES (DATE '2026-10-05', 'Bon', 0, 0, 'Retour a temps', (SELECT id_location FROM location WHERE date_debut = DATE '2026-10-01'));
INSERT INTO ret_voiture (date_retour, etat_voiture, frais_dommage, frais_retard, commentaire, location_id_location)
VALUES (DATE '2026-10-18', 'Bon', 0, 55.00, 'Retour avec un jour de retard', (SELECT id_location FROM location WHERE date_debut = DATE '2026-10-10'));
INSERT INTO ret_voiture (date_retour, etat_voiture, frais_dommage, frais_retard, commentaire, location_id_location)
VALUES (DATE '2026-10-23', 'Endommagee', 120.00, 0, 'Egratignure sur le pare-chocs', (SELECT id_location FROM location WHERE date_debut = DATE '2026-10-20'));
INSERT INTO ret_voiture (date_retour, etat_voiture, frais_dommage, frais_retard, commentaire, location_id_location)
VALUES (DATE '2026-11-18', 'Bon', 0, 0, NULL, (SELECT id_location FROM location WHERE date_debut = DATE '2026-11-15'));

COMMIT;