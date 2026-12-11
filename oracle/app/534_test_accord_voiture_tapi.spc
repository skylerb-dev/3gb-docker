-- @author Skyler Bayan
CREATE OR REPLACE PACKAGE test_voiture_API AS
    --%suite(test_voiture_API)
    --%rollback(manual)

    --%test(Insert valid voiture returns 201)
    PROCEDURE test_insert_voiture_valide;

    --%test(Insert duplicate voiture returns 400 and code -1)
    PROCEDURE test_insert_voiture_dup_val_on_index;

    --%test(Select existing voiture returns 200)
    PROCEDURE test_select_voiture_valide;

    --%test(Select missing voiture returns 404 and code -1403)
    PROCEDURE test_select_voiture_no_data_found;

    --%test(Update existing voiture updates JSON and table)
    PROCEDURE test_update_voiture_valide;

    --%test(Update missing voiture returns 404 and code -20001)
    PROCEDURE test_update_voiture_e_voiture_inconnue;

    --%test(Delete existing voiture returns 200 and removes row)
    PROCEDURE test_delete_voiture_valide;

    --%test(Delete missing voiture returns 404 and code -20001)
    PROCEDURE test_delete_voiture_e_voiture_inconnue;
END test_voiture_API;
/
SHOW ERRORS;