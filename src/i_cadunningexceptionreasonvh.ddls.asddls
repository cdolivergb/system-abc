@AbapCatalog.sqlViewName: 'ICADUNEXPTRSNVH'
@VDM.viewType: #BASIC
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #CUSTOMIZING
@ObjectModel.representativeKey: 'CADunningExceptionReason'
@ClientHandling.algorithm: #SESSION_VARIABLE
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Dunning Exception Reason'
@Search.searchable: true
define view I_CADunningExceptionReasonVH
    as select from I_CADunningExceptionReason {
  
    @EndUserText.label: 'Mahnausnahme'
    @EndUserText.quickInfo: 'Ausnahmegrund im Mahnlauf'
    @Search: { defaultSearchElement: true, fuzzinessThreshold: 0.8 }
    @ObjectModel.text.element: 'CADunningExceptionReasonName'
    // cast required to prevent dropdown value help for domain intervals
    key cast(CADunningExceptionReason as abap.numc(3)) as CADunningExceptionReason,
    
    @EndUserText.label: 'Bezeichner'
    @EndUserText.quickInfo: 'Beschreibung der Mahnausnahme'
    @Search: { defaultSearchElement: true, fuzzinessThreshold: 0.8 }
    @Semantics.text: true
    _Text[1:Language = $session.system_language].CADunningExceptionReasonName
}
