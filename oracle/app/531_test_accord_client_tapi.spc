create or replace PACKAGE client_api_tests AS
    --create client
    PROCEDURE test_create_client;

    --select client
    PROCEDURE test_select_client;

    --update client
    PROCEDURE test_update_client;

    --delete client
    PROCEDURE test_delete_client;

END client_api_tests;
