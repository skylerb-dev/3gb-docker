-- @author Skyler Bayan
CREATE OR REPLACE PACKAGE BODY test_voiture_API AS

    -- TO ADAPT to your data
    c_id_test      CONSTANT NUMBER       := 999999;       -- id that does not exist in the table
    c_id_categorie CONSTANT NUMBER       := 1;            -- EXISTING category id (foreign key)
    c_statut       CONSTANT VARCHAR2(30) := 'DISPONIBLE'; -- valid statut (possible CHECK constraint)
    c_immat        CONSTANT VARCHAR2(30) := 'TEST-001';

    ---------------------------------------------------------------------------
    -- Helpers
    ---------------------------------------------------------------------------
    PROCEDURE creer_voiture_test(p_json OUT VARCHAR2) IS
    BEGIN
        p_json := voiture_API.insert_voiture(
            c_id_test, 'Toyota', 'Corolla', 2023, c_immat, 55, c_statut, c_id_categorie
        );
    END creer_voiture_test;

    ---------------------------------------------------------------------------
    -- INSERT
    ---------------------------------------------------------------------------
    PROCEDURE test_insert_voiture_valide IS
        l_json VARCHAR2(4000);
    BEGIN
        SAVEPOINT debut_test;

        creer_voiture_test(l_json);

        ut.expect(JSON_VALUE(l_json, '$.meta.statusCode')).to_equal('201');
        ut.expect(JSON_VALUE(l_json, '$.data.id')).to_equal(TO_CHAR(c_id_test));
        ut.expect(JSON_VALUE(l_json, '$.data.attributes.marque')).to_equal('Toyota');

        ROLLBACK TO debut_test;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO debut_test;
            RAISE;
    END test_insert_voiture_valide;

    -- Trips DUP_VAL_ON_INDEX (same id / immatriculation inserted twice)
    PROCEDURE test_insert_voiture_dup_val_on_index IS
        l_json VARCHAR2(4000);
    BEGIN
        SAVEPOINT debut_test;

        creer_voiture_test(l_json);   -- 1st insert: OK
        creer_voiture_test(l_json);   -- 2nd insert: DUP_VAL_ON_INDEX

        ut.expect(JSON_VALUE(l_json, '$.errors[0].status')).to_equal('400');
        ut.expect(JSON_VALUE(l_json, '$.errors[0].title')).to_equal('Voiture déjà existante');
        ut.expect(JSON_VALUE(l_json, '$.errors[0].code')).to_equal('-1');

        ROLLBACK TO debut_test;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO debut_test;
            RAISE;
    END test_insert_voiture_dup_val_on_index;

    ---------------------------------------------------------------------------
    -- SELECT
    ---------------------------------------------------------------------------
    PROCEDURE test_select_voiture_valide IS
        l_json VARCHAR2(4000);
    BEGIN
        SAVEPOINT debut_test;

        creer_voiture_test(l_json);
        l_json := voiture_API.select_voiture(c_id_test);

        ut.expect(JSON_VALUE(l_json, '$.meta.statusCode')).to_equal('200');
        ut.expect(JSON_VALUE(l_json, '$.data.id')).to_equal(TO_CHAR(c_id_test));
        ut.expect(JSON_VALUE(l_json, '$.data.attributes.immatriculation')).to_equal(c_immat);

        ROLLBACK TO debut_test;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO debut_test;
            RAISE;
    END test_select_voiture_valide;

    -- Trips NO_DATA_FOUND (id that does not exist)
    PROCEDURE test_select_voiture_no_data_found IS
        l_json VARCHAR2(4000);
    BEGIN
        l_json := voiture_API.select_voiture(c_id_test);

        ut.expect(JSON_VALUE(l_json, '$.errors[0].status')).to_equal('404');
        ut.expect(JSON_VALUE(l_json, '$.errors[0].title')).to_equal('Voiture non trouvée');
        ut.expect(JSON_VALUE(l_json, '$.errors[0].code')).to_equal('-1403');
    END test_select_voiture_no_data_found;

    ---------------------------------------------------------------------------
    -- UPDATE
    ---------------------------------------------------------------------------
    PROCEDURE test_update_voiture_valide IS
        l_json   VARCHAR2(4000);
        l_marque voiture.marque%TYPE;
    BEGIN
        SAVEPOINT debut_test;

        creer_voiture_test(l_json);
        l_json := voiture_API.update_voiture(
            c_id_test, 'Honda', 'Civic', 2024, c_immat, 65, c_statut, c_id_categorie
        );

        ut.expect(JSON_VALUE(l_json, '$.meta.statusCode')).to_equal('200');
        ut.expect(JSON_VALUE(l_json, '$.data.attributes.marque')).to_equal('Honda');

        SELECT marque INTO l_marque FROM voiture WHERE id_voiture = c_id_test;
        ut.expect(l_marque).to_equal('Honda');

        ROLLBACK TO debut_test;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO debut_test;
            RAISE;
    END test_update_voiture_valide;

    -- Trips e_voiture_inconnue (update on an id that does not exist)
    PROCEDURE test_update_voiture_e_voiture_inconnue IS
        l_json VARCHAR2(4000);
    BEGIN
        l_json := voiture_API.update_voiture(
            c_id_test, 'Honda', 'Civic', 2024, c_immat, 65, c_statut, c_id_categorie
        );

        ut.expect(JSON_VALUE(l_json, '$.errors[0].status')).to_equal('404');
        ut.expect(JSON_VALUE(l_json, '$.errors[0].code')).to_equal('-20001');
        ut.expect(JSON_VALUE(l_json, '$.errors[0].title')).to_equal('Voiture non trouvée');
    END test_update_voiture_e_voiture_inconnue;

    ---------------------------------------------------------------------------
    -- DELETE
    ---------------------------------------------------------------------------
    PROCEDURE test_delete_voiture_valide IS
        l_json  VARCHAR2(4000);
        l_count NUMBER;
    BEGIN
        SAVEPOINT debut_test;

        creer_voiture_test(l_json);
        l_json := voiture_API.delete_voiture(c_id_test);

        ut.expect(JSON_VALUE(l_json, '$.meta.statusCode')).to_equal('200');

        SELECT COUNT(*) INTO l_count FROM voiture WHERE id_voiture = c_id_test;
        ut.expect(l_count).to_equal(0);

        ROLLBACK TO debut_test;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO debut_test;
            RAISE;
    END test_delete_voiture_valide;

    -- Trips e_voiture_inconnue (delete on an id that does not exist)
    PROCEDURE test_delete_voiture_e_voiture_inconnue IS
        l_json VARCHAR2(4000);
    BEGIN
        l_json := voiture_API.delete_voiture(c_id_test);

        ut.expect(JSON_VALUE(l_json, '$.errors[0].status')).to_equal('404');
        ut.expect(JSON_VALUE(l_json, '$.errors[0].code')).to_equal('-20001');
        ut.expect(JSON_VALUE(l_json, '$.errors[0].title')).to_equal('Voiture non trouvée');
    END test_delete_voiture_e_voiture_inconnue;

END test_voiture_API;
/
SHOW ERRORS;