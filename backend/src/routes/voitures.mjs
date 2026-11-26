// =====================================================================
// routes/voitures.mjs - associe un verbe HTTP et une URL a une fonction
//
// Le prefixe /api/voitures est donne une seule fois, dans server.js.
// Pour /api/voitures/5, Express place "5" dans req.params.id.
// Les requetes OPTIONS (pre-vol CORS) sont traitees par cors().
//
//   GET    /api/voitures      -> getVoitures()
//   GET    /api/voitures/5    -> getVoitures(5)
//   POST   /api/voitures      -> insertVoitures(body)
//   PUT    /api/voitures/5    -> updateVoitures(5, body)
//   PUT    /api/voitures      -> updateVoitures(undefined) : 404 comme en v4
//   DELETE /api/voitures/5    -> deleteVoitures(5)
// =====================================================================

import { Router } from "express";
import * as ctrl from "../controllers/voitures.mjs";

const router = Router();

router.get("/",       ctrl.lireVoitures);
router.get("/:id",    ctrl.lireVoitures);
router.post("/",      ctrl.creerVoitures);
router.put("/:id",    ctrl.modifierVoitures);
// PUT sans id : voituresDB renvoie le meme 404 que serveur-APIv4
// (« id null lors de la maj du voitures ») au lieu de « route invalide »
router.put("/",       ctrl.modifierVoitures);
router.delete("/:id", ctrl.supprimerVoitures);

export default router;
