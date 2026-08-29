@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Core Interface View - Orders Header'
define root view entity ZI_ORDERS
  as select from ztm_orders
  composition [0..*] of ZI_ITEMS_mkh as _Items
{
  key order_uuid,
  order_id,
  client_name,
  sales_order_type,
  sales_org,
  distr_chan,
  division,
  sold_to_party,
  supplier,
  @Semantics.amount.currencyCode: 'currency'
  amount,
  currency,
  status,
  local_last_changed,
  
  _Items
}
