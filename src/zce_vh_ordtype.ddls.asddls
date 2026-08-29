@EndUserText.label: 'Value Help - Order Type'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_MOCK_HELP_PROVIDER'
@ObjectModel.resultSet.sizeCategory: #XS
define custom entity ZCE_VH_ORDTYPE {
  key SalesOrderType : abap.char(4);
      Description    : abap.char(40);
}
