import { Router } from "express";
import * as ctrl from "../controllers/accord_employes.mjs";

const router = Router();

router.get("/", ctrl.lireEmployes);
router.get("/:id", ctrl.lireEmployes);

router.post("/", ctrl.creerEmploye);

router.put("/:id", ctrl.modifierEmploye);
router.put("/", ctrl.modifierEmploye);

router.delete("/:id", ctrl.supprimerEmploye);

export default router;