// v5 : le pool de db.js (oracle-db:1521/FREEPDB1) remplace dbconfig.mjs
import { oracledb } from "./lib/db.js";
import logger from "./lib/logger.mjs";

/**
 * Récupère un voitures par son ID, ou tous les voitures si l'ID est absent.
 * @param {number} [p_id_voitures] - ID du voitures ; undefined pour GET /api/voitures.
 * @returns {Object} - Détails du voitures (objet JS, pas stringifié).
 */
export async function getVoitures(p_id_voitures) {
  let connection;
  try {
    connection = await oracledb.getConnection("default");
    logger.log("info", "Connexion réussie à la base de données Oracle");

const result = await connection.execute(
  `BEGIN
     :reto := voiture_api.select_voiture(:id_voitures);
   END;`,
  {
    // 32767 : taille max d'un VARCHAR2 en PL/SQL. Avec 4000, la liste
    // complete des voitures depasse vite la limite (ORA-06502).
    reto: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 32767 },
    // null : voitures_tapi.get_voitures retourne tous les voitures
    id_voitures: p_id_voitures ?? null,
  }
);


    let retour;
    try {
      retour = JSON.parse(result.outBinds.reto);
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

    // Format JSON:API attendu
    if (retour.data && retour.meta) {
      return retour;
    }
    if (retour.errors && Array.isArray(retour.errors)) {
      return { errors: retour.errors };
    }
    // Sinon, erreur inconnue
    return {
      errors: [{
        status: "500",
        title: "Format de réponse inattendu",
        detail: JSON.stringify(retour),
        code: "-997",
        meta: { timestamp: new Date().toISOString() }
      }]
    };
  } catch (err) {
    logger.log("error", err);
    logger.log("error", "errorNum" + err.errorNum);
    if (err.errorNum == 20001) {
      return {
        errors: [{
          status: "404",
          title: "Voitures non trouvé",
          detail: "Aucun voitures trouvé pour cette recherche",
          code: "-2",
          meta: { timestamp: new Date().toISOString() }
        }]
      };
    }
    return {
      errors: [{
        status: "500",
        title: "Erreur serveur from get",
        detail: "Erreur non attrapée dans le catch",
        code: "-999",
        meta: { timestamp: new Date().toISOString() },
        hi : "hi hi yes the code has update",
        erroar : String(err)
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
 * Met à jour les informations d'un voitures.
 * @param {number} p_id_voitures - ID du voitures à mettre à jour.
 * @param {Object} voitures - Objet contenant les informations du voitures.
 * @returns {string} - Résultat de la mise à jour en JSON.
 */
export async function updateVoitures(p_id_voitures, voitures) {
  if (!p_id_voitures || !voitures) {
    return {
      errors: [{
        status: "404",
        title: "Paramètres invalides",
        detail: "id null lors de la maj du voitures",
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
         :reto := voitures_api.update_voiture(:credit, :id_voitures, :nom_voitures, :description_voitures, :test);
       END;`,
      {
        reto: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 4000 },
        id_voitures: p_id_voitures,
        nom_voitures: voitures.NOM_COURS,
        description_voitures: voitures.DESCRIPTION_COURS,
        credit: voitures.CREDIT,
        test: "N",
      }
    );

    await connection.commit();
    let retour;
    try {
      retour = JSON.parse(result.outBinds.reto);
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
        title: "Format de réponse inattendu",
        detail: JSON.stringify(retour),
        code: "-997",
        meta: { timestamp: new Date().toISOString() }
      }]
    };
  } catch (err) {
    logger.log("error", err);
    if (err.errorNum === 1403) {
      return {
        errors: [{
          status: "404",
          title: "ID de voitures inexistant.",
          detail: "Aucun voitures trouvé pour cet id_voitures!",
          code: "-1403",
          meta: { timestamp: new Date().toISOString() }
        }]
      };
    }
    return {
      errors: [{
        status: "500",
        title: "Erreur serveur from update",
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
 * Insère un nouveau voitures dans la base de données.
 * @param {Object} voitures - Objet contenant les informations du voitures.
 * @returns {string} - Résultat de l'insertion en JSON.
 */
export async function insertVoitures(voitures) {
  if (!voitures) {
    return {
      errors: [{
        status: "400",
        title: "Paramètre voitures invalide",
        detail: "Le paramètre voitures est invalide.",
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
         :reto := voiture_api.insert_voiture(:credit, :nom_voitures, :description_voitures, :test);
       END;`,
      {
        reto: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 4000 },
        nom_voitures: voitures.NOM_COURS,
        description_voitures: voitures.DESCRIPTION_COURS,
        credit: voitures.CREDIT,
        test: "N",
      }
    );

    await connection.commit();
    logger.log("info", "Voitures inséré avec succès.");
    logger.log("info", result.outBinds.reto);
    let retour;
    try {
      retour = JSON.parse(result.outBinds.reto);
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
      // Pour une création, statusCode 201
      retour.meta = retour.meta || {};
      retour.meta.status = "success";
      retour.meta.statusCode = 201;
      return retour;
    }
    if (retour.errors && Array.isArray(retour.errors)) {
      return { errors: retour.errors };
    }
    return {
      errors: [{
        status: "500",
        title: "Format de réponse inattendu",
        detail: JSON.stringify(retour),
        code: "-997",
        meta: { timestamp: new Date().toISOString() }
      }]
    };
  } catch (err) {
    logger.log("error", err);
    return {
      errors: [{
        status: "500",
        title: "Erreur serveur from insert",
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
 * Supprime un voitures par son ID.
 * @param {number} p_id_voitures - ID du voitures à supprimer.
 * @returns {string} - Résultat de la suppression en JSON.
 */
export async function deleteVoitures(p_id_voitures) {
  if (!p_id_voitures) {
    return {
      errors: [{
        status: "400",
        title: "Paramètre manquant",
        detail: "Le paramètre p_id_voitures est requis.",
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
         :reto := voiture_api.delete_voiture(:id_voitures, :test);
       END;`,
      {
        reto: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 4000 },
        id_voitures: p_id_voitures,
        test: "N",
      }
    );

    let retour;
    try {
      retour = JSON.parse(result.outBinds.reto);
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
        title: "Format de réponse inattendu",
        detail: JSON.stringify(retour),
        code: "-997",
        meta: { timestamp: new Date().toISOString() }
      }]
    };
  } catch (err) {
    logger.log("error", err);
    // Gestion Oracle : 20001 ou 1403 = id inexistant => 404
    if (err.errorNum === 20001 || err.errorNum === 1403) {
      return {
        errors: [{
          status: "404",
          title: "Voitures non trouvé",
          detail: "Aucun voitures trouvé pour cette suppression",
          code: "-2",
          meta: { timestamp: new Date().toISOString() }
        }]
      };
    }
    return {
      errors: [{
        status: "500",
        title: "Erreur serveur from del",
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
