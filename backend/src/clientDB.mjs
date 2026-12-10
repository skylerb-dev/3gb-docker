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
    if (code === -1400 || code === -1722 || code === -1843 || code === -1861 || code === -12899)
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
        reto: { dir: oracledb.BIND_OUT, type: oracledb.STRING, maxSize: 32767 },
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

function champs(client, { requireDate = true } = {}) {
  if (!client || typeof client !== "object") return null;

  const src = client?.data?.attributes ?? client;
  const rawDate =
    src.date_expiration_permis ??
    src.dateExpirationPermis ??
    src.DATE_EXPIRATION_PERMIS ??
    null;

  let dateBind = null;
  if (rawDate !== null && rawDate !== undefined && rawDate !== "") {
    const date = new Date(rawDate);
    if (isNaN(date.getTime())) return null;
    dateBind = { val: date, type: oracledb.DATE };
  } else if (requireDate) {
    return null;
  }

  return {
    nom: src.nom ?? src.NOM ?? null,
    prenom: src.prenom ?? src.PRENOM ?? null,
    telephone: src.telephone ?? src.TELEPHONE ?? null,
    courriel: src.courriel ?? src.COURRIEL ?? null,
    numero_permis: src.numero_permis ?? src.numeroPermis ?? src.NUMERO_PERMIS ?? null,
    date_expiration_permis: dateBind,
  };
}

export async function getClient(p_id_client) {
  if (p_id_client !== undefined) {
    const id = lireId(p_id_client);
    if (!id)
      return erreur(400, "Paramètre invalide", "id_client doit être un entier positif.", -1);
    return appeler(
      `BEGIN :reto := accord.client_tapi.get_client(:id_client); END;`,
      { id_client: id },
      200
    );
  }

  return appeler(
    `BEGIN :reto := accord.client_tapi.get_client(NULL); END;`,
    {},
    200
  );
}

export async function insertClient(client) {
  if (!client)
    return erreur(400, "Paramètre client invalide", "Le corps de la requête est vide.", -1);

  const binds = champs(client, { requireDate: true });
  if (!binds)
    return erreur(400, "Données invalides",
      "date_expiration_permis (AAAA-MM-JJ) est requis et doit être une date valide.", -1);

  return appeler(
    `BEGIN :reto := accord.client_tapi.ins_client(
        :nom, :prenom, :telephone, :courriel,
        :numero_permis, :date_expiration_permis, :test); END;`,
    { ...binds, test: "N" },
    201,
    true
  );
}

export async function updateClient(p_id_client, client) {
  if (!p_id_client || !client)
    return erreur(400, "Paramètres invalides", "id et corps de requête requis pour la maj du client.", -1);

  const id = lireId(p_id_client);
  const binds = champs(client, { requireDate: false });
  if (!id || !binds)
    return erreur(400, "Données invalides",
      "id_client doit être un entier positif et la date d'expiration valide.", -1);

  return appeler(
    `BEGIN :reto := accord.client_tapi.upd_client(
        :id_client, :nom, :prenom, :telephone, :courriel,
        :numero_permis, :date_expiration_permis, :test); END;`,
    { id_client: id, ...binds, test: "N" },
    200,
    true
  );
}

export async function deleteClient(p_id_client) {
  const id = lireId(p_id_client);
  if (!id)
    return erreur(400, "Paramètre manquant", "Le paramètre p_id_client est requis.", -1);

  return appeler(
    `BEGIN :reto := accord.client_tapi.del_client(:id_client, :test); END;`,
    { id_client: id, test: "N" },
    200,
    true
  );
}