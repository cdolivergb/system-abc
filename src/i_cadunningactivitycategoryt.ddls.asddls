@AbapCatalog.sqlViewName: 'ICADUNACTVTCATT'
@VDM.viewType: #BASIC
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #CUSTOMIZING
@ClientHandling.algorithm: #SESSION_VARIABLE 
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Text zu Mahnaktivitätstyp'
@ObjectModel.dataCategory: #TEXT
@ObjectModel.representativeKey: 'CADunningActivityCategory'
define view I_CADunningActivityCategoryT
  as select from dd07t
  association [0..1] to I_Language as _Language on $projection.Language = _Language.Language
{  
  key cast ( cast ( substring( dd07t.domvalue_l,1,2 ) as abap.char( 2 ) ) as actyp_kk) as CADunningActivityCategory,
      @Semantics.language: true
      @ObjectModel.foreignKey.association: '_Language'
  key cast (ddlanguage as spras)                                                       as Language,
      @Semantics.text
      ddtext                                                                           as CADunningActivityCategoryName,
      
      _Language
}
where
      domname  = 'ACTYP_KK'
  and as4local = 'A'       
