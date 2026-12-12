// ============================================================================
// controllers/paiement.mjs - lit req, choisit le code HTTP, repond en JSON
// Aucun SQL ici : il reste dans paiementDB.mjs.
// Pas de try/catch : Express 5 envoie une promesse rejetee au
// middleware d'erreur de server.js.
// ============================================================================

import logger from "../lib/logger.mjs";
import {
  getPaiements,
  insertPaiement,
  updatePaiement,
  deletePaiement,
} from "../paiementDB.mjs";

function codeHttp(obj) {
  if (obj?.meta?.statusCode) {
    return obj.meta.statusCode;
  }
  if (obj?.errors?.[0]?.status) {
    return Number(obj.errors[0].status);
  }
  return 200;
}

function repondre(res, reponse) {
  const code = codeHttp(reponse);
  logger.log("info", `Code HTTP envoyé: ${code}`);
  res.status(code).json(reponse);
}

// GET /api/paiements et GET /api/paiements/:id
export async function lirePaiements(req, res) {
  repondre(res, await getPaiements(req.params.id));
}

// POST /api/paiements : req.body est deja converti par express.json()
export async function creerPaiement(req, res) {
  repondre(res, await insertPaiement(req.body));
}

// PUT /api/paiements/:id
export async function modifierPaiement(req, res) {
  repondre(res, await updatePaiement(req.params.id, req.body));
}

// DELETE /api/paiements/:id
export async function supprimerPaiement(req, res) {
  repondre(res, await deletePaiement(req.params.id));
}