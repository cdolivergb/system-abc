@AccessControl.authorizationCheck: #NOT_REQUIRED

@Analytics:{ dataCategory: #DIMENSION,
             dataExtraction: { enabled: true,
                               delta.changeDataCapture.automatic: true } }

@EndUserText.label: 'Dunning Procedure'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel: { modelingPattern: #ANALYTICAL_DIMENSION,
                representativeKey: 'CADunningProcedure',
                sapObjectNodeType.name: 'ContrAcctgDunningProcedure',
                supportedCapabilities: [ #ANALYTICAL_DIMENSION,
                                         #CDS_MODELING_ASSOCIATION_TARGET,
                                         #CDS_MODELING_DATA_SOURCE,
                                         #EXTRACTION_DATA_SOURCE,
                                         #SQL_DATA_SOURCE ],
                usageType: { dataClass: #CUSTOMIZING,
                             serviceQuality: #A,
                             sizeCategory: #S } }

@VDM.viewType: #BASIC

define view entity I_CADunningProcedure
  as select from tfk047a

  association [0..*] to I_CADunningProcedureText     as _Text                  on $projection.CADunningProcedure = _Text.CADunningProcedure
  association [0..1] to I_CADunningProcedure         as _DunProcedInstallments on $projection.CAAltvDunProcedForInstallments = _DunProcedInstallments.CADunningProcedure
  association [0..1] to I_CADunningProcedure         as _DunProcedReturns      on $projection.CAAltvDunProcedForReturns = _DunProcedReturns.CADunningProcedure
  association [1..1] to I_CADunningProcedureCategory as _Category              on $projection.CADunningProcedureCategory = _Category.CADunningProcedureCategory
  association [0..1] to I_FactoryCalendar            as _FactoryCalendar       on $projection.FactoryCalendar = _FactoryCalendar.FactoryCalendar

{
      @ObjectModel.text.association: '_Text'
  key mahnv                                         as CADunningProcedure,
      
      @ObjectModel.foreignKey.association: '_Category'
      cast(mvtyp as mvtyp_gfn_kk preserving type)   as CADunningProcedureCategory,
      @ObjectModel.foreignKey.association: '_DunProcedInstallments'
      cast(altmv as altmv_gfn_kk preserving type)   as CAAltvDunProcedForInstallments,
      @ObjectModel.foreignKey.association: '_DunProcedReturns'
      cast(altmv2 as altmv2_gfn_kk preserving type) as CAAltvDunProcedForReturns,
      vlmst                                         as CAProcessControlAtLastDunLevel,
      @EndUserText.label: 'Days in Arrears and Dunning Cycle'
      xmfac                                         as CAFactoryCalendarIsUsedForDun,
      @UI.hidden: true
      @ObjectModel.foreignKey.association: '_FactoryCalendar'
      cast(mfcid as fabkl preserving type)          as FactoryCalendar,
      not_lower_dl                                  as CADunningLevelMustNotBeReduced,
      vbgut                                         as CAProcessControlForCredits,

      _Text,
      _DunProcedInstallments,
      _DunProcedReturns,
      _Category,
      _FactoryCalendar
}
