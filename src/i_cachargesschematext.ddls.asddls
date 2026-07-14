@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Charge Schema - Text'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel: { dataCategory: #TEXT,
                modelingPattern: #LANGUAGE_DEPENDENT_TEXT,
                representativeKey: 'CAChargesSchema',
                supportedCapabilities: [ #CDS_MODELING_ASSOCIATION_TARGET,
                                         #CDS_MODELING_DATA_SOURCE,
                                         #LANGUAGE_DEPENDENT_TEXT,
                                         #SQL_DATA_SOURCE ],
                usageType: { dataClass: #CUSTOMIZING,
                             serviceQuality: #A,
                             sizeCategory: #S } }

@VDM.viewType: #BASIC

define view entity I_CAChargesSchemaText 
  as select from tfk047et

  association [0..1] to I_Language as _Language on $projection.Language = _Language.Language

{
  key chgid as CAChargesSchema,
      @Semantics.language
      @ObjectModel.foreignKey.association: '_Language'
  key spras  as Language,

      @Semantics.text
      chgtx  as CAChargesSchemaName,

      _Language    
}   
  
 