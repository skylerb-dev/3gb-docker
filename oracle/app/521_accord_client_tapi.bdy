create or replace PACKAGE BODY client_API AS
/** 
        * Description: Inserer un client  
        * @example: client_api.create_client (9901, 'Tremblay', 'Alex', ...); 
        * @author: Alassane Diacko
        * @created: 2026-11-08 
        * @param: p_id_client: identifiant unique du client 
        * @param: p_nom: nom de famille du client 
        * @param: p_prenom: prenom du client 
        * @param: p_telephone: numero de telephone 
        * @param: p_courriel: adresse courriel 
        * @param: p_numero_permis: numero de permis de conduire 
        * @param: p_date_expiration_permis: date d expiration du permis 
        * @param: p_test: parametre pour ne pas sauvegarder les tests
        * @return: VARCHAR2 chaine au format JSON 
        */

    -- Préfixe  pour le logger basé sur le nom du package
    gc_scope_prefix CONSTANT VARCHAR2(31) := lower($$plsql_unit) || '.';

    -- SELECT
    FUNCTION select_client(
        p_id_client IN NUMBER
    ) RETURN VARCHAR2 AS
        l_scope  logger_logs.scope%TYPE := gc_scope_prefix || 'select_client';
        l_params logger.tab_param;
        l_json   VARCHAR2(4000);
    BEGIN
        logger.append_param(l_params, 'p_id_client: ', p_id_client);
        logger.log('>>>DÉBUT de la procédure', l_scope, NULL, l_params);

        SELECT JSON_OBJECT(
                   'status' VALUE 'success',
                   'data'   VALUE JSON_OBJECT(
                       'id_client'              VALUE id_client,
                       'nom'                    VALUE nom,
                       'prenom'                 VALUE prenom,
                       'telephone'              VALUE telephone,
                       'courriel'               VALUE courriel,
                       'numero_permis'          VALUE numero_permis,
                       'date_expiration_permis' VALUE date_expiration_permis
                   )
               ) INTO l_json
        FROM client
        WHERE id_client = p_id_client;

        logger.log('>>>FIN de la procédure', l_scope);
        RETURN l_json;
    EXCEPTION
        WHEN OTHERS THEN
            logger.log_error('Erreur lors de la sélection du client', l_scope);
            DECLARE
                l_err_code    NUMBER := SQLCODE;
                l_err_message VARCHAR2(4000) := SQLERRM;
            BEGIN
                l_json := JSON_OBJECT(
                    'status' VALUE 'error',
                    'errors' VALUE JSON_ARRAY(
                        JSON_OBJECT('code' VALUE l_err_code, 'message' VALUE l_err_message)
                    )
                );
                RETURN l_json;
            END;
    END select_client;


    -- CREATE
    FUNCTION create_client(
        p_id_client              IN NUMBER,
        p_nom                    IN VARCHAR2,
        p_prenom                 IN VARCHAR2,
        p_telephone              IN VARCHAR2,
        p_courriel               IN VARCHAR2,
        p_numero_permis          IN VARCHAR2,
        p_date_expiration_permis IN DATE
    ) RETURN VARCHAR2 AS
        l_scope  logger_logs.scope%TYPE := gc_scope_prefix || 'create_client';
        l_params logger.tab_param;
        l_json   VARCHAR2(4000);
    BEGIN
        logger.append_param(l_params, 'p_id_client: ', p_id_client);
        logger.append_param(l_params, 'p_nom: ', p_nom);
        logger.append_param(l_params, 'p_prenom: ', p_prenom);
        logger.append_param(l_params, 'p_telephone: ', p_telephone);
        logger.append_param(l_params, 'p_courriel: ', p_courriel);
        logger.append_param(l_params, 'p_numero_permis: ', p_numero_permis);
        logger.append_param(l_params, 'p_date_expiration_permis: ', p_date_expiration_permis);
        logger.log('>>>DÉBUT de la procédure', l_scope, NULL, l_params);

        INSERT INTO client (
            id_client, nom, prenom, telephone, courriel, numero_permis, date_expiration_permis
        )
        VALUES (
            p_id_client, p_nom, p_prenom, p_telephone, p_courriel, p_numero_permis, p_date_expiration_permis
        );

        l_json := JSON_OBJECT(
            'status' VALUE 'success',
            'data'   VALUE JSON_OBJECT('id_client' VALUE p_id_client)
        );

        logger.log('>>>FIN de la procédure', l_scope);
        RETURN l_json;
    EXCEPTION
        WHEN OTHERS THEN
            logger.log_error('Erreur lors de la création du client', l_scope);
            DECLARE
                l_err_code    NUMBER := SQLCODE;
                l_err_message VARCHAR2(4000) := SQLERRM;
            BEGIN
                l_json := JSON_OBJECT(
                    'status' VALUE 'error',
                    'errors' VALUE JSON_ARRAY(
                        JSON_OBJECT('code' VALUE l_err_code, 'message' VALUE l_err_message)
                    )
                );
                RETURN l_json;
            END;
    END create_client;


    -- UPDATE
    FUNCTION update_client(
        p_id_client              IN NUMBER,
        p_nom                    IN VARCHAR2,
        p_prenom                 IN VARCHAR2,
        p_telephone              IN VARCHAR2,
        p_courriel               IN VARCHAR2,
        p_numero_permis          IN VARCHAR2,
        p_date_expiration_permis IN DATE
    ) RETURN VARCHAR2 AS
        l_scope  logger_logs.scope%TYPE := gc_scope_prefix || 'update_client';
        l_params logger.tab_param;
        l_json   VARCHAR2(4000);
    BEGIN
        logger.append_param(l_params, 'p_id_client: ', p_id_client);
        logger.append_param(l_params, 'p_nom: ', p_nom);
        logger.append_param(l_params, 'p_prenom: ', p_prenom);
        logger.append_param(l_params, 'p_telephone: ', p_telephone);
        logger.append_param(l_params, 'p_courriel: ', p_courriel);
        logger.append_param(l_params, 'p_numero_permis: ', p_numero_permis);
        logger.append_param(l_params, 'p_date_expiration_permis: ', p_date_expiration_permis);
        logger.log('>>>DÉBUT de la procédure', l_scope, NULL, l_params);

        UPDATE client
        SET nom                    = p_nom,
            prenom                 = p_prenom,
            telephone              = p_telephone,
            courriel               = p_courriel,
            numero_permis          = p_numero_permis,
            date_expiration_permis = p_date_expiration_permis
        WHERE id_client = p_id_client;

        l_json := JSON_OBJECT(
            'status' VALUE 'success',
            'data'   VALUE JSON_OBJECT('id_client' VALUE p_id_client)
        );

        logger.log('>>>FIN de la procédure', l_scope);
        RETURN l_json;
    EXCEPTION
        WHEN OTHERS THEN
            logger.log_error('Erreur lors de la mise à jour du client', l_scope);
            DECLARE
                l_err_code    NUMBER := SQLCODE;
                l_err_message VARCHAR2(4000) := SQLERRM;
            BEGIN
                l_json := JSON_OBJECT(
                    'status' VALUE 'error',
                    'errors' VALUE JSON_ARRAY(
                        JSON_OBJECT('code' VALUE l_err_code, 'message' VALUE l_err_message)
                    )
                );
                RETURN l_json;
            END;
    END update_client;


    -- DELETE
    FUNCTION delete_client(
        p_id_client IN NUMBER
    ) RETURN VARCHAR2 AS
        l_scope  logger_logs.scope%TYPE := gc_scope_prefix || 'delete_client';
        l_params logger.tab_param;
        l_json   VARCHAR2(4000);
    BEGIN
        logger.append_param(l_params, 'p_id_client: ', p_id_client);
        logger.log('>>>DÉBUT de la procédure', l_scope, NULL, l_params);

        DELETE FROM client
        WHERE id_client = p_id_client;

        l_json := JSON_OBJECT(
            'status' VALUE 'success',
            'data'   VALUE JSON_OBJECT('id_client' VALUE p_id_client)
        );

        logger.log('>>>FIN de la procédure', l_scope);
        RETURN l_json;
    EXCEPTION
        WHEN OTHERS THEN
            logger.log_error('Erreur lors de la suppression du client', l_scope);
            DECLARE
                l_err_code    NUMBER := SQLCODE;
                l_err_message VARCHAR2(4000) := SQLERRM;
            BEGIN
                l_json := JSON_OBJECT(
                    'status' VALUE 'error',
                    'errors' VALUE JSON_ARRAY(
                        JSON_OBJECT('code' VALUE l_err_code, 'message' VALUE l_err_message)
                    )
                );
                RETURN l_json;
            END;
    END delete_client;

END client_API;