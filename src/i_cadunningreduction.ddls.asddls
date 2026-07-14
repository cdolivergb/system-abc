@EndUserText.label: 'Mahnkürzungen'
@VDM.viewType: #BASIC
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.sizeCategory: #L
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@AbapCatalog.preserveKey:true
@AbapCatalog.compiler.compareFilter:true
@ClientHandling.algorithm: #SESSION_VARIABLE
@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.sqlViewName: 'ICADUNNREDUCTION'
define view I_CADunningReduction
  as select from fkkmareduct
  association [1..1] to I_BusinessPartner        as _BusinessPartner    on  $projection.BusinessPartner = _BusinessPartner.BusinessPartner
  association [1..1] to I_ContractAccountHeader  as _CAHeader           on  $projection.ContractAccount = _CAHeader.ContractAccount   
  association [1..1] to I_ContractAccountPartner as _CAPartner          on  $projection.BusinessPartner = _CAPartner.BusinessPartner
                                                                        and $projection.ContractAccount = _CAPartner.ContractAccount  
  association [1..1] to I_CADunningHeader        as _DunHeader on  ($projection.CAMassRunDate    = _DunHeader.CAMassRunDate
                                                                and $projection.CAMassRunID      = _DunHeader.CAMassRunID
                                                                and $projection.BusinessPartner  = _DunHeader.BusinessPartner
                                                                and $projection.ContractAccount  = _DunHeader.ContractAccount
                                                                and $projection.CADunningCounter = _DunHeader.CADunningCounter)
{
  key laufd                                               as CAMassRunDate,
  key cast(laufi as laufi_kk preserving type)             as CAMassRunID,
      @ObjectModel.foreignKey.association: '_BusinessPartner'  
  key cast(gpart as bu_partner preserving type)           as BusinessPartner,
      @ObjectModel.foreignKey.association: '_CAHeader'  
  key cast(vkont as vkont_gfn_kk preserving type)         as ContractAccount,
  key mazae                                               as CADunningCounter,
  key obj1t                                               as CADunningReductionType,
  key obj1r                                               as DisputeCaseUUID,
      cast(int_ref as fdm_ext_key)                        as CADisputeCase,
      ext_ref                                             as CADisputeCaseExternalRef,
      @Semantics.amount.currencyCode: 'LocalCurrency'
      betrh                                               as CAAmountInLocalCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast(betrw as rsalm_kk preserving type)             as CADunningReductionAmount,
      cast(waers as fis_rwcur preserving type)            as TransactionCurrency,
      cast(hwaer as fc_curr preserving type)              as LocalCurrency,
      reason                                              as CADisputeType,
      
      _BusinessPartner,
      _CAPartner,
      _CAHeader,
      _DunHeader      
}
