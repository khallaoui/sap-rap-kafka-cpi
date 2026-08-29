@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection Layer - Orders Header'
define root view entity ZC_ORDERS
  provider contract transactional_query
  as projection on ZI_ORDERS
{
  key order_uuid,
  order_id,
  
//  @Consumption.valueHelpDefinition: [{ entity: { name: 'ZCE_VH_CLIENT', element: 'ClientName' } }]
  client_name,
  
  @Consumption.valueHelpDefinition: [{ entity: { name: 'ZCE_VH_ORDTYPE', element: 'SalesOrderType' } }]
  sales_order_type,
  
  @Consumption.valueHelpDefinition: [{ entity: { name: 'ZCE_VH_SALESORG', element: 'SalesOrg' } }]
  sales_org,
  distr_chan,
  division,
  sold_to_party,
  
  @Consumption.valueHelpDefinition: [{ entity: { name: 'ZCE_VH_SUPPLIER', element: 'Supplier' } }]
  supplier,
  
  @Semantics.amount.currencyCode: 'currency'
  amount,
  currency,
  status,
  local_last_changed,
  
  _Items : redirected to composition child ZC_ITEMS_mkh
}
