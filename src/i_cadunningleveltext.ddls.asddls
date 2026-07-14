@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Dunning Level - Text'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel: { dataCategory: #TEXT,
                modelingPattern: #LANGUAGE_DEPENDENT_TEXT,
                representativeKey: 'CADunningLevel',
                supportedCapabilities: [ #CDS_MODELING_ASSOCIATION_TARGET,
                                         #CDS_MODELING_DATA_SOURCE,
                                         #LANGUAGE_DEPENDENT_TEXT,
                                         #SQL_DATA_SOURCE ],
                usageType: { dataClass: #CUSTOMIZING,
                             serviceQuality: #A,
                             sizeCategory: #S } }

@VDM.viewType: #BASIC

define view entity I_CADunningLevelText
  as select from tfk047bt

  association [1..1] to I_CADunningProcedure as _DunningProcedure on $projection.CADunningProcedure = _DunningProcedure.CADunningProcedure
  association [0..1] to I_Language           as _Language         on $projection.Language = _Language.Language

{
      @ObjectModel.foreignKey.association: '_DunningProcedure'
  key mahnv as CADunningProcedure,
  key mahns as CADunningLevel,
      @Semantics.language
      @ObjectModel.foreignKey.association: '_Language'
  key spras as Language,

      @Semantics.text
      mtext as CADunningLevelName,

      _DunningProcedure,
      _Language
}
