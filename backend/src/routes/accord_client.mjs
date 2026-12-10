import { Router } from "express";
import * as ctrl from "../controllers/accord_clients.mjs";

const router = Router();
router.get("/", ctrl.lireClients);
router.get("/:id", ctrl.lireClients);
router.post("/", ctrl.creerClient);
router.put("/:id", ctrl.modifierClient);
router.delete("/:id", ctrl.supprimerClient);

export default router;