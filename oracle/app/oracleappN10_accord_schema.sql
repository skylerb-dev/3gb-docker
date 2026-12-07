-- Généré par Oracle SQL Developer Data Modeler 24.3.1.347.1153
--   à :        2026-10-01 11:12:23 HAE
--   site :      Oracle Database 11g
--   type :      Oracle Database 11g



-- predefined type, no DDL - MDSYS.SDO_GEOMETRY

-- predefined type, no DDL - XMLTYPE

CREATE TABLE categorie_voiture (
    id_categorie NUMBER NOT NULL,
    nom          VARCHAR2(50 BYTE) NOT NULL,
    desciption   VARCHAR2(250 BYTE) NOT NULL
);

ALTER TABLE categorie_voiture ADD CONSTRAINT categorie_voiture_pk PRIMARY KEY ( id_categorie );

CREATE TABLE client (
    id_client              NUMBER NOT NULL,
    nom                    VARCHAR2(50 BYTE) NOT NULL,
    prenom                 VARCHAR2(50 BYTE) NOT NULL,
    telephone              VARCHAR2(50 BYTE) NOT NULL,
    courriel               VARCHAR2(100 BYTE) NOT NULL,
    numero_permis          VARCHAR2(50 BYTE) NOT NULL,
    date_expiration_permis DATE NOT NULL
);

ALTER TABLE client ADD CONSTRAINT client_pk PRIMARY KEY ( id_client );

CREATE TABLE employe (
    id_employe   NUMBER NOT NULL,
    nom          VARCHAR2(50 BYTE) NOT NULL,
    prenom       VARCHAR2(50 BYTE) NOT NULL,
    courriel     VARCHAR2(100 BYTE) NOT NULL,
    mot_de_passe VARCHAR2(100 BYTE) NOT NULL,
    type_emploi  VARCHAR2(50 BYTE) NOT NULL
);

ALTER TABLE employe ADD CONSTRAINT employe_pk PRIMARY KEY ( id_employe );

CREATE TABLE location (
    id_location         NUMBER NOT NULL,
    date_debut          DATE NOT NULL,
    date_fin_prevue     DATE NOT NULL,
    date_enregistrement DATE NOT NULL,
    prix_total          NUMBER(10, 2) NOT NULL,
    statut              VARCHAR2(30 BYTE) NOT NULL,
    client_id_client    NUMBER NOT NULL,
    employe_id_employe  NUMBER NOT NULL,
    voiture_id_voiture  NUMBER NOT NULL
);

ALTER TABLE location ADD CONSTRAINT location_pk PRIMARY KEY ( id_location );

CREATE TABLE paiement (
    id_paiement          NUMBER NOT NULL,
    montant              NUMBER NOT NULL,
    date_paiement        DATE NOT NULL,
    mode_paiement        VARCHAR2(30 BYTE) NOT NULL,
    statut               VARCHAR2(30 BYTE) NOT NULL,
    location_id_location NUMBER NOT NULL
);

ALTER TABLE paiement ADD CONSTRAINT paiement_pk PRIMARY KEY ( id_paiement );

CREATE TABLE ret_voiture (
    id_retour            NUMBER NOT NULL,
    date_retour          DATE NOT NULL,
    etat_voiture         VARCHAR2(30 BYTE) NOT NULL,
    frais_dommage        NUMBER(10, 2) NOT NULL,
    frais_retard         NUMBER(10, 2) NOT NULL,
    commentaire          VARCHAR2(500 BYTE),
    location_id_location NUMBER NOT NULL
);

ALTER TABLE ret_voiture ADD CONSTRAINT ret_voiture_pk PRIMARY KEY ( id_retour );

CREATE TABLE voiture (
    id_voiture                     NUMBER NOT NULL,
    marque                         VARCHAR2(50 BYTE) NOT NULL,
    modele                         VARCHAR2(50 BYTE) NOT NULL,
    annee                          NUMBER(4) NOT NULL,
    immatriculation                VARCHAR2(20 BYTE) NOT NULL,
    prix_journalier                NUMBER(10, 2) NOT NULL,
    statut                         VARCHAR2(30 BYTE) NOT NULL,
    categorie_voiture_id_categorie NUMBER NOT NULL
);

ALTER TABLE voiture ADD CONSTRAINT voiture_pk PRIMARY KEY ( id_voiture );

ALTER TABLE voiture ADD CONSTRAINT voiture_immatriculation_un UNIQUE ( immatriculation );

ALTER TABLE location
    ADD CONSTRAINT location_client_fk FOREIGN KEY ( client_id_client )
        REFERENCES client ( id_client );

ALTER TABLE location
    ADD CONSTRAINT location_employe_fk FOREIGN KEY ( employe_id_employe )
        REFERENCES employe ( id_employe );

ALTER TABLE location
    ADD CONSTRAINT location_voiture_fk FOREIGN KEY ( voiture_id_voiture )
        REFERENCES voiture ( id_voiture );

ALTER TABLE paiement
    ADD CONSTRAINT paiement_location_fk FOREIGN KEY ( location_id_location )
        REFERENCES location ( id_location );

ALTER TABLE ret_voiture
    ADD CONSTRAINT ret_voiture_location_fk FOREIGN KEY ( location_id_location )
        REFERENCES location ( id_location );

ALTER TABLE voiture
    ADD CONSTRAINT voiture_categorie_voiture_fk FOREIGN KEY ( categorie_voiture_id_categorie )
        REFERENCES categorie_voiture ( id_categorie );



-- Rapport récapitulatif d'Oracle SQL Developer Data Modeler : 
-- 
-- CREATE TABLE                             7
-- CREATE INDEX                             0
-- ALTER TABLE                             14
-- CREATE VIEW                              0
-- ALTER VIEW                               0
-- CREATE PACKAGE                           0
-- CREATE PACKAGE BODY                      0
-- CREATE PROCEDURE                         0
-- CREATE FUNCTION                          0
-- CREATE TRIGGER                           0
-- ALTER TRIGGER                            0
-- CREATE COLLECTION TYPE                   0
-- CREATE STRUCTURED TYPE                   0
-- CREATE STRUCTURED TYPE BODY              0
-- CREATE CLUSTER                           0
-- CREATE CONTEXT                           0
-- CREATE DATABASE                          0
-- CREATE DIMENSION                         0
-- CREATE DIRECTORY                         0
-- CREATE DISK GROUP                        0
-- CREATE ROLE                              0
-- CREATE ROLLBACK SEGMENT                  0
-- CREATE SEQUENCE                          0
-- CREATE MATERIALIZED VIEW                 0
-- CREATE MATERIALIZED VIEW LOG             0
-- CREATE SYNONYM                           0
-- CREATE TABLESPACE                        0
-- CREATE USER                              0
-- 
-- DROP TABLESPACE                          0
-- DROP DATABASE                            0
-- 
-- REDACTION POLICY                         0
-- 
-- ORDS DROP SCHEMA                         0
-- ORDS ENABLE SCHEMA                       0
-- ORDS ENABLE OBJECT                       0
-- 
-- ERRORS                                   0
-- WARNINGS                                 0
