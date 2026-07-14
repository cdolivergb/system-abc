@AbapCatalog.sqlViewName: 'ICADUNACTVTCAT'
@VDM.viewType: #BASIC
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #CUSTOMIZING
@ClientHandling.algorithm: #SESSION_VARIABLE 
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Mahnaktivitätstyp'
@ObjectModel.representativeKey: 'CADunningActivityCategory'
define view I_CADunningActivityCategory 
  as select from dd07l
  association [1..*] to I_CADunningActivityCategoryT as _Text on $projection.CADunningActivityCategory = _Text.CADunningActivityCategory
{
  @ObjectModel.text.association: '_Text'
  key cast ( cast ( substring( dd07l.domvalue_l,1,2 ) as abap.char( 2 ) ) as actyp_kk) as CADunningActivityCategory,
  
      _Text
}
where
      domname  = 'ACTYP_KK'
  and as4local = 'A'   
