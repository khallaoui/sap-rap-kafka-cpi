CLASS zcl_mock_help_provider DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.

  PROTECTED SECTION.

  PRIVATE SECTION.
    " Internal structures mimicking our clean value help definitions
    TYPES:
      BEGIN OF ty_ordtype,
        SalesOrderType TYPE c LENGTH 4,
        Description    TYPE c LENGTH 40,
      END OF ty_ordtype,
      tt_ordtype TYPE STANDARD TABLE OF ty_ordtype WITH EMPTY KEY,

      BEGIN OF ty_salesorg,
        SalesOrg    TYPE c LENGTH 4,
        Description TYPE c LENGTH 40,
      END OF ty_salesorg,
      tt_salesorg TYPE STANDARD TABLE OF ty_salesorg WITH EMPTY KEY,

      BEGIN OF ty_supplier,
        Supplier     TYPE c LENGTH 10,
        SupplierName TYPE c LENGTH 40,
      END OF ty_supplier,
      tt_supplier TYPE STANDARD TABLE OF ty_supplier WITH EMPTY KEY,

      BEGIN OF ty_client,
        ClientName TYPE c LENGTH 40,
      END OF ty_client,
      tt_client TYPE STANDARD TABLE OF ty_client WITH EMPTY KEY,

      BEGIN OF ty_material,
        Material     TYPE c LENGTH 18,
        MaterialName TYPE c LENGTH 40,
        Plant        TYPE c LENGTH 4,
        UnitCode     TYPE c LENGTH 3,
      END OF ty_material,
      tt_material TYPE STANDARD TABLE OF ty_material WITH EMPTY KEY.
ENDCLASS.



CLASS ZCL_MOCK_HELP_PROVIDER IMPLEMENTATION.


  METHOD if_rap_query_provider~select.
    " 1. Identify which entity is requesting data
    DATA(lv_entity_id) = io_request->get_entity_id( ).

    " 2. STRICT COMPLIANCE: Always call these parameters at the very beginning
    " of the method execution to register them as handled for ALL custom entities!
    DATA(lo_paging)   = io_request->get_paging( ).
    DATA(lo_filter)   = io_request->get_filter( ).
    DATA(lt_sorting)  = io_request->get_sort_elements( ).
    DATA(lv_search)   = io_request->get_search_expression( ).

    DATA(lv_offset)    = lo_paging->get_offset( ).
    DATA(lv_page_size) = lo_paging->get_page_size( ).

    IF io_request->is_data_requested( ).

      CASE lv_entity_id.

        " -------------------------------------------------------------
        " 1. ORDER TYPE VALUE HELP
        " -------------------------------------------------------------
        WHEN 'ZCE_VH_ORDTYPE'.
          DATA lt_ordtype       TYPE tt_ordtype.
          DATA lt_ordtype_paged TYPE tt_ordtype.
          lt_ordtype = VALUE #(
            ( SalesOrderType = 'OR' Description = 'Standard Order' )
            ( SalesOrderType = 'RE' Description = 'Returns' )
            ( SalesOrderType = 'FD' Description = 'Delivery Free-of-Charge' )
          ).
          IF io_request->is_total_numb_of_rec_requested( ).
            io_response->set_total_number_of_records( lines( lt_ordtype ) ).
          ENDIF.

          " Safe Pagination Slicing
          DATA(lv_tot_ord) = lines( lt_ordtype ).
          IF lv_page_size > 0.
            DATA(lv_from_ord) = lv_offset + 1.
            DATA(lv_to_ord)   = lv_offset + lv_page_size.
            IF lv_from_ord <= lv_tot_ord.
              IF lv_to_ord > lv_tot_ord. lv_to_ord = lv_tot_ord. ENDIF.
              APPEND LINES OF lt_ordtype FROM lv_from_ord TO lv_to_ord TO lt_ordtype_paged.
            ENDIF.
            io_response->set_data( lt_ordtype_paged ).
          ELSE.
            io_response->set_data( lt_ordtype ).
          ENDIF.

        " -------------------------------------------------------------
        " 2. SALES ORGANISATION VALUE HELP
        " -------------------------------------------------------------
        WHEN 'ZCE_VH_SALESORG'.
          DATA lt_salesorg       TYPE tt_salesorg.
          DATA lt_salesorg_paged TYPE tt_salesorg.
          lt_salesorg = VALUE #(
            ( SalesOrg = 'FR00' Description = 'Sales Org France' )
            ( SalesOrg = 'US01' Description = 'Sales Org US' )
            ( SalesOrg = 'DE01' Description = 'Sales Org Germany' )
            ( SalesOrg = 'UK01' Description = 'Sales Org UK' )
          ).
          IF io_request->is_total_numb_of_rec_requested( ).
            io_response->set_total_number_of_records( lines( lt_salesorg ) ).
          ENDIF.

          " Safe Pagination Slicing
          DATA(lv_tot_so) = lines( lt_salesorg ).
          IF lv_page_size > 0.
            DATA(lv_from_so) = lv_offset + 1.
            DATA(lv_to_so)   = lv_offset + lv_page_size.
            IF lv_from_so <= lv_tot_so.
              IF lv_to_so > lv_tot_so. lv_to_so = lv_tot_so. ENDIF.
              APPEND LINES OF lt_salesorg FROM lv_from_so TO lv_to_so TO lt_salesorg_paged.
            ENDIF.
            io_response->set_data( lt_salesorg_paged ).
          ELSE.
            io_response->set_data( lt_salesorg ).
          ENDIF.

        " -------------------------------------------------------------
        " 3. SUPPLIER ID VALUE HELP
        " -------------------------------------------------------------
        WHEN 'ZCE_VH_SUPPLIER'.
          DATA lt_supplier       TYPE tt_supplier.
          DATA lt_supplier_paged TYPE tt_supplier.
          lt_supplier = VALUE #(
            ( Supplier = 'VND_01'   SupplierName = 'Vendor Morocco' )
            ( Supplier = 'INTEL_99' SupplierName = 'Intel Corporation' )
            ( Supplier = 'SAP_LOG'  SupplierName = 'SAP Logistics' )
            ( Supplier = 'MAX_CORP' SupplierName = 'Max Corporation' )
          ).
          IF io_request->is_total_numb_of_rec_requested( ).
            io_response->set_total_number_of_records( lines( lt_supplier ) ).
          ENDIF.

          " Safe Pagination Slicing
          DATA(lv_tot_sup) = lines( lt_supplier ).
          IF lv_page_size > 0.
            DATA(lv_from_sup) = lv_offset + 1.
            DATA(lv_to_sup)   = lv_offset + lv_page_size.
            IF lv_from_sup <= lv_tot_sup.
              IF lv_to_sup > lv_tot_sup. lv_to_sup = lv_tot_sup. ENDIF.
              APPEND LINES OF lt_supplier FROM lv_from_sup TO lv_to_sup TO lt_supplier_paged.
            ENDIF.
            io_response->set_data( lt_supplier_paged ).
          ELSE.
            io_response->set_data( lt_supplier ).
          ENDIF.

        " -------------------------------------------------------------
        " 4. CLIENT NAME VALUE HELP
        " -------------------------------------------------------------
        WHEN 'ZCE_VH_CLIENT'.
          DATA lt_client       TYPE tt_client.
          DATA lt_client_paged TYPE tt_client.
          lt_client = VALUE #(
            ( ClientName = 'Tech Morocco SARL' )
            ( ClientName = 'Global Logistics' )
            ( ClientName = 'Atlas Trading' )
            ( ClientName = 'Nordic Industrie' )
            ( ClientName = 'Euro-Parts Ltd' )
          ).
          IF io_request->is_total_numb_of_rec_requested( ).
            io_response->set_total_number_of_records( lines( lt_client ) ).
          ENDIF.

          " Safe Pagination Slicing
          DATA(lv_tot_cl) = lines( lt_client ).
          IF lv_page_size > 0.
            DATA(lv_from_cl) = lv_offset + 1.
            DATA(lv_to_cl)   = lv_offset + lv_page_size.
            IF lv_from_cl <= lv_tot_cl.
              IF lv_to_cl > lv_tot_cl. lv_to_cl = lv_tot_cl. ENDIF.
              APPEND LINES OF lt_client FROM lv_from_cl TO lv_to_cl TO lt_client_paged.
            ENDIF.
            io_response->set_data( lt_client_paged ).
          ELSE.
            io_response->set_data( lt_client ).
          ENDIF.

        " -------------------------------------------------------------
        " 5. MATERIAL NUMBER VALUE HELP (Includes Unit Code!)
        " -------------------------------------------------------------
WHEN 'ZCE_VH_MATERIAL'.
          DATA lt_material       TYPE tt_material.
          DATA lt_material_paged TYPE tt_material.
          lt_material = VALUE #(
            ( Material = '54' MaterialName = 'Microcontroller Unit' Plant = 'FR10' UnitCode = 'PCE' )
            ( Material = '88' MaterialName = 'Flash Storage Array'  Plant = 'US02' UnitCode = 'PCE' )
            ( Material = '12' MaterialName = 'Fiber Optic Cable'    Plant = 'FR10' UnitCode = 'MTR' ) " FIXED: Changed 'M' to 'MTR'
            ( Material = '34' MaterialName = 'Gateway Switch'       Plant = 'DE12' UnitCode = 'PCE' )
            ( Material = '90' MaterialName = 'Ethernet Transceiver' Plant = 'UK05' UnitCode = 'PCE' )
          ).

          IF io_request->is_total_numb_of_rec_requested( ).
            io_response->set_total_number_of_records( lines( lt_material ) ).
          ENDIF.

          " Safe Pagination Slicing
          DATA(lv_tot_mat) = lines( lt_material ).
          IF lv_page_size > 0.
            DATA(lv_from_mat) = lv_offset + 1.
            DATA(lv_to_mat)   = lv_offset + lv_page_size.
            IF lv_from_mat <= lv_tot_mat.
              IF lv_to_mat > lv_tot_mat. lv_to_mat = lv_tot_mat. ENDIF.
              APPEND LINES OF lt_material FROM lv_from_mat TO lv_to_mat TO lt_material_paged.
            ENDIF.
            io_response->set_data( lt_material_paged ).
          ELSE.
            io_response->set_data( lt_material ).
          ENDIF.

      ENDCASE.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
