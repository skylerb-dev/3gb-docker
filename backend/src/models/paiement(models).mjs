// =====================================================================
// models/paiement.mjs - Acces aux donnees des paiements via TAPI
//
// Qualifie chaque appel par le schema de l'equipe (ex. : accord.paiement_API)
// et utilise appelerTapi() sans connaitre HTTP.
// =====================================================================

import { appelerTapi } from "../lib/tapi.mjs";

const SCHEMA = "accord"; // Verifiez le nom exact du schema de votre equipe

/**
 * Recupere un paiement par son ID, ou tous les paiements si l'ID est absent.
 * @param {number} [idPaiement]
 */
export function getPaiements(idPaiement) {
  return appelerTapi(
    `BEGIN :reto := ${SCHEMA}.paiement_API.select_paiement(:id_paiement); END;`,
    { id_paiement: idPaiement ?? null }
  );
}

/**
 * Insere un nouveau paiement.
 * @param {Object} paiement - Adaptez les cles selon les colonnes de votre table PAIEMENT
 */
export function insertPaiement(paiement) {
  return appelerTapi(
    `BEGIN
       :reto := ${SCHEMA}.paiement_API.insert_paiement(
         :id_location,
         :montant,
         :date_paiement,
         :mode_paiement
       );
     END;`,
    {
      id_location: paiement.ID_LOCATION ?? paiement.id_location,
      montant: paiement.MONTANT ?? paiement.montant,
      date_paiement: paiement.DATE_PAIEMENT ?? paiement.date_paiement ?? null,
      mode_paiement: paiement.MODE_PAIEMENT ?? paiement.mode_paiement,
    },
    { commit: true }
  );
}

/**
 * Met a jour un paiement existant.
 * @param {number} idPaiement
 * @param {Object} paiement
 */
export function updatePaiement(idPaiement, paiement) {
  return appelerTapi(
    `BEGIN
       :reto := ${SCHEMA}.paiement_API.update_paiement(
         :id_paiement,
         :id_location,
         :montant,
         :date_paiement,
         :mode_paiement
       );
     END;`,
    {
      id_paiement: idPaiement,
      id_location: paiement.ID_LOCATION ?? paiement.id_location,
      montant: paiement.MONTANT ?? paiement.montant,
      date_paiement: paiement.DATE_PAIEMENT ?? paiement.date_paiement ?? null,
      mode_paiement: paiement.MODE_PAIEMENT ?? paiement.mode_paiement,
    },
    { commit: true }
  );
}

/**
 * Supprime un paiement.
 * @param {number} idPaiement
 */
export function deletePaiement(idPaiement) {
  return appelerTapi(
    `BEGIN :reto := ${SCHEMA}.paiement_API.delete_paiement(:id_paiement); END;`,
    { id_paiement: idPaiement },
    { commit: true }
  );
}