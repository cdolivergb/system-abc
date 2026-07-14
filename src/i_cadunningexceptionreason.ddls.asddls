@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Dunning Exception Reason'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel: { modelingPattern: #NONE,
                representativeKey: 'CADunningExceptionReason',
                sapObjectNodeType.name: 'ContrAcctgDunningExcptnReason',
                supportedCapabilities: [ #CDS_MODELING_ASSOCIATION_TARGET,
                                         #CDS_MODELING_DATA_SOURCE,
                                         #SQL_DATA_SOURCE ],
                usageType: { dataClass: #CUSTOMIZING,
                             serviceQuality: #A,
                             sizeCategory: #S } }

@VDM.viewType: #BASIC

define view entity I_CADunningExceptionReason
  as select from tfkpkdun

  association [0..*] to I_CADunningExceptionReasonText as _Text on $projection.CADunningExceptionReason = _Text.CADunningExceptionReason

{
      @ObjectModel.text.association: '_Text'
  key poken      as CADunningExceptionReason,

      errorlevel as CAErrorLevelInDunningRun,

      _Text
}
