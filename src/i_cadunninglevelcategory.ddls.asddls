@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Dunning Level Category'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel: { modelingPattern: #NONE,
                representativeKey: 'CADunningLevelCategory',
                sapObjectNodeType.name: 'ContrAcctgDunningLevelCategory',
                supportedCapabilities: [ #CDS_MODELING_ASSOCIATION_TARGET,
                                         #CDS_MODELING_DATA_SOURCE,
                                         #SQL_DATA_SOURCE ],
                usageType: { dataClass: #CUSTOMIZING,
                             serviceQuality: #A,
                             sizeCategory: #S } }

@VDM.viewType: #BASIC

define view entity I_CADunningLevelCategory
  as select from tfk047g

  association [0..*] to I_CADunningLevelCategoryText as _Text on $projection.CADunningLevelCategory = _Text.CADunningLevelCategory

{
      @ObjectModel.text.association: '_Text'
  key mstyp as CADunningLevelCategory,

      _Text
}
