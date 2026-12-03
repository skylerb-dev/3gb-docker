// =====================================================================
// controllers/voitures.mjs - lit req, choisit le code HTTP, repond en JSON
//
// Remplace get_voitures, ins_voitures, upd_voitures et del_voitures de
// serveur-APIv4. Aucun SQL ici : il reste dans voituresDB.mjs.
// Pas de try/catch : Express 5 envoie une promesse rejetee au
// middleware d'erreur de server.js.
// =====================================================================

import logger from "../lib/logger.mjs";
import {
  getVoitures,
  insertVoitures,
  updateVoitures,
  deleteVoitures,
} from "../voituresDB.mjs";

// Meme regle que serveur-APIv4 : le code HTTP vient de la reponse
// construite par voituresDB.mjs.
function codeHttp(obj) {
  if (obj?.meta?.statusCode)
    return obj.meta.statusCode;
  if (obj?.errors?.[0]?.status)
    return Number(obj.errors[0].status);
  return 200;
}

function repondre(res, reponse) {
  const code = codeHttp(reponse);
  logger.log("info", `Code HTTP envoyé: ${code}`);
  res.status(code).json(reponse);
}

// GET /api/voitures et GET /api/voitures/:id
// req.params.id est undefined sur /api/voitures : getVoitures() renvoie la liste.
export async function lireVoitures(req, res) {
  repondre(res, await getVoitures(req.params.id));
}

// POST /api/voitures : req.body est deja converti par express.json()
export async function creerVoitures(req, res) {
  repondre(res, await insertVoitures(req.body));
}

// PUT /api/voitures/:id
export async function modifierVoitures(req, res) {
  repondre(res, await updateVoitures(req.params.id, req.body));
}

// DELETE /api/voitures/:id
export async function supprimerVoitures(req, res) {
  repondre(res, await deleteVoitures(req.params.id));
}