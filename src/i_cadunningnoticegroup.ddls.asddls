@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Dunning Notice Group'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel: { modelingPattern: #NONE,
                representativeKey: 'CADunningNoticeGroup',
                sapObjectNodeType.name: 'ContrAcctgDunningNoticeGroup',
                supportedCapabilities: [ #CDS_MODELING_ASSOCIATION_TARGET,
                                         #CDS_MODELING_DATA_SOURCE,
                                         #SQL_DATA_SOURCE ],
                usageType: { dataClass: #CUSTOMIZING,
                             serviceQuality: #A,
                             sizeCategory: #S } }

@VDM.viewType: #BASIC

define view entity I_CADunningNoticeGroup
  as select from tfk047f

  association [0..*] to I_CADunningNoticeGroupText as _Text on $projection.CADunningNoticeGroup = _Text.CADunningNoticeGroup

{
      @ObjectModel.text.association: '_Text'
  key mgrup as CADunningNoticeGroup,

      _Text
}
