@EndUserText.label: 'Value Help - Material'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_MOCK_HELP_PROVIDER'
@ObjectModel.resultSet.sizeCategory: #XS
define custom entity ZCE_VH_MATERIAL {
  key Material     : abap.char(18);
      MaterialName : abap.char(40);
      Plant        : abap.char(4);
      UnitCode     : abap.unit(3);
}
