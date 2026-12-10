-- Donnees de depart des employes generes par ia

INSERT INTO employe
(id_employe, nom, prenom, courriel, mot_de_passe, type_emploi)
VALUES
(1, 'Tremblay', 'Jean', 'jean@test.com', 'test123', 'Gestionnaire');

INSERT INTO employe
(id_employe, nom, prenom, courriel, mot_de_passe, type_emploi)
VALUES
(2, 'Roy', 'Marc', 'marc@test.com', 'test123', 'Employe');

INSERT INTO employe
(id_employe, nom, prenom, courriel, mot_de_passe, type_emploi)
VALUES
(3, 'Gagnon', 'Julie', 'julie@test.com', 'test123', 'Employe');

INSERT INTO employe
(id_employe, nom, prenom, courriel, mot_de_passe, type_emploi)
VALUES
(4, 'Bouchard', 'Alex', 'alex@test.com', 'test123', 'Gestionnaire');

INSERT INTO employe
(id_employe, nom, prenom, courriel, mot_de_passe, type_emploi)
VALUES
(5, 'Martin', 'Sarah', 'sarah@test.com', 'test123', 'Employe');

COMMIT;

SELECT COUNT(*) FROM employe;

EXIT;