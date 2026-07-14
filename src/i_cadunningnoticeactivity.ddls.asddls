@EndUserText.label: 'Mahnhistorie Mahnaktivität'
@VDM.viewType: #BASIC
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.sizeCategory: #XXL
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ClientHandling.algorithm: #SESSION_VARIABLE
@AccessControl.authorizationCheck: #CHECK
@AbapCatalog.sqlViewName: 'ICADUNNTCACTVT'
define view I_CADunningNoticeActivity 
  as select from fkkmactivities as Activity
  left outer join fkkmakt as OptionalActivity on Activity.laufd = OptionalActivity.laufd
                                             and Activity.laufi = OptionalActivity.laufi
                                             and Activity.gpart = OptionalActivity.gpart
                                             and Activity.vkont = OptionalActivity.vkont
                                             and Activity.mazae = OptionalActivity.mazae
                                             and Activity.akzae = OptionalActivity.akzae
  association [1..1] to I_CADunningHeader        as _DunHeader on  ($projection.CAMassRunDate    = _DunHeader.CAMassRunDate
                                                               and $projection.CAMassRunID      = _DunHeader.CAMassRunID
                                                               and $projection.BusinessPartner  = _DunHeader.BusinessPartner
                                                               and $projection.ContractAccount  = _DunHeader.ContractAccount
                                                               and $projection.CADunningCounter = _DunHeader.CADunningCounter)                                     
  association [1..1] to I_BusinessPartner        as _BusinessPartner on $projection.BusinessPartner = _BusinessPartner.BusinessPartner
  association [1..1] to I_ContractAccountHeader  as _CAHeader on $projection.ContractAccount = _CAHeader.ContractAccount
  association [1..1] to I_ContractAccountPartner as _CAPartner on  $projection.BusinessPartner = _CAPartner.BusinessPartner
                                                               and $projection.ContractAccount = _CAPartner.ContractAccount
  association [1..1] to I_CADunningActivity      as _DunningActivity on $projection.CADunningActivity = _DunningActivity.CADunningActivity                                                                    
{
  key Activity.laufd                                                  as CAMassRunDate,
  key cast(Activity.laufi as laufi_kk preserving type )               as CAMassRunID,
      @ObjectModel.foreignKey.association: '_BusinessPartner'
  key cast(Activity.gpart as bu_partner preserving type )             as BusinessPartner,
      @ObjectModel.foreignKey.association: '_CAHeader'
  key cast(Activity.vkont as vkont_gfn_kk preserving type )           as ContractAccount,
  key Activity.mazae                                                  as CADunningCounter,
  key Activity.akzae                                                  as CADunningActivitySequenceNmbr,  
  
      @ObjectModel.foreignKey.association: '_DunningActivity'  
      Activity.ackey                                                  as CADunningActivity,  
      case 
        when atext is null 
          then _DunningActivity._Text[1:Language = $session.system_language ].CADunningActivityName
          else OptionalActivity.atext
      end                                                             as CADunningActivityName,
      
/*
      Activity.center,      
      Activity.unit,
      Activity.agent,
      Activity.status
*/      
    
  _DunHeader,
  _BusinessPartner,
  _CAHeader,
  _CAPartner,
  _DunningActivity
}
