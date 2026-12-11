CREATE OR REPLACE PACKAGE test_paiement_API AS
    PROCEDURE test_insert_paiement_valide;
    PROCEDURE test_insert_paiement_dup_val_on_index;
    PROCEDURE test_select_paiement_valide;
    PROCEDURE test_select_paiement_no_data_found;
    PROCEDURE test_update_paiement_valide;
    PROCEDURE test_update_paiement_e_paiement_inconnu;
    PROCEDURE test_delete_paiement_valide;
    PROCEDURE test_delete_paiement_e_paiement_inconnu;
    PROCEDURE run_all;
END test_paiement_API;
/