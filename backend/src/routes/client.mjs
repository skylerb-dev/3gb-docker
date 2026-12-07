import { Router } from "express";
import * as ctrl from "../controllers/client.mjs";

const router = Router();

router.get("/",       ctrl.lireClient);
router.get("/:id",    ctrl.lireClient);
router.post("/",      ctrl.creerClient);
router.put("/:id",    ctrl.modifierClient);
router.put("/",       ctrl.modifierClient);
router.delete("/:id", ctrl.supprimerClient);

export default router;