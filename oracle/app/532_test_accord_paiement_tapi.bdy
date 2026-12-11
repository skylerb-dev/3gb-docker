CREATE OR REPLACE PACKAGE BODY test_paiement_API AS

    c_id_test     CONSTANT NUMBER       := 999999;
    c_id_location CONSTANT NUMBER       := 1;
    c_montant     CONSTANT NUMBER       := 150.00;
    c_date        CONSTANT DATE         := SYSDATE;
    c_mode        CONSTANT VARCHAR2(30) := 'Carte';
    c_statut      CONSTANT VARCHAR2(30) := 'VALIDE';

    ---------------------------------------------------------------------------
    -- Helpers
    ---------------------------------------------------------------------------
    PROCEDURE creer_paiement_test(p_json OUT VARCHAR2) IS
    BEGIN
        p_json := paiement_API.insert_paiement(
            c_id_test, c_montant, c_date, c_mode, c_statut, c_id_location
        );
    END creer_paiement_test;

    PROCEDURE verifier(
        p_resultat IN OUT VARCHAR2,
        p_label    IN     VARCHAR2,
        p_attendu  IN     VARCHAR2,
        p_obtenu   IN     VARCHAR2
    ) IS
    BEGIN
        IF p_resultat <> 'OK' THEN
            RETURN;
        END IF;
        IF NOT (p_attendu = p_obtenu OR (p_attendu IS NULL AND p_obtenu IS NULL)) THEN
            p_resultat := 'ECHEC (' || p_label || ') attendu=' || p_attendu
                          || ' obtenu=' || NVL(p_obtenu, 'NULL');
        END IF;
    END verifier;

    PROCEDURE rapporter(p_nom IN VARCHAR2, p_resultat IN VARCHAR2) IS
    BEGIN
        DBMS_OUTPUT.PUT_LINE(RPAD(p_nom, 45) || ' : ' || p_resultat);
    END rapporter;

    ---------------------------------------------------------------------------
    -- INSERT
    ---------------------------------------------------------------------------
    PROCEDURE test_insert_paiement_valide IS
        l_json   VARCHAR2(4000);
        l_result VARCHAR2(4000) := 'OK';
    BEGIN
        SAVEPOINT debut_test;

        creer_paiement_test(l_json);
        verifier(l_result, 'statusCode', '201',              JSON_VALUE(l_json, '$.meta.statusCode'));
        verifier(l_result, 'id',         TO_CHAR(c_id_test), JSON_VALUE(l_json, '$.data.id'));
        verifier(l_result, 'montant',    '150',              JSON_VALUE(l_json, '$.data.attributes.montant'));

        ROLLBACK TO debut_test;
        rapporter('test_insert_paiement_valide', l_result);
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO debut_test;
            rapporter('test_insert_paiement_valide', 'ECHEC (exception inattendue) ' || SQLERRM);
    END test_insert_paiement_valide;

    -- Trips DUP_VAL_ON_INDEX (same id inserted twice)
    PROCEDURE test_insert_paiement_dup_val_on_index IS
        l_json   VARCHAR2(4000);
        l_result VARCHAR2(4000) := 'OK';
    BEGIN
        SAVEPOINT debut_test;

        creer_paiement_test(l_json);
        creer_paiement_test(l_json);

        verifier(l_result, 'status', '400',                    JSON_VALUE(l_json, '$.errors[0].status'));
        verifier(l_result, 'title',  'Paiement déjà existant', JSON_VALUE(l_json, '$.errors[0].title'));
        verifier(l_result, 'code',   '-1',                     JSON_VALUE(l_json, '$.errors[0].code'));

        ROLLBACK TO debut_test;
        rapporter('test_insert_paiement_dup_val_on_index', l_result);
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO debut_test;
            rapporter('test_insert_paiement_dup_val_on_index', 'ECHEC (exception inattendue) ' || SQLERRM);
    END test_insert_paiement_dup_val_on_index;

    ---------------------------------------------------------------------------
    -- SELECT
    ---------------------------------------------------------------------------
    PROCEDURE test_select_paiement_valide IS
        l_json   VARCHAR2(4000);
        l_result VARCHAR2(4000) := 'OK';
    BEGIN
        SAVEPOINT debut_test;

        creer_paiement_test(l_json);
        l_json := paiement_API.select_paiement(c_id_test);

        verifier(l_result, 'statusCode',   '200',              JSON_VALUE(l_json, '$.meta.statusCode'));
        verifier(l_result, 'id',           TO_CHAR(c_id_test), JSON_VALUE(l_json, '$.data.id'));
        verifier(l_result, 'modePaiement', 'Carte',            JSON_VALUE(l_json, '$.data.attributes.modePaiement'));

        ROLLBACK TO debut_test;
        rapporter('test_select_paiement_valide', l_result);
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO debut_test;
            rapporter('test_select_paiement_valide', 'ECHEC (exception inattendue) ' || SQLERRM);
    END test_select_paiement_valide;

    PROCEDURE test_select_paiement_no_data_found IS
        l_json   VARCHAR2(4000);
        l_result VARCHAR2(4000) := 'OK';
    BEGIN
        l_json := paiement_API.select_paiement(c_id_test);

        verifier(l_result, 'status', '404',                 JSON_VALUE(l_json, '$.errors[0].status'));
        verifier(l_result, 'title',  'Paiement non trouvé', JSON_VALUE(l_json, '$.errors[0].title'));
        verifier(l_result, 'code',   '-1403',               JSON_VALUE(l_json, '$.errors[0].code'));

        rapporter('test_select_paiement_no_data_found', l_result);
    EXCEPTION
        WHEN OTHERS THEN
            rapporter('test_select_paiement_no_data_found', 'ECHEC (exception inattendue) ' || SQLERRM);
    END test_select_paiement_no_data_found;

    ---------------------------------------------------------------------------
    -- UPDATE
    ---------------------------------------------------------------------------
    PROCEDURE test_update_paiement_valide IS
        l_json    VARCHAR2(4000);
        l_result  VARCHAR2(4000) := 'OK';
        l_montant paiement.montant%TYPE;
    BEGIN
        SAVEPOINT debut_test;

        creer_paiement_test(l_json);
        l_json := paiement_API.update_paiement(c_id_test, 250.00, 'VALIDE');

        verifier(l_result, 'statusCode',        '200',  JSON_VALUE(l_json, '$.meta.statusCode'));
        verifier(l_result, 'montant (reponse)', '250',  JSON_VALUE(l_json, '$.data.attributes.montant'));

        SELECT montant INTO l_montant FROM paiement WHERE id_paiement = c_id_test;
        verifier(l_result, 'montant (table)', '250', TO_CHAR(l_montant));

        ROLLBACK TO debut_test;
        rapporter('test_update_paiement_valide', l_result);
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO debut_test;
            rapporter('test_update_paiement_valide', 'ECHEC (exception inattendue) ' || SQLERRM);
    END test_update_paiement_valide;

    PROCEDURE test_update_paiement_e_paiement_inconnu IS
        l_json   VARCHAR2(4000);
        l_result VARCHAR2(4000) := 'OK';
    BEGIN
        l_json := paiement_API.update_paiement(c_id_test, 250.00, 'VALIDE');

        verifier(l_result, 'status', '404',                 JSON_VALUE(l_json, '$.errors[0].status'));
        verifier(l_result, 'code',   '-20002',              JSON_VALUE(l_json, '$.errors[0].code'));
        verifier(l_result, 'title',  'Paiement non trouvé', JSON_VALUE(l_json, '$.errors[0].title'));

        rapporter('test_update_paiement_e_paiement_inconnu', l_result);
    EXCEPTION
        WHEN OTHERS THEN
            rapporter('test_update_paiement_e_paiement_inconnu', 'ECHEC (exception inattendue) ' || SQLERRM);
    END test_update_paiement_e_paiement_inconnu;

    ---------------------------------------------------------------------------
    -- DELETE
    ---------------------------------------------------------------------------
    PROCEDURE test_delete_paiement_valide IS
        l_json   VARCHAR2(4000);
        l_result VARCHAR2(4000) := 'OK';
        l_count  NUMBER;
    BEGIN
        SAVEPOINT debut_test;

        creer_paiement_test(l_json);
        l_json := paiement_API.delete_paiement(c_id_test);

        verifier(l_result, 'statusCode', '200', JSON_VALUE(l_json, '$.meta.statusCode'));

        SELECT COUNT(*) INTO l_count FROM paiement WHERE id_paiement = c_id_test;
        verifier(l_result, 'lignes restantes', '0', TO_CHAR(l_count));

        ROLLBACK TO debut_test;
        rapporter('test_delete_paiement_valide', l_result);
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO debut_test;
            rapporter('test_delete_paiement_valide', 'ECHEC (exception inattendue) ' || SQLERRM);
    END test_delete_paiement_valide;

    PROCEDURE test_delete_paiement_e_paiement_inconnu IS
        l_json   VARCHAR2(4000);
        l_result VARCHAR2(4000) := 'OK';
    BEGIN
        l_json := paiement_API.delete_paiement(c_id_test);

        verifier(l_result, 'status', '404',                 JSON_VALUE(l_json, '$.errors[0].status'));
        verifier(l_result, 'code',   '-20002',              JSON_VALUE(l_json, '$.errors[0].code'));
        verifier(l_result, 'title',  'Paiement non trouvé', JSON_VALUE(l_json, '$.errors[0].title'));

        rapporter('test_delete_paiement_e_paiement_inconnu', l_result);
    EXCEPTION
        WHEN OTHERS THEN
            rapporter('test_delete_paiement_e_paiement_inconnu', 'ECHEC (exception inattendue) ' || SQLERRM);
    END test_delete_paiement_e_paiement_inconnu;

    ---------------------------------------------------------------------------
    -- Run everything
    ---------------------------------------------------------------------------
    PROCEDURE run_all IS
    BEGIN
        test_insert_paiement_valide;
        test_insert_paiement_dup_val_on_index;
        test_select_paiement_valide;
        test_select_paiement_no_data_found;
        test_update_paiement_valide;
        test_update_paiement_e_paiement_inconnu;
        test_delete_paiement_valide;
        test_delete_paiement_e_paiement_inconnu;
    END run_all;

END test_paiement_API;
/