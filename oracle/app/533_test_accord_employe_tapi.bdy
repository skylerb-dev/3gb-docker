CREATE OR REPLACE PACKAGE BODY test_employe_tapi AS

-- 1. Test GET positif
PROCEDURE test_get_employe AS
    l_reponse VARCHAR2(4000);
    l_id NUMBER;
BEGIN
    l_reponse := employe_tapi.get_employe(1);

    l_id := TO_NUMBER(JSON_VALUE(l_reponse, '$.data[0].id'));

    ut.expect(l_id).to_equal(1);
END test_get_employe;


-- 2. Test UPDATE positif
PROCEDURE test_upd_employe AS
    l_reponse VARCHAR2(4000);
    l_id NUMBER;
BEGIN
    l_reponse := employe_tapi.upd_employe(
        p_id_employe => 1,
        p_nom => 'Roy',
        p_test => 'O'
    );

    l_id := TO_NUMBER(JSON_VALUE(l_reponse, '$.data.id'));

    ut.expect(l_id).to_equal(1);

    ROLLBACK;
END test_upd_employe;


-- 3. Test DELETE positif
PROCEDURE test_del_employe AS
    l_reponse VARCHAR2(4000);
    l_code NUMBER;
BEGIN
    l_reponse := employe_tapi.del_employe(5, 'O');

    l_code := TO_NUMBER(JSON_VALUE(l_reponse, '$.meta.statusCode'));

    ut.expect(l_code).to_equal(200);

    ROLLBACK;
END test_del_employe;


-- 4. Test INSERT positif
PROCEDURE test_ins_employe AS
    l_reponse VARCHAR2(4000);
    l_id NUMBER;
BEGIN
    l_reponse := employe_tapi.ins_employe(
        'Test', 'Jean', 'test@test.com',
        'test123', 'Employe', 'O'
    );

    l_id := TO_NUMBER(JSON_VALUE(l_reponse, '$.data.id'));

    ut.expect(l_id).to_be_greater_than(0);

    ROLLBACK;
END test_ins_employe;


-- 5. Test GET negatif
PROCEDURE test_get_employe_inexistant AS
    l_reponse VARCHAR2(4000);
    l_code NUMBER;
BEGIN
    l_reponse := employe_tapi.get_employe(-1);

    l_code := TO_NUMBER(JSON_VALUE(l_reponse, '$.errors[0].status'));

    ut.expect(l_code).to_equal(404);
END test_get_employe_inexistant;


-- 6. Test UPDATE negatif
PROCEDURE test_upd_employe_inexistant AS
    l_reponse VARCHAR2(4000);
    l_code NUMBER;
BEGIN
    l_reponse := employe_tapi.upd_employe(
        p_id_employe => -1,
        p_nom => 'Test',
        p_test => 'O'
    );

    l_code := TO_NUMBER(JSON_VALUE(l_reponse, '$.errors[0].status'));

    ut.expect(l_code).to_equal(404);

    ROLLBACK;
END test_upd_employe_inexistant;


-- 7. Test DELETE negatif
PROCEDURE test_del_employe_inexistant AS
    l_reponse VARCHAR2(4000);
    l_code NUMBER;
BEGIN
    l_reponse := employe_tapi.del_employe(-1, 'O');

    l_code := TO_NUMBER(JSON_VALUE(l_reponse, '$.errors[0].status'));

    ut.expect(l_code).to_equal(404);

    ROLLBACK;
END test_del_employe_inexistant;


-- 8. Test INSERT negatif
PROCEDURE test_ins_employe_null AS
    l_reponse VARCHAR2(4000);
    l_code NUMBER;
BEGIN
    l_reponse := employe_tapi.ins_employe(
        NULL, 'Jean', 'test@test.com',
        'test123', 'Employe', 'O'
    );

    l_code := TO_NUMBER(JSON_VALUE(l_reponse, '$.errors[0].status'));

    ut.expect(l_code).to_equal(400);

    ROLLBACK;
END test_ins_employe_null;

END test_employe_tapi;
/