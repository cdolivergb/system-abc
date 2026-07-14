@AbapCatalog.sqlViewName: 'ICADUNITEM'

@AccessControl.authorizationCheck: #CHECK

@ClientHandling.algorithm: #SESSION_VARIABLE

@EndUserText.label: 'Dunning History Document Item'

//@Analytics.dataCategory: #DIMENSION
//@ObjectModel.representativeKey: 'CADunningCounter'
@ObjectModel: { usageType: { dataClass: #TRANSACTIONAL,
                             serviceQuality: #C,
                             sizeCategory: #XXL } }

@VDM.viewType: #BASIC

define view I_CADunningItem
  as select from fkkmaze
  association [1..1] to I_BusinessPartner          as _BusinessPartner       on  $projection.BusinessPartner = _BusinessPartner.BusinessPartner
  association [1..1] to I_CADocumentBPItemLogical  as _DocBPItem             on  $projection.CADocumentNumber       = _DocBPItem.CADocumentNumber
                                                                             and $projection.CARepetitionItemNumber = _DocBPItem.CARepetitionItemNumber
                                                                             and $projection.CABPItemNumber         = _DocBPItem.CABPItemNumber
                                                                             and $projection.CASubItemNumber        = _DocBPItem.CASubItemNumber
  association [1..1] to I_CADunningHeader          as _DunHeader             on  ( $projection.CAMassRunDate        = _DunHeader.CAMassRunDate
                                                                               and $projection.CAMassRunID          = _DunHeader.CAMassRunID
                                                                               and $projection.BusinessPartner      = _DunHeader.BusinessPartner
                                                                               and $projection.ContractAccount      = _DunHeader.ContractAccount
                                                                               and $projection.CADunningCounter     = _DunHeader.CADunningCounter )
                                                                             or  ( $projection.CAMassRunDate              = _DunHeader.CAMassRunDate
                                                                               and $projection.CAMassRunID                = _DunHeader.CAMassRunID
                                                                               and $projection.BusinessPartner            = _DunHeader.BusinessPartner
                                                                               and $projection.CADunningCounter           = _DunHeader.CADunningCounter
                                                                               and $projection.ContractAccountIsNotUnique = 'X' )
  association [0..1] to I_CADunningLevel           as _DunningLevel          on  $projection.CADunningProcedure = _DunningLevel.CADunningProcedure
                                                                             and $projection.CADunningLevel     = _DunningLevel.CADunningLevel
  association [0..1] to I_CADunningLevel           as _NextDunningLevel      on  $projection.CADunningProcedure = _NextDunningLevel.CADunningProcedure
                                                                             and $projection.CANextDunningLevel = _NextDunningLevel.CADunningLevel
  association [0..1] to I_CADunningLevelCategory   as _DunningLevelCat       on  $projection.CADunningLevelCategory = _DunningLevelCat.CADunningLevelCategory
  association [0..1] to I_CADunningProcedure       as _DunningProcedure      on  $projection.CADunningProcedure = _DunningProcedure.CADunningProcedure
  association [0..1] to I_CADocumentHeader         as _DocInterest           on  $projection.CADocumentForDunningInterest = _DocInterest.CADocumentNumber
  association [0..1] to I_CAProviderContractHeader as _ProviderContract      on  $projection.CASubApplication = 'P'
                                                                             and $projection.CAContract       = _ProviderContract.CAProviderContract
  association [0..1] to I_CASubApplication         as _CASubApplication      on  $projection.CASubApplication = _CASubApplication.CASubApplication
  association [1..1] to I_CompanyCode              as _CompCode              on  $projection.CompanyCode = _CompCode.CompanyCode
  association [1..1] to I_ContractAccountHeader    as _CAHeader              on  $projection.ContractAccount = _CAHeader.ContractAccount
  association [1..1] to I_ContractAccountPartner   as _CAPartner             on  $projection.BusinessPartner = _CAPartner.BusinessPartner
                                                                             and $projection.ContractAccount = _CAPartner.ContractAccount
  association [0..1] to I_ControllingArea          as _ControllingArea       on  $projection.controllingarea = _ControllingArea.ControllingArea
  association [1..1] to I_Currency                 as _Currency              on  $projection.TransactionCurrency = _Currency.Currency
  association [0..1] to I_Division                 as _Division              on  $projection.Division = _Division.Division
  association [0..*] to I_ProfitCenter             as _ProfitCenter          on  $projection.ProfitCenter    = _ProfitCenter.ProfitCenter
                                                                             and $projection.controllingarea = _ProfitCenter.ControllingArea
  association [0..1] to I_Segment                  as _Segment               on  $projection.Segment = _Segment.Segment
  association [0..1] to I_CAStatisticalItemCode    as _CAStatisticalItemCode on  $projection.CAStatisticalItemCode = _CAStatisticalItemCode.CAStatisticalItemCode
{
      //@ObjectModel.foreignKey.association: '_DunHeader'
  key laufd                                                               as CAMassRunDate,
  key cast(laufi as laufi_kk preserving type )                            as CAMassRunID,
      @ObjectModel.foreignKey.association: '_BusinessPartner'
      //@ObjectModel.foreignKey.association: '_CAPartner'
  key cast(gpart as bu_partner preserving type )                          as BusinessPartner,
      @ObjectModel.foreignKey.association: '_CAHeader'
  key cast(vkont as vkont_gfn_kk preserving type )                        as ContractAccount,
  key mazae                                                               as CADunningCounter,
      //@ObjectModel.foreignKey.association: '_DocBPItem'
  key opbel                                                               as CADocumentNumber,
  key opupw                                                               as CARepetitionItemNumber,
  key opupk                                                               as CABPItemNumber,
  key opupz                                                               as CASubItemNumber,

      /* organizational and master data */
      @ObjectModel.foreignKey.association: '_CompCode'
      bukrs                                                               as CompanyCode,
      vtref                                                               as CAContract,
      @ObjectModel.foreignKey.association: '_CASubApplication'
      subap                                                               as CASubApplication,
      @ObjectModel.foreignKey.association: '_Segment'
      cast(cast(segment as abap.char(10)) as fb_segment preserving type ) as Segment,
      @ObjectModel.foreignKey.association: '_ProfitCenter'
      cast(cast(prctr as abap.char(10)) as fis_prctr preserving type )    as ProfitCenter,
      @ObjectModel.foreignKey.association: '_Division'
      cast(cast(spart as abap.char(2)) as spart preserving type )         as Division,

      /* amounts */
      @ObjectModel.foreignKey.association: '_Currency'
      cast(waers as fis_rwcur preserving type)                            as TransactionCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      mbetm                                                               as CADunningAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      mintm                                                               as CADunningInterestAmount,
      @ObjectModel.foreignKey.association: '_DocInterest'
      mibel                                                               as CADocumentForDunningInterest,

      /* dates */
      faedn                                                               as CANetDueDate,
      mdrkd                                                               as CADunningActivityRunDate,
      ausdt                                                               as CAIssueDate,

      @ObjectModel.foreignKey.association: '_DunningLevel'
      mahns                                                               as CADunningLevel,
      @ObjectModel.foreignKey.association: '_DunningLevelCat'
      mstyp                                                               as CADunningLevelCategory,
      @ObjectModel.foreignKey.association: '_NextDunningLevel'
      mahnn                                                               as CANextDunningLevel,
      xmfak                                                               as CADunningLevelIsOptional,
      xmsus                                                               as CADunningLevelIsOnlyForIntRsn,
      xmsto                                                               as CADunningNoticeIsReversed,
      cast(xinfo as xinfg_kk preserving type)                             as CADunningNoticeIsInfoOnly,
      @ObjectModel.foreignKey.association: '_CAStatisticalItemCode'
      stakz                                                               as CAStatisticalItemCode,
      xmvkt                                                               as ContractAccountIsNotUnique,
      @ObjectModel.foreignKey.association: '_DunningProcedure'
      mahnv                                                               as CADunningProcedure,
      higherdl                                                            as CAItemHasHigherDunningLevel,
      dalin                                                               as CAItemIsCreatedByDunActyRun,
      @ObjectModel.foreignKey.association: '_ControllingArea'
      _CompCode.ControllingArea,
      mbeth                                                               as CADunningAmountInLocalCurrency,

      // Associations
      _BusinessPartner,
      _CAHeader,
      _CAPartner,
      _CAStatisticalItemCode,
      _CASubApplication,
      _CompCode,
      _ControllingArea,
      _Currency,
      _Division,
      _DocBPItem,
      _DocInterest,
      _DunHeader,
      _DunningLevel,
      _DunningLevelCat,
      _DunningProcedure,
      _NextDunningLevel,
      _ProfitCenter,
      _ProviderContract,
      _Segment
}
