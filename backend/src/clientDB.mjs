import { oracledb } from "./lib/db.js";
import logger from "./lib/logger.mjs";

function erreur(status, title, detail, code) {
  return {
    errors: [{
      status: String(status),
      title,
      detail,
      code: String(code),
      meta: { timestamp: new Date().toISOString() },
    }],
  };
}

// Extrait un message lisible de n'importe quel type d'erreur lancée
function detailsErreur(err) {
  console.error("ERREUR BRUTE:", typeof err, err);
  if (err instanceof Error) {
    return { message: err.message, code: err.errorNum ?? -999, trace: err.stack };
  }
  if (typeof err === "string") {
    return { message: err, code: -999, trace: err };
  }
  let texte;
  try { texte = JSON.stringify(err); } catch { texte = String(err); }
  return { message: texte ?? "Erreur inconnue (valeur lancée vide)", code: -999, trace: texte };
}

function normaliser(texte, statusCode = 200) {
  let retour;
  try {
    retour = JSON.parse(texte);
  } catch {
    return erreur(500, "Erreur de parsing",
      "La réponse Oracle n'est pas un JSON valide.", -998);
  }

  if (retour.meta?.statusCode) return retour;

  // CORRECTION : on ne renvoie tel quel que les erreurs déjà normalisées
  // (sans "status"). Le JSON d'erreur du package contient "status":"error"
  // et doit passer par la traduction ci-dessous.
  if (!retour.status && Array.isArray(retour.errors) && retour.errors.length > 0) return retour;

  if (retour.status === "success") {
    return {
      data: retour.data,
      meta: { status: "success", statusCode, timestamp: new Date().toISOString() },
    };
  }

  if (retour.status === "error" && Array.isArray(retour.errors)) {
    const e = retour.errors[0] ?? {};
    const code = Number(e.code);
    if (code === 100 || code === 1403)
      return erreur(404, "Client non trouvé", "Aucun client trouvé pour cet id_client.", code);
    if (code === -1)
      return erreur(409, "Client déjà existant", e.message, code);
    if (code === -2292)
      return erreur(409, "Suppression impossible", "Ce client est lié à des locations.", code);
    if (code === -1400 || code === -1722)
      return erreur(400, "Données invalides", e.message, code);
    return erreur(500, "Erreur Oracle", e.message, code);
  }

  return erreur(500, "Format de réponse inattendu", texte, -997);
}

async function appeler(sql, binds, statusCode, commit = false) {
  let connection;
  try {
    connection = await oracledb.getConnection("default");
    logger.log("info", "Connexion réussie à la base de données Oracle");

    const result = await connection.execute(
      sql,
      {
        reto: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 4000 },
        ...binds,
      },
      { autoCommit: false }
    );

    const reponse = normaliser(result.outBinds.reto, statusCode);
    if (commit) {
      if (reponse.data) await connection.commit();
      else await connection.rollback();
    }
    return reponse;
  } catch (err) {
    if (connection && commit) {
      try { await connection.rollback(); } catch {}
    }
    const d = detailsErreur(err);
    logger.log("error", `${d.code} ${d.message}`);
    return erreur(500, "Erreur serveur", d.message, d.code);
  } finally {
    if (connection) {
      try { await connection.close(); } catch (err) { logger.error(err); }
    }
  }
}

function lireId(p_id) {
  const id = Number(p_id);
  return Number.isInteger(id) && id > 0 ? id : null;
}

function champs(client) {
  if (!client || typeof client !== "object") return null;
  const date = new Date(client.date_expiration_permis);
  if (isNaN(date.getTime())) return null;
  return {
    nom: client.nom,
    prenom: client.prenom,
    telephone: client.telephone ?? null,
    courriel: client.courriel,
    numero_permis: client.numero_permis,
    date_expiration_permis: { val: date, type: oracledb.DATE },
  };
}

export async function getClient(p_id_client) {
  if (p_id_client !== undefined) {
    const id = lireId(p_id_client);
    if (!id)
      return erreur(400, "Paramètre invalide", "id_client doit être un entier positif.", -1);
    return appeler(
      `BEGIN :reto := client_API.select_client(:id_client); END;`,
      { id_client: id },
      200
    );
  }

  let connection;
  try {
    connection = await oracledb.getConnection("default");
    logger.log("info", "Connexion réussie à la base de données Oracle");

    const result = await connection.execute(
      `SELECT id_client, nom, prenom, telephone, courriel,
              numero_permis, date_expiration_permis
         FROM client
        ORDER BY id_client`,
      [],
      { outFormat: oracledb.OUT_FORMAT_OBJECT }
    );

    return {
      data: result.rows.map((r) => ({
        id_client: r.ID_CLIENT,
        nom: r.NOM,
        prenom: r.PRENOM,
        telephone: r.TELEPHONE,
        courriel: r.COURRIEL,
        numero_permis: r.NUMERO_PERMIS,
        date_expiration_permis: r.DATE_EXPIRATION_PERMIS,
      })),
      meta: { status: "success", statusCode: 200, timestamp: new Date().toISOString() },
    };
  } catch (err) {
    const d = detailsErreur(err);
    logger.log("error", `${d.code} ${d.message}`);
    return erreur(500, "Erreur serveur", d.message, d.code);
  } finally {
    if (connection) {
      try { await connection.close(); } catch (err) { logger.error(err); }
    }
  }
}

export async function insertClient(client) {
  if (!client)
    return erreur(400, "Paramètre client invalide", "Le corps de la requête est vide.", -1);

  const id = lireId(client.id_client);
  const binds = champs(client);
  if (!id || !binds)
    return erreur(400, "Données invalides",
      "id_client et date_expiration_permis (AAAA-MM-JJ) sont requis.", -1);

  return appeler(
    `BEGIN :reto := client_API.create_client(
        :id_client, :nom, :prenom, :telephone, :courriel,
        :numero_permis, :date_expiration_permis); END;`,
    { id_client: id, ...binds },
    201,
    true
  );
}

export async function updateClient(p_id_client, client) {
  if (!p_id_client || !client)
    return erreur(404, "Paramètres invalides", "id null lors de la maj du client", -1);

  const id = lireId(p_id_client);
  const binds = champs(client);
  if (!id || !binds)
    return erreur(400, "Données invalides",
      "id_client et date_expiration_permis (AAAA-MM-JJ) sont requis.", -1);

  return appeler(
    `BEGIN :reto := client_API.update_client(
        :id_client, :nom, :prenom, :telephone, :courriel,
        :numero_permis, :date_expiration_permis); END;`,
    { id_client: id, ...binds },
    200,
    true
  );
}

export async function deleteClient(p_id_client) {
  const id = lireId(p_id_client);
  if (!id)
    return erreur(400, "Paramètre manquant", "Le paramètre p_id_client est requis.", -1);

  return appeler(
    `BEGIN :reto := client_API.delete_client(:id_client); END;`,
    { id_client: id },
    200,
    true
  );
}