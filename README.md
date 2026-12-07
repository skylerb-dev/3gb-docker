---
# 🚀 Installation de l'environnement *Location de voiture**
---

Bienvenue ! Ce document vous guide pour installer et utiliser l'environnement de gestion des cours. Suivez les étapes ci-dessous 👇

## 📦 Scripts principaux

- **raccourci_sys.sql** : Liste de commandes à effectuer comme `SYS` dans `freepdb1` ou `orclpdb1` (19c)
- **raccourci_cours.sql** : Liste de commandes à effectuer comme `cours` dans `freepdb1` ou `orclpdb1` (19c) pour créer l'environnement et exécuter les tests

## 👤 Création de l'utilisateur

- creer_client.sql** : Script de création d'un nouvel utilisateur `client`. À exécuter connecté comme `SYS` 
- creer_paiement.sql** : Script de création d'un nouvel utilisateur `paiement`. À exécuter connecté comme `SYS`
- creer_employe.sql** : Script de création d'un nouvel utilisateur `employe`. À exécuter connecté comme `SYS` 
- creer_voiture.sql** : Script de création d'un nouvel utilisateur `voiture`. À exécuter connecté comme `SYS` 

> ⚠️ Pour tous les autres scripts, soyez connecté comme `cours` et assurez-vous que les `@@` sont présents !

## 🛠️ Mise en place de l'environnement

- **creer_env.sql** : Script qui effectue l'appel de tous les autres scripts. À lancer avec `@@creer_env.sql`
- **client.sql** : Script de création et de peuplement de la table `cours`
- **client_tapi.pks** : Script de création du package spec `client_tapi`
- **client_tapi.pkb** : Script de création du package body `client_tapi`
- **test_client_tap.pks** : Script de création du package spec de tests `test_client_tap`
- **test_client_tap.pkb** : Script de création du package body de tests `test_client_tap`
- **exec_tests.sql** : Script d'exécution des tests unitaires

- **creer_env.sql** : Script qui effectue l'appel de tous les autres scripts. À lancer avec `@@creer_env.sql`
- **paiement.sql** : Script de création et de peuplement de la table `paiement`
- **paiement_tapi.pks** : Script de création du package spec `paiement_tapi`
- **paiement_tapi.pkb** : Script de création du package body `paiement_tapi`
- **test_paiement_tap.pks** : Script de création du package spec de tests `test_paiement_tap`
- **test_paiement_tap.pkb** : Script de création du package body de tests `test_paiement_tap`
- **exec_tests.sql** : Script d'exécution des tests unitaires

- **creer_env.sql** : Script qui effectue l'appel de tous les autres scripts. À lancer avec `@@creer_env.sql`
- **employe.sql** : Script de création et de peuplement de la table `employe`
- **employe_tapi.pks** : Script de création du package spec `employe_tapi`
- **employe_tapi.pkb** : Script de création du package body `employe_tapi`
- **test_employe_tap.pks** : Script de création du package spec de tests `test_employe_tap`
- **test_employe_tap.pkb** : Script de création du package body de tests `test_employe_tap`
- **exec_tests.sql** : Script d'exécution des tests unitaires

- **creer_env.sql** : Script qui effectue l'appel de tous les autres scripts. À lancer avec `@@creer_env.sql`
- **voiture.sql** : Script de création et de peuplement de la table `voiture`
- **voiture_tapi.pks** : Script de création du package spec `voiture_tapi`
- **voiture_tapi.pkb** : Script de création du package body `voiture_tapi`
- **test_voiture_tap.pks** : Script de création du package spec de tests `test_voiture_tap`
- **test_voiture_tap.pkb** : Script de création du package body de tests `test_voiture_tap`
- **exec_tests.sql** : Script d'exécution des tests unitaires



---
✨ Bon travail et bonne exploration !

| k | Membre | Entité | Testeur de sa TAPI |
| --- | --- | --- | --- |
| 1 | Alassane  | Clients |  |
| 2 | Rania | Paiements |  |
| 3 | Abdullah | Employes |  |
| 4 | Skyler | Voitures |  |