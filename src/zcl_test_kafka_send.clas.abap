CLASS zcl_test_kafka_send DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .
ENDCLASS.



CLASS ZCL_TEST_KAFKA_SEND IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    out->write( '--- STEP 1: OAUTH2 AUTHENTICATION ---' ).

    DATA: lv_access_token TYPE string.

    TRY.
        " 1. Retrieve the OAuth 2.0 access token
        DATA(lo_token_dest) = cl_http_destination_provider=>create_by_url(
          i_url = 'https://95f9af01trial.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials'
        ).
        DATA(lo_token_client) = cl_web_http_client_manager=>create_by_http_destination( lo_token_dest ).
        DATA(lo_token_req) = lo_token_client->get_http_request( ).

        " NEW CREDENTIALS SAVED HERE (using escaped pipe '\|' for string templates)
        DATA(lv_credentials) = |sb-892d4b5b-38cf-4e33-b1f9-a83e6a771b63!b656948\|it-rt-95f9af01trial!b26655:69e99055-437d-475e-8aa6-3cb3459c1653$IuJxepk8hh_SxnFPc2b6fHIiNSmWrbc8Y556RuvpMRo=|.
        lo_token_req->set_header_field( i_name = 'Authorization' i_value = |Basic { cl_web_http_utility=>encode_base64( lv_credentials ) }| ).

        DATA(lo_token_res) = lo_token_client->execute( if_web_http_client=>post ).
        DATA(lv_json_raw) = lo_token_res->get_text( ).

        " Token extraction using Regex
        FIND REGEX '"access_token"\s*:\s*"([^"]+)"' IN lv_json_raw SUBMATCHES lv_access_token.

        IF lv_access_token IS INITIAL.
          out->write( '❌ FAILED: The access token is empty. Check your client ID / secret.' ).
          RETURN.
        ENDIF.

        out->write( '--- STEP 2: DISPATCH TO SAP CPI (INBOUND) ---' ).

        " 2. Prepare the outbound destination for CPI
        DATA(lo_cpi_dest) = cl_http_destination_provider=>create_by_url(
          i_url = 'https://95f9af01trial.it-cpitrial05-rt.cfapps.us10-001.hana.ondemand.com/http/v1/orders'
        ).
        DATA(lo_cpi_client) = cl_web_http_client_manager=>create_by_http_destination( lo_cpi_dest ).
        DATA(lo_cpi_req) = lo_cpi_client->get_http_request( ).

        " Hardcoded JSON test payload representing an order record
        DATA(lv_order_json) = |\{"order_id":"BOUCLE-01","client_name":"Test Full API","amount":100,"currency":"MAD","status":"NEW"\}|.

        lo_cpi_req->set_text( lv_order_json ).
        lo_cpi_req->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
        lo_cpi_req->set_header_field( i_name = 'Authorization' i_value = |Bearer { lv_access_token }| ).

        DATA(lo_cpi_res) = lo_cpi_client->execute( if_web_http_client=>post ).
        DATA(lv_status_code) = lo_cpi_res->get_status( )-code.

        out->write( |CPI HTTP Status Code: { lv_status_code }| ).

        " Real status check
        IF lv_status_code = 200 OR lv_status_code = 202.
          out->write( '✅ SUCCESS! Message reached CPI and forwarded to Kafka!' ).
        ELSEIF lv_status_code = 403.
          out->write( '❌ FAILED (403 Forbidden): Your service instance lacks the ESBMessaging.send role.' ).
        ELSE.
          out->write( '❌ FAILED: Check your CPI deployment or endpoints.' ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_error).
        out->write( 'TECHNICAL NETWORK ERROR:' ).
        out->write( lx_error->get_text( ) ).
    ENDTRY.

    out->write( '--- END OF TEST ---' ).
  ENDMETHOD.
ENDCLASS.
