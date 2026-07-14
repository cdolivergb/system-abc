@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Charge Type'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel: { modelingPattern: #NONE,
                representativeKey: 'CAChargeType',
                sapObjectNodeType.name: 'ContrAcctgChargeType',
                supportedCapabilities: [ #CDS_MODELING_ASSOCIATION_TARGET,
                                         #CDS_MODELING_DATA_SOURCE,
                                         #SQL_DATA_SOURCE ],
                usageType: { dataClass: #CUSTOMIZING,
                             serviceQuality: #A,
                             sizeCategory: #S } }

@VDM.viewType: #BASIC

define view entity I_CAChargeType
  as select from tfk047h

  association [0..*] to I_CAChargeTypeText as _Text on $projection.CAChargeType = _Text.CAChargeType

{
      @ObjectModel.text.association: '_Text'
  key chgty as CAChargeType,

      _Text
}
