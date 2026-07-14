@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Dunning Level Category - Text'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel: { dataCategory: #TEXT,
                modelingPattern: #LANGUAGE_DEPENDENT_TEXT,
                representativeKey: 'CADunningLevelCategory',
                supportedCapabilities: [ #CDS_MODELING_ASSOCIATION_TARGET,
                                         #CDS_MODELING_DATA_SOURCE,
                                         #LANGUAGE_DEPENDENT_TEXT,
                                         #SQL_DATA_SOURCE ],
                usageType: { dataClass: #CUSTOMIZING,
                             serviceQuality: #A,
                             sizeCategory: #S } }

@VDM.viewType: #BASIC

define view entity I_CADunningLevelCategoryText
  as select from tfk047gt

  association [0..1] to I_Language as _Language on $projection.Language = _Language.Language

{
  key mstyp as CADunningLevelCategory,
      @Semantics.language
      @ObjectModel.foreignKey.association: '_Language'
  key spras as Language,

      @Semantics.text
      mstxt as CADunningLevelCategoryName,

      _Language
}
