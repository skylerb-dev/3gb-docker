import { oracledb } from "./lib/db.js";
import logger from "./lib/logger.mjs";

function parserReponseOracle(rawJson, fallbackTitle = "Format de réponse inattendu") {
  let retour;
  try {
    retour = JSON.parse(rawJson);
  } catch (e) {
    return {
      errors: [{
        status: "500",
        title: "Erreur de parsing",
        detail: "La réponse Oracle n'est pas un JSON valide.",
        code: "-998",
        meta: { timestamp: new Date().toISOString() }
      }]
    };
  }

  if (retour.data && retour.meta) {
    return retour;
  }
  if (retour.errors && Array.isArray(retour.errors)) {
    return { errors: retour.errors };
  }
  return {
    errors: [{
      status: "500",
      title: fallbackTitle,
      detail: JSON.stringify(retour),
      code: "-997",
      meta: { timestamp: new Date().toISOString() }
    }]
  };
}

/**
 * Récupère un paiement par son ID (ou selon la logique de paiement_API.select_paiement).
 * @param {number} [p_id_paiement] - ID du paiement.
 * @returns {Object} - Détails du paiement ou erreur JSON:API.
 */
export async function getPaiements(p_id_paiement) {
  let connection;
  try {
    connection = await oracledb.getConnection("default");
    logger.log("info", "Connexion réussie à la base de données Oracle");

    const result = await connection.execute(
      `BEGIN
         :reto := ${SCHEMA}.paiement_API.select_paiement(:p_id_paiement);
       END;`,
      {
        reto: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 32767 },
        p_id_paiement: p_id_paiement ?? null,
      }
    );

    return parserReponseOracle(result.outBinds.reto);
  } catch (err) {
    logger.log("error", err);
    logger.log("error", "errorNum: " + err.errorNum);
    if (err.errorNum === 20001 || err.errorNum === 20002 || err.errorNum === 1403) {
      return {
        errors: [{
          status: "404",
          title: "Paiement non trouvé",
          detail: "Aucun paiement trouvé pour cette recherche",
          code: String(err.errorNum ? -err.errorNum : -2),
          meta: { timestamp: new Date().toISOString() }
        }]
      };
    }
    return {
      errors: [{
        status: "500",
        title: "Erreur serveur from getPaiements",
        detail: "Erreur non attrapée dans le catch",
        code: "-999",
        meta: { timestamp: new Date().toISOString() },
        erreur: String(err)
      }]
    };
  } finally {
    if (connection) {
      try {
        await connection.close();
      } catch (err) {
        logger.error(err);
      }
    }
  }
}

/**
 * Insère un nouveau paiement dans la base de données.
 * @param {Object} paiement - Objet contenant les informations du paiement.
 * @returns {Object} - Résultat de l'insertion en JSON.
 */
export async function insertPaiement(paiement) {
  if (!paiement) {
    return {
      errors: [{
        status: "400",
        title: "Paramètre paiement invalide",
        detail: "Le paramètre paiement est invalide.",
        code: "-1",
        meta: { timestamp: new Date().toISOString() }
      }]
    };
  }

  let connection;
  try {
    connection = await oracledb.getConnection("default");
    logger.log("info", "Connexion réussie à la base de données Oracle");

    const result = await connection.execute(
      `BEGIN
         :reto := ${SCHEMA}.paiement_API.insert_paiement(
           :p_id_paiement,
           :p_montant,
           :p_date_paiement,
           :p_mode_paiement,
           :p_statut,
           :p_id_location
         );
       END;`,
      {
        reto: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 4000 },
        p_id_paiement: paiement.id_paiement ?? paiement.ID_PAIEMENT ?? null,
        p_montant: paiement.montant ?? paiement.MONTANT ?? null,
        p_date_paiement: paiement.date_paiement ?? paiement.DATE_PAIEMENT ?? null,
        p_mode_paiement: paiement.mode_paiement ?? paiement.MODE_PAIEMENT ?? null,
        p_statut: paiement.statut ?? paiement.STATUT ?? null,
        p_id_location: paiement.id_location ?? paiement.ID_LOCATION ?? null,
      }
    );

    await connection.commit();
    logger.log("info", "Paiement inséré avec succès.");
    logger.log("info", result.outBinds.reto);

    const retour = parserReponseOracle(result.outBinds.reto);
    if (retour.data && retour.meta) {
      retour.meta = retour.meta || {};
      retour.meta.status = "success";
      retour.meta.statusCode = 201;
    }
    return retour;
  } catch (err) {
    logger.log("error", err);
    return {
      errors: [{
        status: "500",
        title: "Erreur serveur from insertPaiement",
        detail: "Erreur non attrapée dans le catch",
        code: "-9999",
        meta: { timestamp: new Date().toISOString() }
      }]
    };
  } finally {
    if (connection) {
      try {
        await connection.close();
      } catch (err) {
        logger.error(err);
      }
    }
  }
}

/**
 * Met à jour les informations d'un paiement.
 * @param {number} p_id_paiement - ID du paiement à mettre à jour.
 * @param {Object} paiement - Objet contenant les informations à mettre à jour.
 * @returns {Object} - Résultat de la mise à jour en JSON.
 */
export async function updatePaiement(p_id_paiement, paiement) {
  if (!p_id_paiement || !paiement) {
    return {
      errors: [{
        status: "400",
        title: "Paramètres invalides",
        detail: "ID ou données manquants lors de la mise à jour du paiement",
        code: "-1",
        meta: { timestamp: new Date().toISOString() }
      }]
    };
  }

  let connection;
  try {
    connection = await oracledb.getConnection("default");
    logger.log("info", "Connexion réussie à la base de données Oracle");

    const result = await connection.execute(
      `BEGIN
         :reto := ${SCHEMA}.paiement_API.update_paiement(
           :p_id_paiement,
           :p_montant,
           :p_statut
         );
       END;`,
      {
        reto: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 4000 },
        p_id_paiement: p_id_paiement,
        p_montant: paiement.montant ?? paiement.MONTANT ?? null,
        p_statut: paiement.statut ?? paiement.STATUT ?? null,
      }
    );

    await connection.commit();
    return parserReponseOracle(result.outBinds.reto);
  } catch (err) {
    logger.log("error", err);
    if (err.errorNum === 1403 || err.errorNum === 20002) {
      return {
        errors: [{
          status: "404",
          title: "ID de paiement inexistant.",
          detail: "Aucun paiement trouvé pour cet id_paiement!",
          code: String(-err.errorNum),
          meta: { timestamp: new Date().toISOString() }
        }]
      };
    }
    return {
      errors: [{
        status: "500",
        title: "Erreur serveur from updatePaiement",
        detail: "Erreur non attrapée dans le catch",
        code: "-999",
        meta: { timestamp: new Date().toISOString() }
      }]
    };
  } finally {
    if (connection) {
      try {
        await connection.close();
      } catch (err) {
        logger.error(err);
      }
    }
  }
}

/**
 * Supprime un paiement par son ID.
 * @param {number} p_id_paiement - ID du paiement à supprimer.
 * @returns {Object} - Résultat de la suppression en JSON.
 */
export async function deletePaiement(p_id_paiement) {
  if (!p_id_paiement) {
    return {
      errors: [{
        status: "400",
        title: "Paramètre manquant",
        detail: "Le paramètre p_id_paiement est requis.",
        code: "-1",
        meta: { timestamp: new Date().toISOString() }
      }]
    };
  }

  let connection;
  try {
    connection = await oracledb.getConnection("default");
    logger.log("info", "Connexion réussie à la base de données Oracle");

    const result = await connection.execute(
      `BEGIN
         :reto := ${SCHEMA}.paiement_API.delete_paiement(:p_id_paiement);
       END;`,
      {
        reto: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 4000 },
        p_id_paiement: p_id_paiement,
      }
    );

    await connection.commit();
    return parserReponseOracle(result.outBinds.reto);
  } catch (err) {
    logger.log("error", err);
    if (err.errorNum === 20001 || err.errorNum === 20002 || err.errorNum === 1403) {
      return {
        errors: [{
          status: "404",
          title: "Paiement non trouvé",
          detail: "Aucun paiement trouvé pour cette suppression",
          code: "-2",
          meta: { timestamp: new Date().toISOString() }
        }]
      };
    }
    return {
      errors: [{
        status: "500",
        title: "Erreur serveur from deletePaiement",
        detail: "Erreur non attrapée dans le catch",
        code: "-999",
        meta: { timestamp: new Date().toISOString() }
      }]
    };
  } finally {
    if (connection) {
      try {
        await connection.close();
      } catch (err) {
        logger.error(err);
      }
    }
  }
}