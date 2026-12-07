create or replace PACKAGE client_API AS

    FUNCTION select_client(
        p_id_client IN NUMBER
    ) RETURN VARCHAR2;

    FUNCTION create_client(
        p_id_client              IN NUMBER,
        p_nom                    IN VARCHAR2,
        p_prenom                 IN VARCHAR2,
        p_telephone              IN VARCHAR2,
        p_courriel               IN VARCHAR2,
        p_numero_permis          IN VARCHAR2,
        p_date_expiration_permis IN DATE
    ) RETURN VARCHAR2;

    FUNCTION update_client(
        p_id_client              IN NUMBER,
        p_nom                    IN VARCHAR2,
        p_prenom                 IN VARCHAR2,
        p_telephone              IN VARCHAR2,
        p_courriel               IN VARCHAR2,
        p_numero_permis          IN VARCHAR2,
        p_date_expiration_permis IN DATE
    ) RETURN VARCHAR2;

    FUNCTION delete_client(
        p_id_client IN NUMBER
    ) RETURN VARCHAR2;

END client_API;
