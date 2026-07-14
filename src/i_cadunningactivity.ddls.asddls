@EndUserText.label: 'Mahnaktivität'
@VDM.viewType: #BASIC
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #CUSTOMIZING
@ObjectModel.representativeKey: 'CADunningActivity'
@ClientHandling.algorithm: #SESSION_VARIABLE
@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.sqlViewName: 'ICADUNACTVT'
define view I_CADunningActivity
  as select from tfk047l
  association [0..*] to I_CADunningActivityText as _Text         on $projection.CADunningActivity = _Text.CADunningActivity
  association [0..1] to I_CADunningActivityCategory as _Category on $projection.CADunningActivityCategory = _Category.CADunningActivityCategory
{
  key ackey as CADunningActivity,
      @ObjectModel.foreignKey.association: '_Category'    
      actyp as CADunningActivityCategory,
      xunit as CAProcgOrgIsDetermined,

  _Text,
  _Category
}
