import { Router } from "express";
import {
  lirePaiements,
  creerPaiement,
  modifierPaiement,
  supprimerPaiement,
} from "../controllers/paiement.mjs";

const router = Router();

router.get("/", lirePaiements);
router.get("/:id", lirePaiements);
router.post("/", creerPaiement);
router.put("/:id", modifierPaiement);
router.delete("/:id", supprimerPaiement);

export default router;