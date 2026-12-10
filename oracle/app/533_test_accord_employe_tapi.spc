CREATE OR REPLACE PACKAGE test_employe_tapi AS

--%suite(Tests employe)
--%suitepath(alltests)
--%rollback(manual)

-- Tests positifs

--%test(Test recherche employe)
PROCEDURE test_get_employe;

--%test(Test modification employe)
PROCEDURE test_upd_employe;

--%test(Test suppression employe)
PROCEDURE test_del_employe;

--%test(Test creation employe)
PROCEDURE test_ins_employe;

-- Tests negatifs

--%test(Test recherche employe inexistant)
PROCEDURE test_get_employe_inexistant;

--%test(Test modification employe inexistant)
PROCEDURE test_upd_employe_inexistant;

--%test(Test suppression employe inexistant)
PROCEDURE test_del_employe_inexistant;

--%test(Test creation employe avec valeur nulle)
PROCEDURE test_ins_employe_null;

END test_employe_tapi;
/