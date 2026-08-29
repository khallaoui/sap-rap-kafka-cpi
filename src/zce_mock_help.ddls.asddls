@EndUserText.label: 'Value Help Provider - Dropdown Combo Lists'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_MOCK_HELP_PROVIDER'
@ObjectModel.resultSet.sizeCategory: #XS
define custom entity ZCE_MOCK_HELP
{
  key ObjectId         : abap.char(10);
  SalesOrderType       : abap.char(4);
  SalesOrg             : abap.char(4);
  Supplier             : abap.char(10);
  ClientName           : abap.char(40); // Added
  Material             : abap.char(18);
  MaterialName         : abap.char(40);
  Plant                : abap.char(4);  // Added
}
