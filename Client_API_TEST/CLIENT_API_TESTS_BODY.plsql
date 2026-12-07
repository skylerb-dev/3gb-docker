create or replace PACKAGE BODY client_api_tests IS

    -- Variable pour stocker les réponses JSON
    g_reponse VARCHAR2(4000);

    -- Test CREATE
    PROCEDURE test_create_client IS
        /** 
        * Description: procedure de test unitaire pour verifier la creation reussie d un client 
        * @example: ut.run('client_api_tests'); 
        */ 
        -- Arrange
        l_id client.id_client%TYPE := 9901;
    BEGIN
        -- Act
        g_reponse := client_API.create_client(
            p_id_client              => l_id,
            p_nom                    => 'Tremblay',
            p_prenom                 => 'Alex',
            p_telephone              => '5141234567',
            p_courriel               => 'alex.tremblay@test.com',
            p_numero_permis          => 'TREM12345678',
            p_date_expiration_permis => DATE '2030-12-31'
        );

        -- Assert
        ut.expect(JSON_VALUE(g_reponse, '$.status')).to_equal('success');
    END test_create_client;

    -- Test SELECT
    PROCEDURE test_select_client IS
        /** 
        * Description: procedure de test unitaire pour verifier la selection reussie d un client 
        
        */ 
        -- Arrange
        l_id client.id_client%TYPE := 9902;
    BEGIN
        g_reponse := client_API.create_client(
            p_id_client              => l_id,
            p_nom                    => 'Gagnon',
            p_prenom                 => 'Marie',
            p_telephone              => '5149876543',
            p_courriel               => 'marie.gagnon@test.com',
            p_numero_permis          => 'GAGN87654321',
            p_date_expiration_permis => DATE '2031-06-30'
        );

        -- Act
        g_reponse := client_API.select_client(l_id);

        -- Assert
        ut.expect(JSON_VALUE(g_reponse, '$.status')).to_equal('success');
        ut.expect(JSON_VALUE(g_reponse, '$.data.nom')).to_equal('Gagnon');
    END test_select_client;

    -- Test UPDATE
    PROCEDURE test_update_client IS
        /** 
        * Description: procedure de test unitaire pour verifier la modification reussie d un client 
        
        */ 
        -- Arrange 
        l_id client.id_client%TYPE := 9903;
    BEGIN
        g_reponse := client_API.create_client(
            p_id_client              => l_id,
            p_nom                    => 'Roy',
            p_prenom                 => 'Marc',
            p_telephone              => '5145551234',
            p_courriel               => 'marc.roy@test.com',
            p_numero_permis          => 'ROYM11111111',
            p_date_expiration_permis => DATE '2032-01-01'
        );

        -- Act
        g_reponse := client_API.update_client(
            p_id_client              => l_id,
            p_nom                    => 'Roy-Modifie',
            p_prenom                 => 'Marc',
            p_telephone              => '5145551234',
            p_courriel               => 'marc.roy@test.com',
            p_numero_permis          => 'ROYM11111111',
            p_date_expiration_permis => DATE '2032-01-01'
        );

        -- Assert
        ut.expect(JSON_VALUE(g_reponse, '$.status')).to_equal('success');
    END test_update_client;

    -- Test DELETE
    PROCEDURE test_delete_client IS
        /** 
        * Description: procedure de test unitaire pour verifier la suppression reussie d un client 
        
        */ 
        -- Arrange
        l_id client.id_client%TYPE := 9904;
    BEGIN
        g_reponse := client_API.create_client(
            p_id_client              => l_id,
            p_nom                    => 'Bouchard',
            p_prenom                 => 'Julie',
            p_telephone              => '5143334444',
            p_courriel               => 'julie.bouchard@test.com',
            p_numero_permis          => 'BOUJ22222222',
            p_date_expiration_permis => DATE '2033-05-15'
        );

        -- Act
        g_reponse := client_API.delete_client(l_id);

        -- Assert
        ut.expect(JSON_VALUE(g_reponse, '$.status')).to_equal('success');
    END test_delete_client;

END client_api_tests;
/