import { appelerTapi } from "../lib/tapi.mjs";

export function getEmployes(idEmploye) {
  return appelerTapi(
    `BEGIN :reto := accord.employe_tapi.get_employe(:id_employe); END;`,
    { id_employe: idEmploye ?? null }
  );
}

export function insertEmploye(employe) {
  return appelerTapi(
    `BEGIN
       :reto := accord.employe_tapi.ins_employe(
         :nom, :prenom, :courriel, :mot_de_passe, :type_emploi, :test
       );
     END;`,
    {
      nom: employe.NOM,
      prenom: employe.PRENOM,
      courriel: employe.COURRIEL,
      mot_de_passe: employe.MOT_DE_PASSE,
      type_emploi: employe.TYPE_EMPLOI,
      test: "N",
    },
    { commit: true }
  );
}

export function updateEmploye(idEmploye, employe) {
  return appelerTapi(
    `BEGIN
       :reto := accord.employe_tapi.upd_employe(
         :id_employe, :nom, :prenom, :courriel, :mot_de_passe, :type_emploi, :test
       );
     END;`,
    {
      id_employe: idEmploye,
      nom: employe.NOM ?? null,
      prenom: employe.PRENOM ?? null,
      courriel: employe.COURRIEL ?? null,
      mot_de_passe: employe.MOT_DE_PASSE ?? null,
      type_emploi: employe.TYPE_EMPLOI ?? null,
      test: "N",
    },
    { commit: true }
  );
}

export function deleteEmploye(idEmploye) {
  return appelerTapi(
    `BEGIN
       :reto := accord.employe_tapi.del_employe(:id_employe, :test);
     END;`,
    {
      id_employe: idEmploye,
      test: "N",
    },
    { commit: true }
  );
}