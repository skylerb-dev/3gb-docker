CREATE OR REPLACE PACKAGE BODY employe_tapi AS

gc_scope_prefix CONSTANT VARCHAR2(261) :=
    lower($$plsql_unit_owner || '.' || $$plsql_unit) || '.';


FUNCTION get_employe(
    p_id_employe IN NUMBER DEFAULT NULL,
    p_debut IN NUMBER DEFAULT 0,
    p_limite IN NUMBER DEFAULT 25,
    p_taille IN NUMBER DEFAULT 25
)
RETURN VARCHAR2 AS

/**
* Description: Recherche un employe selon son identifiant.
*
* @example: employe_tapi.get_employe(1);
*
* @issue: aucun probleme connu
*
* @author: Abdullah
* @created: 2026-11-08
* @param: p_id_employe: identifiant de employe recherche
* @return: reponse JSON contenant les informations de employe ou une erreur
*/

 l_json_employes VARCHAR2(4000);
l_error_code NUMBER;


l_scope logger_logs.scope%type := gc_scope_prefix || 'get_employe';
l_params logger.tab_param;

BEGIN

    logger.append_param(l_params, 'p_id_employe: ', p_id_employe);
    logger.log('>>>DEBUT de la fonction', l_scope, NULL, l_params);

    SELECT JSON_ARRAYAGG(
    JSON_OBJECT(
        'type' VALUE 'employe',
        'id' VALUE id_employe,
        'attributes' VALUE JSON_OBJECT(
            'nom' VALUE nom,
            'prenom' VALUE prenom,
            'courriel' VALUE courriel,
            'typeEmploi' VALUE type_emploi
        )
    )
    ORDER BY id_employe
)
INTO l_json_employes
FROM (
    SELECT id_employe, nom, prenom, courriel, type_emploi
    FROM employe
    WHERE id_employe = COALESCE(p_id_employe, id_employe)
    ORDER BY id_employe
    OFFSET p_debut ROWS
    FETCH NEXT
        CASE
            WHEN p_limite > 0 THEN LEAST(p_limite, p_taille)
            ELSE p_taille
        END
    ROWS ONLY
);
IF l_json_employes IS NULL THEN
    RETURN JSON_OBJECT(
        'errors' VALUE JSON_ARRAY(
            JSON_OBJECT(
                'status' VALUE '404',
                'title' VALUE 'Employe non trouve',
                'detail' VALUE 'Aucun employe trouve pour cette recherche',
                'code' VALUE '-20001'
            )
        )
    );
END IF;

    logger.log('>>>FIN de la fonction', l_scope, NULL, l_params);

RETURN JSON_OBJECT(
    'data' VALUE l_json_employes FORMAT JSON,
    'meta' VALUE JSON_OBJECT(
        'status' VALUE 'success',
        'statusCode' VALUE 200,
        'pagination' VALUE JSON_OBJECT(
            'offset' VALUE p_debut,
            'limit' VALUE CASE
                WHEN p_limite > 0 THEN LEAST(p_limite, p_taille)
                ELSE p_taille
            END
        )
    )
);

EXCEPTION


    WHEN OTHERS THEN
    ROLLBACK;
    l_error_code := SQLCODE;
        logger.log_error('erreur recherche employe', l_scope, NULL, l_params);

        RETURN JSON_OBJECT(
    'errors' VALUE JSON_ARRAY(
        JSON_OBJECT(
            'status' VALUE '500',
            'title' VALUE 'Erreur système',
            'detail' VALUE 'Erreur lors de la recherche des employes',
            'code' VALUE TO_CHAR(l_error_code)
        )
    )
);

END get_employe;



FUNCTION upd_employe(
    p_id_employe IN NUMBER,
    p_nom IN VARCHAR2 DEFAULT NULL,
    p_prenom IN VARCHAR2 DEFAULT NULL,
    p_courriel IN VARCHAR2 DEFAULT NULL,
    p_mot_de_passe IN VARCHAR2 DEFAULT NULL,
    p_type_emploi IN VARCHAR2 DEFAULT NULL,
    p_test IN VARCHAR2 DEFAULT 'N'
)
RETURN VARCHAR2 AS

/**
* Description: Modifie le nom de un employe selon son identifiant.
*
* @example: employe_tapi.upd_employe(1, 'Roy');
*
* @issue: aucun probleme connu
*
* @author: Abdullah
* @created: 2026-11-08
* @param: p_id_employe: identifiant de employe a modifier
* @param: p_nom: nouveau nom de employe
* @return: reponse JSON confirmant la modification ou indiquant une erreur
*/

l_scope logger_logs.scope%type := gc_scope_prefix || 'upd_employe';
l_params logger.tab_param;

BEGIN

    logger.append_param(l_params, 'p_id_employe: ', p_id_employe);
    logger.append_param(l_params, 'p_nom: ', p_nom);
    logger.log('>>>DEBUT de la fonction', l_scope, NULL, l_params);

    UPDATE employe
SET nom = COALESCE(p_nom, nom),
    prenom = COALESCE(p_prenom, prenom),
    courriel = COALESCE(p_courriel, courriel),
    mot_de_passe = COALESCE(p_mot_de_passe, mot_de_passe),
    type_emploi = COALESCE(p_type_emploi, type_emploi)
WHERE id_employe = p_id_employe;

    IF SQL%ROWCOUNT = 0 THEN
    RETURN JSON_OBJECT(
        'errors' VALUE JSON_ARRAY(
            JSON_OBJECT(
                'status' VALUE '404',
                'code' VALUE '-2',
                'message' VALUE 'employe inexistant'
            )
        )
    );
END IF;

    IF p_test = 'N' THEN
    COMMIT;
END IF;

    logger.log('>>>FIN de la fonction', l_scope, NULL, l_params);

    RETURN JSON_OBJECT(
    'data' VALUE JSON_OBJECT(
        'type' VALUE 'employe',
        'id' VALUE p_id_employe
    ),
    'meta' VALUE JSON_OBJECT(
        'status' VALUE 'success',
        'statusCode' VALUE 200
    )
);

EXCEPTION

    WHEN OTHERS THEN
        logger.log_error('erreur modification employe', l_scope, NULL, l_params);

        RETURN JSON_OBJECT(
            'errors' VALUE JSON_ARRAY(
                JSON_OBJECT(
                    'code' VALUE SQLCODE,
                    'message' VALUE SQLERRM
                )
            )
        );

END upd_employe;



FUNCTION del_employe(
    p_id_employe IN NUMBER,
    p_test IN VARCHAR2 DEFAULT 'N'
)
RETURN VARCHAR2 AS

/**
* Description: Supprime un employe selon son identifiant.
*
* @example: employe_tapi.del_employe(1);
*
* @issue: aucun probleme connu
*
* @author: Abdullah
* @created: 2026-11-08
* @param: p_id_employe: identifiant de employe a supprimer
* @return: reponse JSON confirmant la suppression ou indiquant une erreur
*/

l_scope logger_logs.scope%type := gc_scope_prefix || 'del_employe';
l_params logger.tab_param;

BEGIN

    logger.append_param(l_params, 'p_id_employe: ', p_id_employe);
    logger.log('>>>DEBUT de la fonction', l_scope, NULL, l_params);

    DELETE FROM employe
    WHERE id_employe = p_id_employe;

    IF SQL%ROWCOUNT = 0 THEN
    RETURN JSON_OBJECT(
        'errors' VALUE JSON_ARRAY(
            JSON_OBJECT(
                'status' VALUE '404',
                'code' VALUE '-2',
                'message' VALUE 'employe inexistant'
            )
        )
    );
END IF;

    IF p_test = 'N' THEN
    COMMIT;
END IF;

    logger.log('>>>FIN de la fonction', l_scope, NULL, l_params);

    RETURN JSON_OBJECT(
    'data' VALUE JSON_OBJECT(
        'type' VALUE 'employe',
        'id' VALUE p_id_employe
    ),
    'meta' VALUE JSON_OBJECT(
        'status' VALUE 'success',
        'statusCode' VALUE 200
    )
);

EXCEPTION

    WHEN OTHERS THEN
        logger.log_error('erreur suppression employe', l_scope, NULL, l_params);

        RETURN JSON_OBJECT(
            'errors' VALUE JSON_ARRAY(
                JSON_OBJECT(
                    'code' VALUE SQLCODE,
                    'message' VALUE SQLERRM
                )
            )
        );

END del_employe;



FUNCTION ins_employe(
    p_nom IN VARCHAR2,
    p_prenom IN VARCHAR2,
    p_courriel IN VARCHAR2,
    p_mot_de_passe IN VARCHAR2,
    p_type_emploi IN VARCHAR2,
    p_test IN VARCHAR2 DEFAULT 'N'
)
RETURN VARCHAR2 AS

/**
* Description: Ajoute un nouvel employe dans la base de donnees.
*
* @example: employe_tapi.ins_employe('Gagnon', 'Julie', 'julie@test.com', 'test123', 'gestionnaire');
*
* @issue: aucun probleme connu
*
* @author: Abdullah
* @created: 2026-11-08
* @param: p_nom: nom du nouvel employe
* @param: p_prenom: prenom du nouvel employe
* @param: p_courriel: adresse courriel du nouvel employe
* @param: p_mot_de_passe: mot de passe du nouvel employe
* @param: p_type_emploi: type de emploi du nouvel employe
* @return: reponse JSON confirmant la creation ou indiquant une erreur
*/

l_scope logger_logs.scope%type := gc_scope_prefix || 'ins_employe';
l_params logger.tab_param;
l_id_employe employe.id_employe%type;

BEGIN

    logger.append_param(l_params, 'p_nom: ', p_nom);
    logger.append_param(l_params, 'p_prenom: ', p_prenom);
    logger.append_param(l_params, 'p_courriel: ', p_courriel);
    logger.append_param(l_params, 'p_type_emploi: ', p_type_emploi);
    logger.log('>>>DEBUT de la fonction', l_scope, NULL, l_params);

    IF p_nom IS NULL
   OR p_prenom IS NULL
   OR p_courriel IS NULL
   OR p_mot_de_passe IS NULL
   OR p_type_emploi IS NULL THEN

    RETURN JSON_OBJECT(
        'errors' VALUE JSON_ARRAY(
            JSON_OBJECT(
                'status' VALUE '400',
                'message' VALUE 'Champ obligatoire manquant'
            )
        )
    );

END IF;

    INSERT INTO employe
    (nom, prenom, courriel, mot_de_passe, type_emploi)
    VALUES
    (p_nom, p_prenom, p_courriel, p_mot_de_passe, p_type_emploi)
    RETURNING id_employe INTO l_id_employe;
    IF p_test = 'N' THEN
    COMMIT;
END IF;

    logger.log('>>>FIN de la fonction', l_scope, NULL, l_params);

   RETURN JSON_OBJECT(
    'data' VALUE JSON_OBJECT(
        'type' VALUE 'employe',
        'id' VALUE l_id_employe,
        'attributes' VALUE JSON_OBJECT(
            'nom' VALUE p_nom,
            'prenom' VALUE p_prenom,
            'courriel' VALUE p_courriel,
            'typeEmploi' VALUE p_type_emploi
        )
    ),
    'meta' VALUE JSON_OBJECT(
        'status' VALUE 'success',
        'statusCode' VALUE 201
    )
);

EXCEPTION



    WHEN dup_val_on_index THEN
    ROLLBACK;
    RETURN JSON_OBJECT(
        'errors' VALUE JSON_ARRAY(
            JSON_OBJECT(
                'status' VALUE '409',
                'title' VALUE 'Employe existe deja',
                'detail' VALUE 'Conflit lors de la creation de employe',
                'code' VALUE '-1'
            )
        )
    );

    WHEN OTHERS THEN
    ROLLBACK;
    logger.log_error('erreur creation employe', l_scope, NULL, l_params);

    RETURN JSON_OBJECT(
        'errors' VALUE JSON_ARRAY(
            JSON_OBJECT(
                'status' VALUE '500',
                'title' VALUE 'Erreur système',
                'detail' VALUE 'Erreur lors de la creation de employe'
            )
        )
    );

END ins_employe;

END employe_tapi;
/