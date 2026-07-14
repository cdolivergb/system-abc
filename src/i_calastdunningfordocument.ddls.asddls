@EndUserText.label: 'Letzte Mahnung für Belegposition'
@VDM.viewType: #COMPOSITE
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.sizeCategory: #XXL
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ClientHandling.algorithm: #SESSION_VARIABLE
@AccessControl.authorizationCheck:  #NOT_REQUIRED
@AbapCatalog.sqlViewName: 'ICALASTDUNFORDOC'
define view I_CALastDunningForDocument 
as select from P_CALastDunningForDocument as LastDun
join I_CADunningItem as DunItem
on ( LastDun.CADocumentNumber              = DunItem.CADocumentNumber and
     LastDun.CARepetitionItemNumber        = DunItem.CARepetitionItemNumber and
     LastDun.CABPItemNumber                = DunItem.CABPItemNumber and
     LastDun.CASubItemNumber               = DunItem.CASubItemNumber and
     LastDun.CALastIssueDate               = DunItem.CAIssueDate and
     DunItem.CADunningActivityRunDate      > '00000000' and
     DunItem.CADunningLevelIsOnlyForIntRsn = ' ' and
     DunItem.CADunningNoticeIsReversed     = ' ' and
     DunItem.CADunningNoticeIsInfoOnly     = ' '        ) 
join I_CADunningHeader as DunHeader
on ( DunHeader.CAMassRunDate    = DunItem.CAMassRunDate and
     DunHeader.CAMassRunID      = DunItem.CAMassRunID and
     DunHeader.BusinessPartner  = DunItem.BusinessPartner and
     DunHeader.ContractAccount  = DunItem.ContractAccount and
     DunHeader.CADunningCounter = DunItem.CADunningCounter
   ) 
{  key DunItem.CADocumentNumber,
   key DunItem.CARepetitionItemNumber,
   key DunItem.CABPItemNumber,
   key DunItem.CASubItemNumber,
   DunItem.CAContract,
   DunItem.CASubApplication,
   DunItem.CADunningProcedure,
   DunItem.CADunningLevel,
   DunHeader.CACollectionStrategy,
   DunHeader.CACollectionStep,
   LastDun.CALastIssueDate
}
