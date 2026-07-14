@EndUserText.label: 'Text zu Mahnaktivität'
@VDM.viewType: #BASIC
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #CUSTOMIZING
@ObjectModel.dataCategory: #TEXT
@ObjectModel.representativeKey: 'CADunningActivity'
@ClientHandling.algorithm: #SESSION_VARIABLE
@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.sqlViewName: 'ICADUNACTVTT'
define view I_CADunningActivityText 
  as select from tfk047lt
  association [0..1] to I_Language as _Language on $projection.Language = _Language.Language
{
  key ackey as CADunningActivity,
  
      @Semantics.language
      @ObjectModel.foreignKey.association: '_Language'
  key spras  as Language,

      @Semantics.text
      atext  as CADunningActivityName,

      _Language  
}
