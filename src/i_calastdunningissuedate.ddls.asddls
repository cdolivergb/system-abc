@EndUserText.label: 'Ausstellungsdatum der letzten Mahnung'
@VDM.viewType: #COMPOSITE
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.sizeCategory: #XXL
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ClientHandling.algorithm: #SESSION_VARIABLE
@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.sqlViewName: 'ICALASTDUNDATE'
define view I_CALastDunningIssueDate as select from I_CADunningHistory
{  key BusinessPartner,
   max(CAIssueDate) as CALastIssueDate,
   
   _BusinessPartner
}
group by BusinessPartner 
