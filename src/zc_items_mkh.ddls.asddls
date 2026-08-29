@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection Layer - Orders Items'
define view entity ZC_ITEMS_mkh
  as projection on ZI_ITEMS_mkh
{
  key item_uuid,
  parent_uuid,
  item_number,
  
  // Cleaned: Value help now only returns the Material ID to prevent draft collisions
  @Consumption.valueHelpDefinition: [{ entity: { name: 'ZCE_VH_MATERIAL', element: 'Material' } }]
  material,
  
  material_name,
  
  @Semantics.quantity.unitOfMeasure: 'unit_code'
  quantity,
  unit_code,
  plant,

  @Semantics.amount.currencyCode: 'currency_code' // Bind the reference field locally
  unit_price,
  currency_code, // FIXED: Exposing this field locally clears the compiler validation error!
  
  _Order : redirected to parent ZC_ORDERS
}
