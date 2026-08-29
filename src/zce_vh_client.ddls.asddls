@EndUserText.label: 'Value Help - Client Name'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_MOCK_HELP_PROVIDER'
@ObjectModel.resultSet.sizeCategory: #XS
define custom entity ZCE_VH_CLIENT {
  key ClientName : abap.char(40);
}
