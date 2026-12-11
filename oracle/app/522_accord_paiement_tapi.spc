CREATE OR REPLACE PACKAGE paiement_API AS

    FUNCTION insert_paiement (
        p_id_paiement     paiement.id_paiement%TYPE,
        p_montant         paiement.montant%TYPE,
        p_date_paiement   paiement.date_paiement%TYPE,
        p_mode_paiement   paiement.mode_paiement%TYPE,
        p_statut          paiement.statut%TYPE,
        p_id_location     paiement.id_location%TYPE
    ) RETURN VARCHAR2;

    FUNCTION select_paiement (
        p_id_paiement     paiement.id_paiement%TYPE
    ) RETURN VARCHAR2;

    FUNCTION update_paiement (
        p_id_paiement     paiement.id_paiement%TYPE,
        p_montant         paiement.montant%TYPE,
        p_statut          paiement.statut%TYPE
    ) RETURN VARCHAR2;

    FUNCTION delete_paiement (
        p_id_paiement     paiement.id_paiement%TYPE
    ) RETURN VARCHAR2;

END paiement_API;
/
