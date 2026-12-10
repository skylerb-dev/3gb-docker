import logger from "../lib/logger.mjs";

import {
  getEmployes,
  insertEmploye,
  updateEmploye,
  deleteEmploye,
} from "../models/accord_employes.mjs";

function codeHttp(obj) {
  if (obj?.meta?.statusCode)
    return Number(obj.meta.statusCode);

  if (obj?.errors?.[0]?.status)
    return Number(obj.errors[0].status);

  return 200;
}

function repondre(res, reponse) {
  const code = codeHttp(reponse);
  logger.log("info", `Code HTTP envoyé: ${code}`);
  res.status(code).json(reponse);
}

// GET /api/accord/employes
// GET /api/accord/employes/:id
export async function lireEmployes(req, res) {
  repondre(res, await getEmployes(req.params.id));
}

// POST /api/accord/employes
export async function creerEmploye(req, res) {
  repondre(res, await insertEmploye(req.body));
}

// PUT /api/accord/employes/:id
export async function modifierEmploye(req, res) {
  repondre(res, await updateEmploye(req.params.id, req.body));
}

// DELETE /api/accord/employes/:id
export async function supprimerEmploye(req, res) {
  repondre(res, await deleteEmploye(req.params.id));
}