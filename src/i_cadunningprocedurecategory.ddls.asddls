@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Dunning Procedure Category'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel: { modelingPattern: #NONE,
                representativeKey: 'CADunningProcedureCategory',
                sapObjectNodeType.name: 'ContrAcctgDunProcedureCategory',
                supportedCapabilities: [ #CDS_MODELING_ASSOCIATION_TARGET, 
                                         #CDS_MODELING_DATA_SOURCE,
                                         #SQL_DATA_SOURCE ],
                usageType: { dataClass: #CUSTOMIZING,
                             serviceQuality: #A,
                             sizeCategory: #S  } }

@VDM.viewType: #BASIC

define view entity I_CADunningProcedureCategory
  as select from tfk047j

  association [0..*] to I_CADunningProcedureCategoryT as _Text on $projection.CADunningProcedureCategory = _Text.CADunningProcedureCategory

{
      @ObjectModel.text.association: '_Text'
  key mvtyp as CADunningProcedureCategory,

      _Text
}   
  
 