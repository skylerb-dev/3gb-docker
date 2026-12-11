-- @author Skyler Bayan
CREATE OR REPLACE PACKAGE voiture_API AS

    FUNCTION insert_voiture (
        p_marque           voiture.marque%TYPE,
        p_modele           voiture.modele%TYPE,
        p_annee            voiture.annee%TYPE,
        p_immatriculation  voiture.immatriculation%TYPE,
        p_prix_journalier  voiture.prix_journalier%TYPE,
        p_statut           voiture.statut%TYPE,
        p_id_categorie     voiture.categorie_voiture_id_categorie%TYPE
    ) RETURN VARCHAR2;

    FUNCTION select_voiture (
        p_id voiture.id_voiture%TYPE
    ) RETURN VARCHAR2;

    FUNCTION update_voiture (
        p_id               voiture.id_voiture%TYPE,
        p_marque           voiture.marque%TYPE,
        p_modele           voiture.modele%TYPE,
        p_annee            voiture.annee%TYPE,
        p_immatriculation  voiture.immatriculation%TYPE,
        p_prix_journalier  voiture.prix_journalier%TYPE,
        p_statut           voiture.statut%TYPE,
        p_id_categorie     voiture.categorie_voiture_id_categorie%TYPE
    ) RETURN VARCHAR2;

    FUNCTION delete_voiture (
        p_id voiture.id_voiture%TYPE
    ) RETURN VARCHAR2;

END voiture_API;
/
SHOW ERRORS;