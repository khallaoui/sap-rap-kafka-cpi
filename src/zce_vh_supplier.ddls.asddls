@EndUserText.label: 'Value Help - Supplier'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_MOCK_HELP_PROVIDER'
@ObjectModel.resultSet.sizeCategory: #XS
define custom entity ZCE_VH_SUPPLIER {
  key Supplier     : abap.char(10);
      SupplierName : abap.char(40);
}
