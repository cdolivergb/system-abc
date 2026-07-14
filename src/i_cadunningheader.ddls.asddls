@AbapCatalog.sqlViewName: 'ICADUNHEADER'

@AccessControl.authorizationCheck: #CHECK

@ClientHandling.algorithm: #SESSION_VARIABLE

@EndUserText.label: 'Dunning History Header'

//@Analytics.dataCategory: #DIMENSION
@ObjectModel: { representativeKey: 'CADunningCounter',
                usageType: { dataClass: #TRANSACTIONAL,
                             serviceQuality: #C,
                             sizeCategory: #XXL } }

@VDM.viewType: #BASIC

define view I_CADunningHeader
  as select from fkkmako

  association [0..1] to I_BusinessArea                as _BusinessArea                 on  $projection.BusinessArea = _BusinessArea.BusinessArea
  association [1..1] to I_BusinessPartner             as _BusinessPartner              on  $projection.BusinessPartner = _BusinessPartner.BusinessPartner
  association [0..1] to I_BusinessPartner             as _BPAltvDunRcpnt               on  $projection.CAAlternativeDunningRecipient = _BPAltvDunRcpnt.BusinessPartner
  association [0..1] to I_CAChargesSchema             as _ChargesSchema                on  $projection.CADunningChargesSchema = _ChargesSchema.CAChargesSchema
  association [0..1] to I_CAChargeType                as _ChargeType1                  on  $projection.CATypeForDunningCharge1 = _ChargeType1.CAChargeType
  association [0..1] to I_CAChargeType                as _ChargeType2                  on  $projection.CATypeForDunningCharge2 = _ChargeType2.CAChargeType
  association [0..1] to I_CAChargeType                as _ChargeType3                  on  $projection.CATypeForDunningCharge3 = _ChargeType3.CAChargeType
  association [0..1] to I_CACollectionStrategy        as _CollectionStrategy           on  $projection.CACollectionStrategy = _CollectionStrategy.CACollectionStrategy
  association [0..1] to I_CACollectionStrategy        as _CollStrategyReplaced         on  $projection.CAReplacedCollectionStrategy = _CollStrategyReplaced.CACollectionStrategy
  association [0..1] to I_CACollectionStep            as _CollectionStep               on  $projection.CACollectionStep = _CollectionStep.CACollectionStep
  association [0..1] to I_CACollectionStep            as _CollStepLast                 on  $projection.CACollectionStepOfLastDunning = _CollStepLast.CACollectionStep
  association [0..1] to I_CACollectionStep            as _CollStepReplaced             on  $projection.CAReplacedCollectionStep = _CollStepReplaced.CACollectionStep
  association [1..1] to I_CACompanyCodeGroup          as _CompCodeGroup                on  $projection.CACompanyCodeGroup = _CompCodeGroup.CACompanyCodeGroup
  association [0..1] to I_CADocumentHeader            as _DocSubstitute                on  $projection.CASubstituteDocumentNumber = _DocSubstitute.CADocumentNumber
  association [0..1] to I_CADocumentHeader            as _DocInterest                  on  $projection.CADocumentForDunningInterest = _DocInterest.CADocumentNumber
  association [0..1] to I_CADocumentHeader            as _DocCharge1                   on  $projection.CADocumentForDunningCharge1 = _DocCharge1.CADocumentNumber
  association [0..1] to I_CADocumentHeader            as _DocCharge2                   on  $projection.CADocumentForDunningCharge2 = _DocCharge2.CADocumentNumber
  association [0..1] to I_CADocumentHeader            as _DocCharge3                   on  $projection.CADocumentForDunningCharge3 = _DocCharge3.CADocumentNumber
  association [0..1] to I_CADunChrgAndIntrstPostgCode as _CADunChrgAndIntrstPostgCode1 on  $projection.CAPostingCodeForDunningCharge1 = _CADunChrgAndIntrstPostgCode1.CADunChrgAndIntrstPostgCode
  association [0..1] to I_CADunChrgAndIntrstPostgCode as _CADunChrgAndIntrstPostgCode2 on  $projection.CAPostingCodeForDunningCharge2 = _CADunChrgAndIntrstPostgCode2.CADunChrgAndIntrstPostgCode
  association [0..1] to I_CADunChrgAndIntrstPostgCode as _CADunChrgAndIntrstPostgCode3 on  $projection.CAPostingCodeForDunningCharge3 = _CADunChrgAndIntrstPostgCode3.CADunChrgAndIntrstPostgCode
  association [0..1] to I_CADunningProcedure          as _DunningProcedure             on  $projection.CADunningProcedure = _DunningProcedure.CADunningProcedure
  association [0..1] to I_CADunningLevel              as _DunningLevel                 on  $projection.CADunningProcedure = _DunningLevel.CADunningProcedure
                                                                                       and $projection.CADunningLevel     = _DunningLevel.CADunningLevel
  association [0..1] to I_CADunningLevelCategory      as _DunningLevelCat              on  $projection.CADunningLevelCategory = _DunningLevelCat.CADunningLevelCategory
  association [0..1] to I_CADunningNoticeGroup        as _DunNoticeGroup               on  $projection.CADunningNoticeGroup = _DunNoticeGroup.CADunningNoticeGroup
  association [0..1] to I_CADunningValuationStatus    as _CADunningValuationStatus     on  $projection.CADunningValuationStatus = _CADunningValuationStatus.CADunningValuationStatus
  association [0..1] to I_CAProviderContractHeader    as _ProviderContract             on  $projection.CASubApplication = 'P'
                                                                                       and $projection.CAContract       = _ProviderContract.CAProviderContract
  association [0..1] to I_CAStatisticalItemCode       as _CAStatisticalItemCode        on  $projection.CAStatisticalItemCode = _CAStatisticalItemCode.CAStatisticalItemCode
  association [0..1] to I_CASubApplication            as _CASubApplication             on  $projection.CASubApplication = _CASubApplication.CASubApplication
  association [0..1] to I_CASubstituteDocCategory     as _CASubstituteDocCategory      on  $projection.CASubstituteDocumentCategory = _CASubstituteDocCategory.CASubstituteDocumentCategory
  association [1..1] to I_CompanyCode                 as _CompCode                     on  $projection.CAStandardCompanyCode = _CompCode.CompanyCode
  association [1..1] to I_ContractAccountPartner      as _CAPartner                    on  $projection.BusinessPartner = _CAPartner.BusinessPartner
                                                                                       and $projection.ContractAccount = _CAPartner.ContractAccount
  association [1..1] to I_ContractAccountHeader       as _CAHeader                     on  $projection.ContractAccount = _CAHeader.ContractAccount
  association [0..1] to I_ContractAccountHeader       as _CAHeaderLeading              on  $projection.CALeadingContractAccount = _CAHeaderLeading.ContractAccount
  association [1..1] to I_Currency                    as _Currency                     on  $projection.TransactionCurrency = _Currency.Currency
  association [0..1] to I_Division                    as _Division                     on  $projection.Division = _Division.Division


{
  key laufd                                                       as CAMassRunDate,
  key cast(laufi as laufi_kk preserving type )                    as CAMassRunID,
      @ObjectModel.foreignKey.association: '_BusinessPartner'
      //  key cast(cast(gpart as abap.char(10)) as /scdl/dl_partyno) as BusinessPartner,
  key cast(gpart as bu_partner preserving type )                  as BusinessPartner,
      @ObjectModel.foreignKey.association: '_CAHeader'
  key cast(vkont as vkont_gfn_kk preserving type )                as ContractAccount,

  key mazae                                                       as CADunningCounter,

      /* organizational and master data */
      @ObjectModel.foreignKey.association: '_CompCodeGroup'
      opbuk                                                       as CACompanyCodeGroup,
      @ObjectModel.foreignKey.association: '_CompCode'
      stdbk                                                       as CAStandardCompanyCode,
      @ObjectModel.foreignKey.association: '_BusinessArea'
      cast(gsber as fis_rbusa preserving type )                   as BusinessArea,
      @ObjectModel.foreignKey.association: '_Division'
      cast(cast(spart as abap.char(2)) as spart preserving type ) as Division,
      vtref                                                       as CAContract,
      @ObjectModel.foreignKey.association: '_CASubApplication'
      subap                                                       as CASubApplication,
      @ObjectModel.foreignKey.association: '_CAHeaderLeading'
      vknt1                                                       as CALeadingContractAccount,
      @ObjectModel.foreignKey.association: '_BPAltvDunRcpnt'
      //cast(abwma as bu_partner)                                                    as CAAlternativeDunningRecipient,
      abwma                                                       as CAAlternativeDunningRecipient,
      /* dunning procedure */
      @ObjectModel.foreignKey.association: '_DunningProcedure'
      mahnv                                                       as CADunningProcedure,
      @ObjectModel.foreignKey.association: '_DunNoticeGroup'
      mgrup                                                       as CADunningNoticeGroup,
      @ObjectModel.foreignKey.association: '_DunningLevel'
      mahns                                                       as CADunningLevel,
      @ObjectModel.foreignKey.association: '_DunningLevelCat'
      mstyp                                                       as CADunningLevelCategory,

      /* collection management */
      vkontgrp                                                    as CAContrAcctGroupForCollMgmt,
      vtrefgrp                                                    as CAContractGroupForCollMgmt,
      itemgrp                                                     as CAClosedItemGroupForCollMgmt,
      itemgrp_last                                                as CAClosedItemGroupOfLastDunning,
      grpfield                                                    as CAGroupingFieldForCollMgmt,
      grpfield_last                                               as CAGroupingFieldOfLastDunning,
      @ObjectModel.foreignKey.association: '_CollectionStrategy'
      strat                                                       as CACollectionStrategy,
      @ObjectModel.foreignKey.association: '_CollectionStep'
      step                                                        as CACollectionStep,
      @ObjectModel.foreignKey.association: '_CollStepLast'
      step_last                                                   as CACollectionStepOfLastDunning,
      @ObjectModel.foreignKey.association: '_CollStepReplaced'
      step_replaced                                               as CAReplacedCollectionStep,
      @ObjectModel.foreignKey.association: '_CollStrategyReplaced'
      strat_champ                                                 as CAReplacedCollectionStrategy,
      tests                                                       as CACollectionTestSeries,
      limited                                                     as CACapForDunActyIsRestricted,
      relea                                                       as CADunningNoticeMustBeReleased,
      reldate                                                     as CALatestReleaseDate,
      relgroup                                                    as CAReleaseGroup,
      nexdt                                                       as CANextDunningDate,

      /* dates */
      ausdt                                                       as CAIssueDate,
      ausdt                                                       as DunningIssueDate,
      mdrkd                                                       as CADunningActivityRunDate,
      frdat                                                       as CAPaymentTargetDate,
      todat                                                       as CAKeyDateForConsideredPayts,

      /* amounts, charges and interests */
      @ObjectModel.foreignKey.association: '_Currency'
      cast(waers as fis_rwcur preserving type )                   as TransactionCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      msalm                                                       as CADunningBalance,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast(rsalm as rsalm_gfn_kk preserving type )                as CADunningReductionAmount,
      @ObjectModel.foreignKey.association: '_ChargesSchema'
      chgid                                                       as CADunningChargesSchema,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      mge1m                                                       as CAAmountForDunningCharge1,
      @ObjectModel.foreignKey.association: '_DocCharge1'
      mg1bl                                                       as CADocumentForDunningCharge1,
      @ObjectModel.foreignKey.association: '_ChargeType1'
      mg1ty                                                       as CATypeForDunningCharge1,
      @ObjectModel.foreignKey.association: '_CADunChrgAndIntrstPostgCode1'
      post1                                                       as CAPostingCodeForDunningCharge1,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      mge2m                                                       as CAAmountForDunningCharge2,
      @ObjectModel.foreignKey.association: '_DocCharge2'
      mg2bl                                                       as CADocumentForDunningCharge2,
      @ObjectModel.foreignKey.association: '_ChargeType2'
      mg2ty                                                       as CATypeForDunningCharge2,
      @ObjectModel.foreignKey.association: '_CADunChrgAndIntrstPostgCode2'
      post2                                                       as CAPostingCodeForDunningCharge2,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      mge3m                                                       as CAAmountForDunningCharge3,
      @ObjectModel.foreignKey.association: '_DocCharge3'
      mg3bl                                                       as CADocumentForDunningCharge3,
      @ObjectModel.foreignKey.association: '_ChargeType3'
      mg3ty                                                       as CATypeForDunningCharge3,
      @ObjectModel.foreignKey.association: '_CADunChrgAndIntrstPostgCode3'
      post3                                                       as CAPostingCodeForDunningCharge3,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      ( mge1m + mge2m + mge3m )                                   as CADunningChargeAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      mintm                                                       as CADunningInterestAmount,
      @ObjectModel.foreignKey.association: '_DocInterest'
      mibel                                                       as CADocumentForDunningInterest,

      bonit                                                       as CACreditWorthinessBeforeDun,
      xmsto                                                       as CADunningNoticeIsReversed,
      nrzas                                                       as CAPaymentFormNumber,
      xinfo                                                       as CADunningNoticeIsInfoOnly,
      cokey                                                       as CorrespondenceKey,
      xcoll                                                       as CAIsSubmittedToCollAgency,
      rfzas                                                       as CAPaymentFormExternalNumber,
      @ObjectModel.foreignKey.association: '_CAStatisticalItemCode'
      stakz                                                       as CAStatisticalItemCode,
      @ObjectModel.foreignKey.association: '_CASubstituteDocCategory'
      abwtp                                                       as CASubstituteDocumentCategory,
      @ObjectModel.foreignKey.association: '_DocSubstitute'
      abwbl                                                       as CASubstituteDocumentNumber,

      /* dunning valuation */
      sucpc                                                       as CASuccessPercentage,
      studt                                                       as CAMaximumDeferralDate,
      sucdt                                                       as CADunningValuationRunDate,
      @ObjectModel.foreignKey.association: '_CADunningValuationStatus'
      scdst                                                       as CADunningValuationStatus,

      // score and rank are switched in a si-include
      //score                                                  as CACollectionRating,
      //rank                                                   as CACollectionWorkItemRanking,

      _BPAltvDunRcpnt,
      _BusinessArea,
      _BusinessPartner,
      _CADunChrgAndIntrstPostgCode1,
      _CADunChrgAndIntrstPostgCode2,
      _CADunChrgAndIntrstPostgCode3,
      _CADunningValuationStatus,
      _CAHeader,
      _CAHeaderLeading,
      _CAPartner,
      _CAStatisticalItemCode,
      _CASubApplication,
      _CASubstituteDocCategory,
      _ChargesSchema,
      _ChargeType1,
      _ChargeType2,
      _ChargeType3,
      _CollectionStrategy,
      _CollStrategyReplaced,
      _CollectionStep,
      _CollStepLast,
      _CollStepReplaced,
      _CompCode,
      _CompCodeGroup,
      _Currency,
      _Division,
      _DocSubstitute,
      _DocInterest,
      _DocCharge1,
      _DocCharge2,
      _DocCharge3,
      _DunningLevel,
      _DunningLevelCat,
      _DunningProcedure,
      _DunNoticeGroup,
      _ProviderContract
}
