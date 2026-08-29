@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Core Interface View - Orders Items'
define view entity ZI_ITEMS_mkh
  as select from ztm_items
  association to parent ZI_ORDERS as _Order on $projection.parent_uuid = _Order.order_uuid
{
  key item_uuid,
  parent_uuid,
  item_number,
  material,
  material_name,
  
  @Semantics.quantity.unitOfMeasure: 'unit_code'
  quantity,
  unit_code,
  plant,
  
  // FIXED: Removed duplicate CASE statement, mapped clean table fields with currency association
  @Semantics.amount.currencyCode: 'currency_code'
  unit_price,
  currency_code,
  
  _Order
}
