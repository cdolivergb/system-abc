@EndUserText.label: 'Mahnhistorie'
@VDM.viewType: #COMPOSITE
//@Analytics.dataCategory: #CUBE
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.sizeCategory: #XXL
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ClientHandling.algorithm: #SESSION_VARIABLE
@AccessControl.authorizationCheck: #CHECK
@AbapCatalog.sqlViewName: 'ICADUNHISTORY'
define view I_CADunningHistory as select from I_CADunningHeader as DunHeader
association [1..*] to I_CADunningItem as _DunItem on ($projection.CAMassRunDate = _DunItem.CAMassRunDate
                                                  and $projection.CAMassRunID   = _DunItem.CAMassRunID
                                                  and $projection.BusinessPartner = _DunItem.BusinessPartner
                                                  and $projection.ContractAccount = _DunItem.ContractAccount
                                                  and $projection.CADunningCounter = _DunItem.CADunningCounter
                                                  and _DunItem.CADunningActivityRunDate > '00000000'
                                                  and _DunItem.CADunningNoticeIsReversed = ' '
                                                  and _DunItem.CADunningNoticeIsInfoOnly = ' '
                                                  and _DunItem.CADunningLevelIsOnlyForIntRsn = '')
                                                  or
                                                     ($projection.CAMassRunDate = _DunItem.CAMassRunDate
                                                  and $projection.CAMassRunID   = _DunItem.CAMassRunID
                                                  and $projection.BusinessPartner = _DunItem.BusinessPartner
                                                  and $projection.CADunningCounter = _DunItem.CADunningCounter
                                                  and _DunItem.CADunningActivityRunDate > '00000000'
                                                  and _DunItem.CADunningNoticeIsReversed = ' '
                                                  and _DunItem.CADunningNoticeIsInfoOnly = ' '
                                                  and _DunItem.CADunningLevelIsOnlyForIntRsn = ''                                                  
                                                  and _DunItem.ContractAccountIsNotUnique = 'X')   
association [0..1] to I_CASubApplication           as _SubApplication          on  $projection.CASubApplication = _SubApplication.CASubApplication //SUBAP                                               
{
  key CAMassRunDate,
  key CAMassRunID,
  key BusinessPartner,
  key ContractAccount,
  key CADunningCounter,
      // organizational and master data  
      CACompanyCodeGroup,
      CAStandardCompanyCode,
      BusinessArea,     
      Division,
      CAContract,
      CASubApplication,
      CALeadingContractAccount,
      CAAlternativeDunningRecipient,
      // dunning procedure
      CADunningProcedure,
      CADunningNoticeGroup,
      CADunningLevel,
      CADunningLevelCategory,
      // collection management
      CAContrAcctGroupForCollMgmt,
      CAContractGroupForCollMgmt,
      CAClosedItemGroupForCollMgmt,
      CAClosedItemGroupOfLastDunning,
      CAGroupingFieldForCollMgmt,
      CAGroupingFieldOfLastDunning,
      CACollectionStrategy,
      CACollectionStep,
      CACollectionStepOfLastDunning,
      CAReplacedCollectionStep,
      CAReplacedCollectionStrategy,
      CACollectionTestSeries,
      CACapForDunActyIsRestricted,
      CADunningNoticeMustBeReleased,
      CALatestReleaseDate,
      CAReleaseGroup,
      CANextDunningDate,
      // dates 
      CAIssueDate,
      CADunningActivityRunDate,
      CAPaymentTargetDate,
      CAKeyDateForConsideredPayts,     
      // amounts, charges and interests
      TransactionCurrency,      
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      CADunningBalance,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      CADunningReductionAmount,
      CADunningChargesSchema,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      CAAmountForDunningCharge1,
      CADocumentForDunningCharge1,
      CATypeForDunningCharge1,
      CAPostingCodeForDunningCharge1,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      CAAmountForDunningCharge2,
      CADocumentForDunningCharge2,
      CATypeForDunningCharge2,
      CAPostingCodeForDunningCharge2,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      CAAmountForDunningCharge3,
      CADocumentForDunningCharge3,
      CATypeForDunningCharge3,
      CAPostingCodeForDunningCharge3,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      ( CAAmountForDunningCharge1 + CAAmountForDunningCharge2 + CAAmountForDunningCharge3 ) as CADunningChargeAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      CADunningInterestAmount,
      CADocumentForDunningInterest,
      
      CACreditWorthinessBeforeDun,
      //CADunningNoticeIsReversed,
      CAPaymentFormNumber,
      //CADunningNoticeIsInfoOnly,
      CorrespondenceKey,
      CAIsSubmittedToCollAgency,
      CAPaymentFormExternalNumber,
      CAStatisticalItemCode,
      CASubstituteDocumentCategory,
      CASubstituteDocumentNumber,
      
      // dunning valuation
      CASuccessPercentage,
      CAMaximumDeferralDate,
      CADunningValuationRunDate,
      CADunningValuationStatus,     

      _DunItem,
      
      _CompCode,
      _BusinessArea,
      _Division,
      _BusinessPartner,
      _BPAltvDunRcpnt,
      _Currency,  
      _CAPartner,
      _CAHeader,
      _CAHeaderLeading,
      _ProviderContract,
      _DunningProcedure,
      _DunningLevel,
      _DunNoticeGroup,
      _CollectionStrategy,
      _CollStrategyReplaced,
      _CollectionStep,
      _CollStepLast,
      _CollStepReplaced,
      _CompCodeGroup,
      _DocSubstitute,
      _DocInterest,
      _DocCharge1,
      _DocCharge2,
      _DocCharge3,
      _DunningLevelCat,
      _ChargesSchema,
      _ChargeType1,
      _ChargeType2,
      _ChargeType3,
      _SubApplication
}
where CADunningActivityRunDate > '00000000'
  and CADunningNoticeIsReversed = ' '
  and CADunningNoticeIsInfoOnly = ' '                                                   
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
 