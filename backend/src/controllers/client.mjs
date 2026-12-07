import logger from "../lib/logger.mjs";
import {
  getClient,
  insertClient,
  updateClient,
  deleteClient,
} from "../clientDB.mjs";

function codeHttp(obj) {
  if (obj?.meta?.statusCode) return Number(obj.meta.statusCode);
  if (obj?.errors?.[0]?.status) return Number(obj.errors[0].status);
  return 200;
}

function repondre(res, reponse) {
  const code = codeHttp(reponse);
  logger.log("info", `Code HTTP envoyé: ${code}`);
  res.status(code).json(reponse);
}

export async function lireClient(req, res) {
  repondre(res, await getClient(req.params.id));
}

export async function creerClient(req, res) {
  repondre(res, await insertClient(req.body));
}

export async function modifierClient(req, res) {
  repondre(res, await updateClient(req.params.id, req.body));
}

export async function supprimerClient(req, res) {
  repondre(res, await deleteClient(req.params.id));
}