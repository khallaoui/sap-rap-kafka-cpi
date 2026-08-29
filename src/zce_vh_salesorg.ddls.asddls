@EndUserText.label: 'Value Help - Sales Org'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_MOCK_HELP_PROVIDER'
@ObjectModel.resultSet.sizeCategory: #XS
define custom entity ZCE_VH_SALESORG {
  key SalesOrg    : abap.char(4);
      Description : abap.char(40);
}
