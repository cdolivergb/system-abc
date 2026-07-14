//@EndUserText.label: 'Letzte Mahnung für Belegposition'
@VDM.viewType: #COMPOSITE
@VDM.private:true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.sizeCategory: #XXL
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ClientHandling.algorithm: #SESSION_VARIABLE
@AccessControl.authorizationCheck:  #NOT_REQUIRED
@AbapCatalog.sqlViewName: 'PCALASTDUNFORDOC'
define view P_CALastDunningForDocument as select from I_CADunningItem
{ 
  key CADocumentNumber,
  key CARepetitionItemNumber,
  key CABPItemNumber,
  key CASubItemNumber,
  max(CAIssueDate) as CALastIssueDate
}
   where CADunningActivityRunDate      > '00000000' and
         CADunningLevelIsOnlyForIntRsn = ' ' and
         CADunningNoticeIsReversed     = ' ' and
         CADunningNoticeIsInfoOnly     = ' '      
   group by CADocumentNumber, CARepetitionItemNumber, CABPItemNumber, CASubItemNumber 
