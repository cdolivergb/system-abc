@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Charges Schema'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel: { modelingPattern: #NONE,
                representativeKey: 'CAChargesSchema',
                sapObjectNodeType.name: 'ContrAcctgChargesSchema',
                supportedCapabilities: [ #CDS_MODELING_ASSOCIATION_TARGET,
                                         #CDS_MODELING_DATA_SOURCE,
                                         #SQL_DATA_SOURCE ],
                usageType: { dataClass: #CUSTOMIZING,
                             serviceQuality: #A,
                             sizeCategory: #S } }

@VDM.viewType: #BASIC

define view entity I_CAChargesSchema
  as select from tfk047e

  association [0..*] to I_CAChargesSchemaText as _Text on $projection.CAChargesSchema = _Text.CAChargesSchema

{
      @ObjectModel.text.association: '_Text'
  key chgid as CAChargesSchema,

      _Text
}
