CLASS zcl_test_kafka_consume DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .
ENDCLASS.



CLASS ZCL_TEST_KAFKA_CONSUME IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    out->write( '--- LECTURE HISTORIQUE KAFKA VIA API REST ---' ).

    TRY.
        " 1. L'URL REST basée sur votre bootstrap.server Python
        " REMPLACEZ 'lkc-VOTRE_VRAI_ID' PAR VOTRE CLUSTER ID !
        DATA(lv_url) = |https://pkc-z9doz.eu-west-1.aws.confluent.cloud/kafka/v3/clusters/lkc-382kkpm/topics/orders/partitions/0/records?offset=0|.
        DATA(lo_destination) = cl_http_destination_provider=>create_by_url( i_url = lv_url ).
        DATA(lo_client) = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        DATA(lo_request) = lo_client->get_http_request( ).

        " 2. Authentification avec votre Username et Password Python
        DATA(lv_credentials) = |CNQGVA3MSAJRNGJS:cfltfKy2kf2tt8VIUwIB8+IUC1TkN+EFCh4fn83dXNZmXG7SFi+1ugeTcQsX1CKQ|.
        DATA(lv_base64_auth) = cl_web_http_utility=>encode_base64( lv_credentials ).
        lo_request->set_header_field( i_name = 'Authorization' i_value = |Basic { lv_base64_auth }| ).

        " 3. Exécution de la lecture
        DATA(lo_response) = lo_client->execute( if_web_http_client=>get ).

        " 4. Affichage du résultat
        DATA(lv_http_code) = lo_response->get_status( )-code.
        out->write( |Code HTTP Confluent : { lv_http_code }| ).

        IF lv_http_code EQ 200.
          out->write( 'Succès ! Voici le JSON contenant les messages :' ).
          out->write( '---------------------------------------------------' ).
          out->write( lo_response->get_text( ) ).
        ELSE.
          out->write( 'Erreur lors de la lecture :' ).
          out->write( lo_response->get_text( ) ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_error).
        out->write( 'Erreur technique ABAP :' ).
        out->write( lx_error->get_text( ) ).
    ENDTRY.

    out->write( '--- FIN DU SCRIPT ---' ).
  ENDMETHOD.
ENDCLASS.
