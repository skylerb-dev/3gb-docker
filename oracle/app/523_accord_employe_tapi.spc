create or replace package employe_tapi AS
FUNCTION get_employe(
    p_id_employe IN NUMBER DEFAULT NULL,
    p_debut IN NUMBER DEFAULT 0,
    p_limite IN NUMBER DEFAULT 25,
    p_taille IN NUMBER DEFAULT 25
) RETURN VARCHAR2;

FUNCTION upd_employe(
    p_id_employe IN NUMBER,
    p_nom IN VARCHAR2 DEFAULT NULL,
    p_prenom IN VARCHAR2 DEFAULT NULL,
    p_courriel IN VARCHAR2 DEFAULT NULL,
    p_mot_de_passe IN VARCHAR2 DEFAULT NULL,
    p_type_emploi IN VARCHAR2 DEFAULT NULL,
    p_test IN VARCHAR2 DEFAULT 'N'
) RETURN VARCHAR2;

FUNCTION del_employe(
    p_id_employe IN NUMBER,
    p_test IN VARCHAR2 DEFAULT 'N'
) RETURN VARCHAR2;

FUNCTION ins_employe(
    p_nom IN VARCHAR2,
    p_prenom IN VARCHAR2,
    p_courriel IN VARCHAR2,
    p_mot_de_passe IN VARCHAR2,
    p_type_emploi IN VARCHAR2,
    p_test IN VARCHAR2 DEFAULT 'N'
) RETURN VARCHAR2;

end employe_tapi;
/