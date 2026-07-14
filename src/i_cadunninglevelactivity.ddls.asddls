@EndUserText.label: 'Mahnaktivität für Mahnstufe'
@VDM.viewType: #BASIC
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #CUSTOMIZING
@ClientHandling.algorithm: #SESSION_VARIABLE
@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.sqlViewName: 'ICADUNLVLACTVT'
define view I_CADunningLevelActivity 
  as select from tfk047m
  association [1..1] to I_CADunningProcedure as _DunningProcedure on  $projection.CADunningProcedure  = _DunningProcedure.CADunningProcedure
  association [1..1] to I_CADunningLevel     as _DunningLevel     on  $projection.CADunningProcedure  = _DunningLevel.CADunningProcedure
                                                                  and $projection.CADunningLevel      = _DunningLevel.CADunningLevel
  association [0..1] to I_CADunningActivity  as _DunningActivity  on  $projection.CADunningActivity   = _DunningActivity.CADunningActivity                                                                  
  association [1..1] to I_Currency           as _Currency         on  $projection.TransactionCurrency = _Currency.Currency
{
      @ObjectModel.foreignKey.association: '_DunningProcedure'
  key mahnv   as CADunningProcedure,
      @ObjectModel.foreignKey.association: '_DunningLevel'
  key mahns   as CADunningLevel,  
      @Semantics.amount.currencyCode: 'TransactionCurrency'
  key mabtr   as CADunningBalanceLimit,
      @ObjectModel.foreignKey.association: '_Currency'
  key waers   as TransactionCurrency,
  key bonit   as CACreditWorthiness,
  key cast(cast(concat('0000',accnt) as abap.numc(6)) as akzae_kk) as CADunningActivitySequenceNmbr,
      @ObjectModel.foreignKey.association: '_DunningActivity'  
      ackey   as CADunningActivity,
  
  _DunningProcedure,
  _DunningLevel,
  _DunningActivity,
  _Currency
}
union all
  select from tfk047m_c
  association [1..1] to I_CADunningProcedure as _DunningProcedure on  $projection.CADunningProcedure  = _DunningProcedure.CADunningProcedure
  association [1..1] to I_CADunningLevel     as _DunningLevel     on  $projection.CADunningProcedure  = _DunningLevel.CADunningProcedure
                                                                  and $projection.CADunningLevel      = _DunningLevel.CADunningLevel
  association [0..1] to I_CADunningActivity  as _DunningActivity  on  $projection.CADunningActivity   = _DunningActivity.CADunningActivity                                                                  
  association [1..1] to I_Currency           as _Currency         on  $projection.TransactionCurrency = _Currency.Currency

{
      @ObjectModel.foreignKey.association: '_DunningProcedure'
  key mahnv   as CADunningProcedure,
      @ObjectModel.foreignKey.association: '_DunningLevel'
  key mahns   as CADunningLevel,  
      @Semantics.amount.currencyCode: 'TransactionCurrency'
  key mabtr   as CADunningBalanceLimit,
      @ObjectModel.foreignKey.association: '_Currency'
  key waers   as TransactionCurrency,
  key bonit   as CACreditWorthiness,
  key cast(cast(concat('0000',accnt) as abap.numc(6)) as akzae_kk) as CADunningActivitySequenceNmbr,
      @ObjectModel.foreignKey.association: '_DunningActivity'  
      ackey   as CADunningActivity,
  
  _DunningProcedure,
  _DunningLevel,
  _DunningActivity,
  _Currency
}  
