CLASS lcl_handler DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_item_payload,
        ItemNumber TYPE string,
        Material   TYPE string,
        Quantity   TYPE string,
        Plant      TYPE string,
      END OF ty_item_payload,
      tt_item_payload TYPE STANDARD TABLE OF ty_item_payload WITH EMPTY KEY,

      BEGIN OF ty_header_payload,
        SalesOrderType TYPE string,
        SalesOrg       TYPE string,
        DistrChan      TYPE string,
        Division       TYPE string,
        SoldToParty    TYPE string,
        supplier       TYPE string,
        OrderItemSet   TYPE tt_item_payload,
      END OF ty_header_payload.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Order RESULT result.

    METHODS assign_order_id FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Order~assign_order_id.

    METHODS order_created_event FOR DETERMINE ON SAVE
      IMPORTING keys FOR Order~order_created_event.
ENDCLASS.

CLASS lcl_handler IMPLEMENTATION.

  METHOD get_global_authorizations.
    IF requested_authorizations-%create EQ if_abap_behv=>mk-on.
      result-%create = if_abap_behv=>auth-allowed.
    ENDIF.
    IF requested_authorizations-%update EQ if_abap_behv=>mk-on.
      result-%update = if_abap_behv=>auth-allowed.
    ENDIF.
    IF requested_authorizations-%delete EQ if_abap_behv=>mk-on.
      result-%delete = if_abap_behv=>auth-allowed.
    ENDIF.
  ENDMETHOD.

  METHOD assign_order_id.
    DATA(lv_timestamp) = substring( val = |{ cl_abap_context_info=>get_system_time( ) }| off = 0 len = 6 ).

    MODIFY ENTITIES OF ZI_ORDERS IN LOCAL MODE
      ENTITY Order
        UPDATE FIELDS ( order_id status )
        WITH VALUE #( FOR key IN keys (
          %is_draft  = key-%is_draft
          order_uuid = key-order_uuid
          order_id   = |ORD-{ lv_timestamp }|
          status     = 'NEW'
        ) ).
  ENDMETHOD.

  METHOD order_created_event.
    READ ENTITIES OF ZI_ORDERS IN LOCAL MODE
      ENTITY Order
        FIELDS ( sales_order_type sales_org distr_chan division sold_to_party supplier )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_headers).

    READ ENTITIES OF ZI_ORDERS IN LOCAL MODE
      ENTITY Order BY \_Items
        FIELDS ( item_number material quantity plant )
        WITH CORRESPONDING #( lt_headers )
      RESULT DATA(lt_all_items).

    DATA: lv_access_token TYPE string,
          ls_json_struct  TYPE ty_header_payload.

    LOOP AT lt_headers ASSIGNING FIELD-SYMBOL(<fs_head>).
      TRY.
          CLEAR ls_json_struct.
          ls_json_struct-SalesOrderType = condense( <fs_head>-sales_order_type ).
          ls_json_struct-SalesOrg       = condense( <fs_head>-sales_org ).
          ls_json_struct-DistrChan      = condense( <fs_head>-distr_chan ).
          ls_json_struct-Division       = condense( <fs_head>-division ).
          ls_json_struct-SoldToParty    = condense( <fs_head>-sold_to_party ).
          ls_json_struct-supplier       = condense( <fs_head>-supplier ).

          LOOP AT lt_all_items ASSIGNING FIELD-SYMBOL(<fs_item>) WHERE parent_uuid = <fs_head>-order_uuid.
            APPEND VALUE #(
              ItemNumber = condense( |{ <fs_item>-item_number }| )
              Material   = condense( <fs_item>-material )
              Quantity   = condense( |{ <fs_item>-quantity }| )
              Plant      = condense( <fs_item>-plant )
            ) TO ls_json_struct-OrderItemSet.
          ENDLOOP.

          DATA(lv_final_json) = /ui2/cl_json=>serialize(
              data        = ls_json_struct
              pretty_name = /ui2/cl_json=>pretty_mode-none
          ).

          DATA(lo_token_dest) = cl_http_destination_provider=>create_by_url(
            i_url = 'https://95f9af01trial.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials'
          ).
          DATA(lo_token_client) = cl_web_http_client_manager=>create_by_http_destination( lo_token_dest ).
          DATA(lo_token_req) = lo_token_client->get_http_request( ).

          DATA(lv_credentials) = |sb-892d4b5b-38cf-4e33-b1f9-a83e6a771b63!b656948\|it-rt-95f9af01trial!b26655:69e99055-437d-475e-8aa6-3cb3459c1653$IuJxepk8hh_SxnFPc2b6fHIiNSmWrbc8Y556RuvpMRo=|.
          DATA(lv_base64_auth) = cl_web_http_utility=>encode_base64( lv_credentials ).
          lo_token_req->set_header_field( i_name = 'Authorization' i_value = |Basic { lv_base64_auth }| ).

          DATA(lo_token_res) = lo_token_client->execute( if_web_http_client=>post ).
          DATA(lv_token_response_raw) = lo_token_res->get_text( ).

          CLEAR lv_access_token.
          FIND REGEX '"access_token"\s*:\s*"([^"]+)"' IN lv_token_response_raw SUBMATCHES lv_access_token.

          IF lv_access_token IS NOT INITIAL.
            DATA(lo_cpi_dest) = cl_http_destination_provider=>create_by_url(
              i_url = 'https://95f9af01trial.it-cpitrial05-rt.cfapps.us10-001.hana.ondemand.com/http/v1/orders'
            ).
            DATA(lo_cpi_client) = cl_web_http_client_manager=>create_by_http_destination( lo_cpi_dest ).
            DATA(lo_cpi_request) = lo_cpi_client->get_http_request( ).

            lo_cpi_request->set_text( lv_final_json ).
            lo_cpi_request->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
            lo_cpi_request->set_header_field( i_name = 'Authorization' i_value = |Bearer { lv_access_token }| ).

            DATA(lo_cpi_response) = lo_cpi_client->execute( if_web_http_client=>post ).
          ENDIF.

        CATCH cx_root INTO DATA(lx_error).
          DATA(lv_error_text) = lx_error->get_text( ).
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

CLASS lcl_item_handler DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS calculate_totals FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Item~calculate_totals.
ENDCLASS.

CLASS lcl_item_handler IMPLEMENTATION.
  METHOD calculate_totals.
    " 1. Read modified line items directly from the active draft buffer
    READ ENTITIES OF ZI_ORDERS IN LOCAL MODE
      ENTITY Item
        FIELDS ( parent_uuid material quantity plant unit_code material_name unit_price currency_code )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_items).

    IF lt_items IS INITIAL. RETURN. ENDIF.

    DATA lt_items_to_update TYPE TABLE FOR UPDATE ZI_ORDERS\\Item.

    " 2. Match material master data
    LOOP AT lt_items ASSIGNING FIELD-SYMBOL(<fs_item>).
      DATA(lv_mat) = condense( <fs_item>-material ).
      IF lv_mat IS INITIAL. CONTINUE. ENDIF.

      DATA: lv_exp_name  TYPE ztm_items-material_name,
            lv_exp_plant TYPE ztm_items-plant,
            lv_exp_unit  TYPE ztm_items-unit_code,
            lv_exp_price TYPE ztm_items-unit_price,
            lv_exp_curr  TYPE ztm_items-currency_code VALUE 'EUR'.

      CASE lv_mat.
        WHEN '54'.
          lv_exp_name  = 'Microcontroller Unit'.
          lv_exp_plant = 'FR10'.
          lv_exp_unit  = 'PCE'.
          lv_exp_price = '10.00'.
        WHEN '88'.
          lv_exp_name  = 'Flash Storage Array'.
          lv_exp_plant = 'US02'.
          lv_exp_unit  = 'PCE'.
          lv_exp_price = '50.00'.
        WHEN '12'.
          lv_exp_name  = 'Fiber Optic Cable'.
          lv_exp_plant = 'FR10'.
          lv_exp_unit  = 'MTR'.
          lv_exp_price = '5.50'.
        WHEN '34'.
          lv_exp_name  = 'Gateway Switch'.
          lv_exp_plant = 'DE12'.
          lv_exp_unit  = 'PCE'.
          lv_exp_price = '120.00'.
        WHEN '90'.
          lv_exp_name  = 'Ethernet Transceiver'.
          lv_exp_plant = 'UK05'.
          lv_exp_unit  = 'PCE'.
          lv_exp_price = '25.00'.
        WHEN OTHERS.
          CLEAR: lv_exp_name, lv_exp_plant, lv_exp_unit, lv_exp_price.
      ENDCASE.

      " Trigger an item update ONLY if the material selection was changed
      IF condense( <fs_item>-material_name ) <> condense( lv_exp_name ).
        APPEND VALUE #(
          %is_draft     = <fs_item>-%is_draft
          item_uuid     = <fs_item>-item_uuid
          material_name = lv_exp_name
          plant         = lv_exp_plant
          unit_code     = lv_exp_unit
          unit_price    = lv_exp_price
          currency_code = lv_exp_curr
          quantity      = <fs_item>-quantity " Explicitly preserves typed quantity
          %control      = VALUE #( material_name = if_abap_behv=>mk-on
                                   plant         = if_abap_behv=>mk-on
                                   unit_code     = if_abap_behv=>mk-on
                                   unit_price    = if_abap_behv=>mk-on
                                   currency_code = if_abap_behv=>mk-on
                                   quantity      = if_abap_behv=>mk-on )
        ) TO lt_items_to_update.
      ENDIF.
    ENDLOOP.

    IF lt_items_to_update IS NOT INITIAL.
      MODIFY ENTITIES OF ZI_ORDERS IN LOCAL MODE
        ENTITY Item UPDATE FROM lt_items_to_update.
    ENDIF.

    " 3. Aggregate item totals to the parent header dynamically
    DATA(lt_parent_keys) = lt_items.
    SORT lt_parent_keys BY parent_uuid.
    DELETE ADJACENT DUPLICATES FROM lt_parent_keys COMPARING parent_uuid.

    LOOP AT lt_parent_keys ASSIGNING FIELD-SYMBOL(<fs_parent>).
      IF <fs_parent>-parent_uuid IS INITIAL. CONTINUE. ENDIF.

      READ ENTITIES OF ZI_ORDERS IN LOCAL MODE
        ENTITY Order BY \_Items FIELDS ( material quantity unit_price )
          WITH VALUE #( ( %is_draft   = <fs_parent>-%is_draft
                          order_uuid  = <fs_parent>-parent_uuid ) )
        RESULT DATA(lt_all_lines).

      DATA: lv_calculated_total TYPE p LENGTH 15 DECIMALS 2 VALUE 0.

      LOOP AT lt_all_lines ASSIGNING FIELD-SYMBOL(<fs_line>).
        DATA(lv_current_quantity) = <fs_line>-quantity.
        DATA(lv_current_price)    = <fs_line>-unit_price.

        " Intercept active in-memory quantity delta from Step 1
        READ TABLE lt_items ASSIGNING FIELD-SYMBOL(<fs_mod_item>)
          WITH KEY item_uuid = <fs_line>-item_uuid.
        IF sy-subrc = 0.
          lv_current_quantity = <fs_mod_item>-quantity.
          DATA(lv_mod_mat) = condense( <fs_mod_item>-material ).
          CASE lv_mod_mat.
            WHEN '54'. lv_current_price = '10.00'.
            WHEN '88'. lv_current_price = '50.00'.
            WHEN '12'. lv_current_price = '5.50'.
            WHEN '34'. lv_current_price = '120.00'.
            WHEN '90'. lv_current_price = '25.00'.
          ENDCASE.
        ENDIF.

        " Fallback price resolution if not yet committed
        IF lv_current_price IS INITIAL OR lv_current_price = 0.
          DATA(lv_line_mat) = condense( <fs_line>-material ).
          CASE lv_line_mat.
            WHEN '54'. lv_current_price = '10.00'.
            WHEN '88'. lv_current_price = '50.00'.
            WHEN '12'. lv_current_price = '5.50'.
            WHEN '34'. lv_current_price = '120.00'.
            WHEN '90'. lv_current_price = '25.00'.
          ENDCASE.
        ENDIF.

        lv_calculated_total = lv_calculated_total + ( lv_current_quantity * lv_current_price ).
      ENDLOOP.

      MODIFY ENTITIES OF ZI_ORDERS IN LOCAL MODE
        ENTITY Order UPDATE FIELDS ( amount currency )
          WITH VALUE #( ( %is_draft   = <fs_parent>-%is_draft
                          order_uuid  = <fs_parent>-parent_uuid
                          amount      = lv_calculated_total
                          currency    = 'EUR' ) ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
