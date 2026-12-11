-- @author Skyler Bayan
CREATE OR REPLACE PACKAGE BODY voiture_API AS

    -- erreur applicative : aucune voiture ne correspond à l'id
    e_voiture_inconnue   EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_voiture_inconnue, -20001);

    -- erreur applicative : la voiture est louée
    e_voiture_loue       EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_voiture_loue, -20002);

    -- ORA-01400 : NULL dans une colonne NOT NULL lors d'un INSERT
    e_champ_null_insert  EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_champ_null_insert, -1400);

    -- ORA-01407 : NULL dans une colonne NOT NULL lors d'un UPDATE
    e_champ_null_update  EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_champ_null_update, -1407);

    -- ORA-02291 : clé étrangère inexistante (catégorie absente)
    e_categorie_inconnue EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_categorie_inconnue, -2291);

    -- ORA-02292 : enregistrements enfants trouvés (voiture référencée ailleurs)
    e_voiture_referencee EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_voiture_referencee, -2292);

    gc_scope_prefix CONSTANT VARCHAR2(31) := lower($$plsql_unit) || '.';

    /**
- Description   fonction pour insérer une voiture, la clé primaire est générée par la base de données
    *
- @version      2.1.0           ajout du traitement des autres exceptions (OTHERS)
-               2.0.0           retrait du paramètre p_id (clé générée et retournée dans la réponse),
-                               ajout de la gestion des exceptions (champ NULL, catégorie absente) et du logger
    *
- @example      l_reponse := voiture_API.insert_voiture('Toyota', 'Corolla', 2022, 'ABC123', 59.99, 'DISPONIBLE', 1);
    *
- @issue        API Rest pour la table voiture
    *
- @author       Skyler Bayan
- @created      2026-11-8
- @param        p_marque             marque de la voiture
- @param        p_modele             modèle de la voiture
- @param        p_annee              année de la voiture
- @param        p_immatriculation    plaque d'immatriculation de la voiture
- @param        p_prix_journalier    prix de location par jour
- @param        p_statut             statut de la voiture ex.: DISPONIBLE, LOUE
- @param        p_id_categorie       clé de la catégorie de la voiture
- @return       l_reponse            objet JSON avec les données de la voiture créée, incluant la clé primaire générée,
-                                    et un meta (status, statusCode 201)
- @exception    DUP_VAL_ON_INDEX     si l'immatriculation existe déjà, retourné dans un objet JSON
-                                    avec status 400 et code d'erreur -1
- @exception    e_champ_null_insert  si un champ obligatoire est NULL, retourné dans un objet JSON
-                                    avec status 400 et code d'erreur -1400
- @exception    e_categorie_inconnue si la catégorie p_id_categorie n'existe pas, retourné dans un objet JSON
-                                    avec status 400 et code d'erreur -2291
- @exception    OTHERS               toute autre exception non traitée, retourné dans un objet JSON
-                                    avec status 500 et code d'erreur correspondant au SQLCODE
    */
    -- Insert
    FUNCTION insert_voiture (
        p_marque           voiture.marque%TYPE,
        p_modele           voiture.modele%TYPE,
        p_annee            voiture.annee%TYPE,
        p_immatriculation  voiture.immatriculation%TYPE,
        p_prix_journalier  voiture.prix_journalier%TYPE,
        p_statut           voiture.statut%TYPE,
        p_id_categorie     voiture.categorie_voiture_id_categorie%TYPE
    ) RETURN VARCHAR2 IS
        l_scope      logger_logs.scope%type := gc_scope_prefix || 'insert_voiture';
        l_params     logger.tab_param;
        l_id         voiture.id_voiture%TYPE;
        l_reponse    VARCHAR2(4000);
        l_error_code NUMBER;
    BEGIN
        logger.append_param(l_params, 'p_marque', p_marque);
        logger.append_param(l_params, 'p_modele', p_modele);
        logger.append_param(l_params, 'p_annee', p_annee);
        logger.append_param(l_params, 'p_immatriculation', p_immatriculation);
        logger.append_param(l_params, 'p_prix_journalier', p_prix_journalier);
        logger.append_param(l_params, 'p_statut', p_statut);
        logger.append_param(l_params, 'p_id_categorie', p_id_categorie);

        logger.log('>>>DÉBUT de la procédure', l_scope, NULL, l_params);

        -- l'id_voiture est généré par la base de données et récupéré avec RETURNING
        INSERT INTO voiture (
            marque, modele, annee, immatriculation, prix_journalier, statut, categorie_voiture_id_categorie
        ) VALUES (
            p_marque, p_modele, p_annee, p_immatriculation, p_prix_journalier, p_statut, p_id_categorie
        ) RETURNING id_voiture INTO l_id;

        logger.append_param(l_params, 'l_id', l_id);

        l_reponse := JSON_OBJECT(
            'data' VALUE JSON_OBJECT(
                'type'       VALUE 'voiture',
                'id'         VALUE l_id,
                'attributes' VALUE JSON_OBJECT(
                    'marque'          VALUE p_marque,
                    'modele'          VALUE p_modele,
                    'annee'           VALUE p_annee,
                    'immatriculation' VALUE p_immatriculation,
                    'prixJournalier'  VALUE p_prix_journalier,
                    'statut'          VALUE p_statut,
                    'idCategorie'     VALUE p_id_categorie
                )
            ),
            'meta' VALUE JSON_OBJECT(
                'status'     VALUE 'success',
                'statusCode' VALUE 201
            )
        );

        logger.log('>>>FIN de la procédure', l_scope, NULL, l_params);
        RETURN l_reponse;
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            logger.log_error('>>>ERREUR immatriculation déjà existante', l_scope, NULL, l_params);

            l_error_code := sqlcode;
            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '400',
                        'title'   VALUE 'Immatriculation déjà existante',
                        'detail'  VALUE 'Erreur : l''immatriculation ' || p_immatriculation || ' existe déjà',
                        'code'    VALUE TO_CHAR(l_error_code),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
        WHEN e_champ_null_insert THEN
            logger.log_error('>>>ERREUR champ obligatoire NULL lors de l''insertion', l_scope, NULL, l_params);

            l_error_code := sqlcode;
            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '400',
                        'title'   VALUE 'Champ obligatoire manquant',
                        'detail'  VALUE 'Erreur : un champ obligatoire est NULL lors de l''insertion de la voiture',
                        'code'    VALUE TO_CHAR(l_error_code),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
        WHEN e_categorie_inconnue THEN
            logger.log_error('>>>ERREUR catégorie inexistante lors de l''insertion', l_scope, NULL, l_params);

            l_error_code := sqlcode;
            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '400',
                        'title'   VALUE 'Catégorie non trouvée',
                        'detail'  VALUE 'Erreur : la catégorie ' || p_id_categorie || ' n''existe pas',
                        'code'    VALUE TO_CHAR(l_error_code),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
        WHEN OTHERS THEN
            logger.log_error('>>>ERREUR inattendue lors de l''insertion', l_scope, NULL, l_params);

            l_error_code := sqlcode;
            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '500',
                        'title'   VALUE 'Erreur système',
                        'detail'  VALUE 'Erreur OTHERS lors de l''insertion de la voiture',
                        'code'    VALUE TO_CHAR(l_error_code),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
    END insert_voiture;

    /**
- Description   fonction pour sélectionner une voiture à partir de sa clé primaire
    *
- @version      1.2.0           ajout du traitement des autres exceptions (OTHERS)
-               1.1.0           ajout du logger
    *
- @example      l_reponse := voiture_API.select_voiture(1);
    *
- @issue        API Rest pour la table voiture
    *
- @author       Skyler Bayan
- @created      2026-11-8
- @param        p_id                 clé primaire de la voiture à rechercher
- @return       l_reponse            objet JSON avec les données de la voiture et un meta (status, statusCode 200)
- @exception    NO_DATA_FOUND        si aucune voiture ne correspond à p_id, retourné dans un objet JSON
-                                    avec status 404 et code d'erreur -1403
- @exception    OTHERS               toute autre exception non traitée, retourné dans un objet JSON
-                                    avec status 500 et code d'erreur correspondant au SQLCODE
    */
    -- Select
    FUNCTION select_voiture (
        p_id voiture.id_voiture%TYPE
    ) RETURN VARCHAR2 IS
        l_scope     logger_logs.scope%type := gc_scope_prefix || 'select_voiture';
        l_params    logger.tab_param;
        l_json_voi  VARCHAR2(4000);
        l_reponse   VARCHAR2(4000);
        l_error_code NUMBER;
    BEGIN
        logger.append_param(l_params, 'p_id', p_id);

        logger.log('>>>DÉBUT de la procédure', l_scope, NULL, l_params);

        SELECT JSON_OBJECT(
            'type'       VALUE 'voiture',
            'id'         VALUE id_voiture,
            'attributes' VALUE JSON_OBJECT(
                'marque'          VALUE marque,
                'modele'          VALUE modele,
                'annee'           VALUE annee,
                'immatriculation' VALUE immatriculation,
                'prixJournalier'  VALUE prix_journalier,
                'statut'          VALUE statut,
                'idCategorie'     VALUE categorie_voiture_id_categorie
            )
        ) INTO l_json_voi
        FROM voiture
        WHERE id_voiture = p_id;

        l_reponse := JSON_OBJECT(
            'data' VALUE l_json_voi FORMAT JSON,
            'meta' VALUE JSON_OBJECT(
                'status'     VALUE 'success',
                'statusCode' VALUE 200
            )
        );

        logger.log('>>>FIN de la procédure', l_scope, NULL, l_params);
        RETURN l_reponse;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            logger.log_error('>>>ERREUR id_voiture non trouvée', l_scope, NULL, l_params);

            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '404',
                        'title'   VALUE 'Voiture non trouvée',
                        'detail'  VALUE 'Aucune voiture trouvée pour l''identifiant ' || p_id,
                        'code'    VALUE TO_CHAR(-1403),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
        WHEN OTHERS THEN
            logger.log_error('>>>ERREUR inattendue lors de la sélection', l_scope, NULL, l_params);

            l_error_code := sqlcode;
            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '500',
                        'title'   VALUE 'Erreur système',
                        'detail'  VALUE 'Erreur OTHERS lors de la récupération de la voiture',
                        'code'    VALUE TO_CHAR(l_error_code),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
    END select_voiture;

    /**
- Description   fonction pour modifier une voiture existante
    *
- @version      1.2.0           ajout du traitement des autres exceptions (OTHERS)
-               1.1.0           ajout de la gestion des exceptions (immatriculation en double, champ NULL,
-                               catégorie absente) et du logger
    *
- @example      l_reponse := voiture_API.update_voiture(1, 'Toyota', 'Corolla', 2023, 'ABC123', 64.99, 'LOUE', 1);
    *
- @issue        API Rest pour la table voiture
    *
- @author       Skyler Bayan
- @created      2026-11-8
- @param        p_id                 clé primaire de la voiture à modifier
- @param        p_marque             nouvelle marque de la voiture
- @param        p_modele             nouveau modèle de la voiture
- @param        p_annee              nouvelle année de la voiture
- @param        p_immatriculation    nouvelle plaque d'immatriculation de la voiture
- @param        p_prix_journalier    nouveau prix de location par jour
- @param        p_statut             nouveau statut de la voiture ex.: DISPONIBLE, LOUE
- @param        p_id_categorie       nouvelle clé de la catégorie de la voiture
- @return       l_reponse            objet JSON avec les données de la voiture modifiée et un meta (status, statusCode 200)
- @exception    e_voiture_inconnue   si aucune voiture ne correspond à p_id, retourné dans un objet JSON
-                                    avec status 404 et code d'erreur -20001
- @exception    DUP_VAL_ON_INDEX     si l'immatriculation existe déjà pour une autre voiture, retourné dans un objet JSON
-                                    avec status 400 et code d'erreur -1
- @exception    e_champ_null_update  si un champ obligatoire est NULL, retourné dans un objet JSON
-                                    avec status 400 et code d'erreur -1407
- @exception    e_categorie_inconnue si la catégorie p_id_categorie n'existe pas, retourné dans un objet JSON
-                                    avec status 400 et code d'erreur -2291
- @exception    OTHERS               toute autre exception non traitée, retourné dans un objet JSON
-                                    avec status 500 et code d'erreur correspondant au SQLCODE
    */
    -- Update
    FUNCTION update_voiture (
        p_id               voiture.id_voiture%TYPE,
        p_marque           voiture.marque%TYPE,
        p_modele           voiture.modele%TYPE,
        p_annee            voiture.annee%TYPE,
        p_immatriculation  voiture.immatriculation%TYPE,
        p_prix_journalier  voiture.prix_journalier%TYPE,
        p_statut           voiture.statut%TYPE,
        p_id_categorie     voiture.categorie_voiture_id_categorie%TYPE
    ) RETURN VARCHAR2 IS
        l_scope      logger_logs.scope%type := gc_scope_prefix || 'update_voiture';
        l_params     logger.tab_param;
        l_reponse    VARCHAR2(4000);
        l_error_code NUMBER;
    BEGIN
        logger.append_param(l_params, 'p_id', p_id);
        logger.append_param(l_params, 'p_marque', p_marque);
        logger.append_param(l_params, 'p_modele', p_modele);
        logger.append_param(l_params, 'p_annee', p_annee);
        logger.append_param(l_params, 'p_immatriculation', p_immatriculation);
        logger.append_param(l_params, 'p_prix_journalier', p_prix_journalier);
        logger.append_param(l_params, 'p_statut', p_statut);
        logger.append_param(l_params, 'p_id_categorie', p_id_categorie);

        logger.log('>>>DÉBUT de la procédure', l_scope, NULL, l_params);

        UPDATE voiture
        SET    marque                         = p_marque,
               modele                         = p_modele,
               annee                          = p_annee,
               immatriculation                = p_immatriculation,
               prix_journalier                = p_prix_journalier,
               statut                         = p_statut,
               categorie_voiture_id_categorie = p_id_categorie
        WHERE  id_voiture = p_id;

        IF SQL%ROWCOUNT = 0 THEN
            RAISE e_voiture_inconnue;
        END IF;

        l_reponse := JSON_OBJECT(
            'data' VALUE JSON_OBJECT(
                'type'       VALUE 'voiture',
                'id'         VALUE p_id,
                'attributes' VALUE JSON_OBJECT(
                    'marque'          VALUE p_marque,
                    'modele'          VALUE p_modele,
                    'annee'           VALUE p_annee,
                    'immatriculation' VALUE p_immatriculation,
                    'prixJournalier'  VALUE p_prix_journalier,
                    'statut'          VALUE p_statut,
                    'idCategorie'     VALUE p_id_categorie
                )
            ),
            'meta' VALUE JSON_OBJECT(
                'status'     VALUE 'success',
                'statusCode' VALUE 200
            )
        );

        logger.log('>>>FIN de la procédure', l_scope, NULL, l_params);
        RETURN l_reponse;
    EXCEPTION
        WHEN e_voiture_inconnue THEN
            logger.log_error('>>>ERREUR id_voiture inexistante lors de la mise à jour', l_scope, NULL, l_params);

            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '404',
                        'title'   VALUE 'Voiture non trouvée',
                        'detail'  VALUE 'Erreur id inexistant ' || p_id || ' lors de la mise à jour',
                        'code'    VALUE TO_CHAR(-20001),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
        WHEN DUP_VAL_ON_INDEX THEN
            logger.log_error('>>>ERREUR immatriculation déjà existante lors de la mise à jour', l_scope, NULL, l_params);

            l_error_code := sqlcode;
            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '400',
                        'title'   VALUE 'Immatriculation déjà existante',
                        'detail'  VALUE 'Erreur : l''immatriculation ' || p_immatriculation || ' existe déjà pour une autre voiture',
                        'code'    VALUE TO_CHAR(l_error_code),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
        WHEN e_champ_null_update THEN
            logger.log_error('>>>ERREUR champ obligatoire NULL lors de la mise à jour', l_scope, NULL, l_params);

            l_error_code := sqlcode;
            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '400',
                        'title'   VALUE 'Champ obligatoire manquant',
                        'detail'  VALUE 'Erreur : un champ obligatoire est NULL lors de la mise à jour de la voiture ' || p_id,
                        'code'    VALUE TO_CHAR(l_error_code),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
        WHEN e_categorie_inconnue THEN
            logger.log_error('>>>ERREUR catégorie inexistante lors de la mise à jour', l_scope, NULL, l_params);

            l_error_code := sqlcode;
            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '400',
                        'title'   VALUE 'Catégorie non trouvée',
                        'detail'  VALUE 'Erreur : la catégorie ' || p_id_categorie || ' n''existe pas pour la mise à jour de la voiture ' || p_id,
                        'code'    VALUE TO_CHAR(l_error_code),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
        WHEN OTHERS THEN
            logger.log_error('>>>ERREUR inattendue lors de la mise à jour', l_scope, NULL, l_params);

            l_error_code := sqlcode;
            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '500',
                        'title'   VALUE 'Erreur système',
                        'detail'  VALUE 'Erreur OTHERS lors de la mise à jour de la voiture',
                        'code'    VALUE TO_CHAR(l_error_code),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
    END update_voiture;

    /**
- Description   fonction pour supprimer une voiture à partir de sa clé primaire
    *
- @version      1.3.0           ajout de l'exception voiture référencée (ORA-02292)
-               1.2.0           ajout du traitement des autres exceptions (OTHERS)
-               1.1.0           ajout de la validation du statut (voiture louée) et du logger
    *
- @example      l_reponse := voiture_API.delete_voiture(1);
    *
- @issue        API Rest pour la table voiture
    *
- @author       Skyler Bayan
- @created      2026-11-8
- @param        p_id                 clé primaire de la voiture à supprimer
- @return       l_reponse            objet JSON avec le type et l'id de la voiture supprimée et un meta (status, statusCode 200)
- @exception    e_voiture_inconnue   si aucune voiture ne correspond à p_id (ou NO_DATA_FOUND à la lecture du statut),
-                                    retourné dans un objet JSON avec status 404 et code d'erreur -20001
- @exception    e_voiture_loue       si la voiture est louée (statut LOUE), retourné dans un objet JSON
-                                    avec status 409 et code d'erreur -20002
- @exception    e_voiture_referencee si la voiture est référencée par d'autres enregistrements, retourné dans un objet JSON
-                                    avec status 409 et code d'erreur -2292
- @exception    OTHERS               toute autre exception non traitée, retourné dans un objet JSON
-                                    avec status 500 et code d'erreur correspondant au SQLCODE
    */
    -- Delete
    FUNCTION delete_voiture (
        p_id voiture.id_voiture%TYPE
    ) RETURN VARCHAR2 IS
        l_scope     logger_logs.scope%TYPE := gc_scope_prefix || 'delete_voiture';
        l_params    logger.tab_param;
        l_reponse   VARCHAR2(4000);
        l_statut    voiture.statut%TYPE;
        l_error_code NUMBER;
    BEGIN
        logger.append_param(l_params, 'p_id', p_id);

        logger.log('>>>DÉBUT de la procédure', l_scope, NULL, l_params);

        -- lecture du statut de la voiture à supprimer
        -- (NO_DATA_FOUND est traité avec e_voiture_inconnue plus bas)
        SELECT statut
        INTO   l_statut
        FROM   voiture
        WHERE  id_voiture = p_id;

        logger.append_param(l_params, 'l_statut', l_statut);

        IF UPPER(l_statut) = 'LOUE' THEN
            RAISE e_voiture_loue;
        END IF;

        DELETE FROM voiture
        WHERE  id_voiture = p_id;

        IF SQL%ROWCOUNT = 0 THEN
            RAISE e_voiture_inconnue;
        END IF;

        l_reponse := JSON_OBJECT(
            'data' VALUE JSON_OBJECT(
                'type' VALUE 'voiture',
                'id'   VALUE p_id
            ),
            'meta' VALUE JSON_OBJECT(
                'status'     VALUE 'success',
                'statusCode' VALUE 200
            )
        );

        logger.log('>>>FIN de la procédure', l_scope, NULL, l_params);
        RETURN l_reponse;
    EXCEPTION
        WHEN e_voiture_inconnue OR NO_DATA_FOUND THEN
            ROLLBACK;
            logger.log_error('>>>ERREUR id_voiture inexistante lors de la suppression', l_scope, NULL, l_params);

            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '404',
                        'title'   VALUE 'Voiture non trouvée',
                        'detail'  VALUE 'Erreur id inexistant ' || p_id || ' lors de la suppression',
                        'code'    VALUE TO_CHAR(-20001),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
        WHEN e_voiture_loue THEN
            ROLLBACK;
            logger.log_error('>>>ERREUR voiture actuellement louée', l_scope, NULL, l_params);

            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '409',
                        'title'   VALUE 'Voiture louée ne peut pas être supprimée',
                        'detail'  VALUE 'Erreur : la voiture ' || p_id || ' est louée et ne peut pas être supprimée',
                        'code'    VALUE TO_CHAR(-20002),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
        WHEN e_voiture_referencee THEN
            ROLLBACK;
            logger.log_error('>>>ERREUR voiture référencée par d''autres enregistrements', l_scope, NULL, l_params);

            l_error_code := sqlcode;
            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '409',
                        'title'   VALUE 'Voiture référencée',
                        'detail'  VALUE 'Erreur : la voiture ' || p_id || ' est référencée par d''autres enregistrements et ne peut pas être supprimée',
                        'code'    VALUE TO_CHAR(l_error_code),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
        WHEN OTHERS THEN
            ROLLBACK;
            logger.log_error('>>>ERREUR inattendue lors de la suppression', l_scope, NULL, l_params);

            l_error_code := sqlcode;
            l_reponse := JSON_OBJECT(
                'errors' VALUE JSON_ARRAY(
                    JSON_OBJECT(
                        'status'  VALUE '500',
                        'title'   VALUE 'Erreur système',
                        'detail'  VALUE 'Erreur OTHERS lors de la suppression de la voiture',
                        'code'    VALUE TO_CHAR(l_error_code),
                        'meta'    VALUE JSON_OBJECT('timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS'))
                    )
                )
            );
            RETURN l_reponse;
    END delete_voiture;

END voiture_API;
/
SHOW ERRORS;