@EndUserText.label: 'Gebührentypen pro Schema'
@VDM.viewType: #BASIC
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #CUSTOMIZING
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.representativeKey: 'CAChargesSchema'
@ClientHandling.algorithm: #SESSION_VARIABLE
@AbapCatalog.sqlViewName: 'ICACHARGETYPESCH'
define view I_CAChargeTypePerSchema as select from tfk047k
  association [1..1] to I_CAChargesSchema   as _ChargesSchema   on  $projection.CAChargesSchema = _ChargesSchema.CAChargesSchema 
  association [1..1] to I_CAChargeType      as _ChargeType      on  $projection.CAChargeType = _ChargeType.CAChargeType 
  //association [0..*] to I_CAMainTransaction as _MainTransaction on  $projection.CAMainTransaction = _MainTransaction.CAMainTransaction
  //association [0..*] to I_CASubTransaction  as _SubTransaction  on  $projection.CAMainTransaction = _SubTransaction.CAMainTransaction
  //                                                              and $projection.CASubTransaction  = _SubTransaction.CASubTransaction
{
      @ObjectModel.foreignKey.association: '_ChargesSchema'
  key chgid as CAChargesSchema,
      @ObjectModel.foreignKey.association: '_ChargeType'  
  key chgty as CAChargeType,
      //@ObjectModel.foreignKey.association: '_MainTransaction'    
      hvorg as CAMainTransaction,
      //@ObjectModel.foreignKey.association: '_SubTransaction'      
      tvorg as CASubTransaction,
      
      _ChargesSchema,
      _ChargeType
      //_MainTransaction,
      //_SubTransaction
}       
  
 