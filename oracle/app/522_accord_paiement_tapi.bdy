CREATE OR REPLACE PACKAGE BODY paiement_API AS

    e_paiement_inconnu EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_paiement_inconnu, -20002);

    FUNCTION insert_paiement (
        p_id_paiement     paiement.id_paiement%TYPE,
        p_montant         paiement.montant%TYPE,
        p_date_paiement   paiement.date_paiement%TYPE,
        p_mode_paiement   paiement.mode_paiement%TYPE,
        p_statut          paiement.statut%TYPE,
        p_id_location     paiement.id_location%TYPE
    ) RETURN VARCHAR2 IS
        l_reponse    VARCHAR2(4000);
        l_error_code NUMBER;
    BEGIN
        INSERT INTO paiement (
            id_paiement, montant, date_paiement, mode_paiement, statut, id_location
        ) VALUES (
            p_id_paiement, p_montant, p_date_paiement, p_mode_paiement, p_statut, p_id_location
        );
        
        l_reponse := JSON_OBJECT(
            'data' VALUE JSON_OBJECT(
                'type'       VALUE 'paiement',
                'id'         VALUE p_id_paiement,
                'attributes' VALUE JSON_OBJECT(
                    'montant'      VALUE p_montant,
                    'modePaiement' VALUE p_mode_paiement,
                    'statut'       VALUE p_statut
                )
            ),
            'meta' VALUE JSON_OBJECT(
                'status'     VALUE 'success',
                'statusCode' VALUE 201
            )
        );
        
        RETURN l_reponse;
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            l_error_code := sqlcode;
            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '400',
                        'title'   VALUE 'Paiement déjà existant',
                        'detail'  VALUE 'Erreur : la clé existe déjà',
                        'code'    VALUE TO_CHAR(l_error_code),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
    END insert_paiement;
    
    FUNCTION select_paiement (
        p_id_paiement     paiement.id_paiement%TYPE
    ) RETURN VARCHAR2 IS
        l_json_pai  VARCHAR2(4000);
        l_reponse   VARCHAR2(4000);
    BEGIN
        SELECT JSON_OBJECT(
            'type'       VALUE 'paiement',
            'id'         VALUE id_paiement,
            'attributes' VALUE JSON_OBJECT(
                'montant'      VALUE montant,
                'modePaiement' VALUE mode_paiement,
                'statut'       VALUE statut
            )
        ) INTO l_json_pai
        FROM paiement
        WHERE id_paiement = p_id_paiement;
        
        l_reponse := JSON_OBJECT(
            'data' VALUE l_json_pai FORMAT JSON,
            'meta' VALUE JSON_OBJECT(
                'status'     VALUE 'success',
                'statusCode' VALUE 200
            )
        );

        RETURN l_reponse;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '404',
                        'title'   VALUE 'Paiement non trouvé',
                        'detail'  VALUE 'Aucun paiement trouvé pour l''identifiant ' || p_id_paiement,
                        'code'    VALUE TO_CHAR(-1403),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
    END select_paiement;
    
    FUNCTION update_paiement (
        p_id_paiement     paiement.id_paiement%TYPE,
        p_montant         paiement.montant%TYPE,
        p_statut          paiement.statut%TYPE
    ) RETURN VARCHAR2 IS
        l_reponse VARCHAR2(4000);
    BEGIN
        UPDATE paiement
        SET    montant = p_montant,
               statut  = p_statut
        WHERE  id_paiement = p_id_paiement;

        IF SQL%ROWCOUNT = 0 THEN
            RAISE e_paiement_inconnu;
        END IF;
        
        l_reponse := JSON_OBJECT(
            'data' VALUE JSON_OBJECT(
                'type'       VALUE 'paiement',
                'id'         VALUE p_id_paiement,
                'attributes' VALUE JSON_OBJECT(
                    'montant' VALUE p_montant,
                    'statut'  VALUE p_statut
                )
            ),
            'meta' VALUE JSON_OBJECT(
                'status'     VALUE 'success',
                'statusCode' VALUE 200
            )
        );

        RETURN l_reponse;
    EXCEPTION
        WHEN e_paiement_inconnu THEN
            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '404',
                        'title'   VALUE 'Paiement non trouvé',
                        'detail'  VALUE 'Erreur id inexistant ' || p_id_paiement || ' lors de la mise à jour',
                        'code'    VALUE TO_CHAR(-20002),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
    END update_paiement;

    FUNCTION delete_paiement (
        p_id_paiement     paiement.id_paiement%TYPE
    ) RETURN VARCHAR2 IS
        l_reponse VARCHAR2(4000);
    BEGIN
        DELETE FROM paiement
        WHERE  id_paiement = p_id_paiement;

        IF SQL%ROWCOUNT = 0 THEN
            RAISE e_paiement_inconnu;
        END IF;

        l_reponse := JSON_OBJECT(
            'data' VALUE JSON_OBJECT(
                'type' VALUE 'paiement',
                'id'   VALUE p_id_paiement
            ),
            'meta' VALUE JSON_OBJECT(
                'status'     VALUE 'success',
                'statusCode' VALUE 200
            )
        );

        RETURN l_reponse;
    EXCEPTION
        WHEN e_paiement_inconnu THEN
            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '404',
                        'title'   VALUE 'Paiement non trouvé',
                        'detail'  VALUE 'Erreur id inexistant ' || p_id_paiement || ' lors de la suppression',
                        'code'    VALUE TO_CHAR(-20002),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
    END delete_paiement;

END paiement_API;
/