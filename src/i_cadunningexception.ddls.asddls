@EndUserText.label: 'Mahnausnahme'
@VDM.viewType: #BASIC
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.sizeCategory: #XXL
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ClientHandling.algorithm: #SESSION_VARIABLE
@AccessControl.authorizationCheck: #CHECK
@AbapCatalog.sqlViewName: 'ICADUNEXCPTN'
define view I_CADunningException as select from fkkmaex
  association [1..1] to I_CompanyCode              as _CompCode on  $projection.CompanyCode = _CompCode.CompanyCode
  association [0..1] to I_BusinessArea             as _BusinessArea on  $projection.BusinessArea = _BusinessArea.BusinessArea  
  association [0..1] to I_Segment                  as _Segment on  $projection.Segment = _Segment.Segment
  association [0..1] to I_Division                 as _Division on  $projection.Division = _Division.Division  
  association [0..*] to I_ProfitCenter             as _ProfitCenter on  $projection.ProfitCenter    = _ProfitCenter.ProfitCenter
                                                                    and $projection.controllingarea = _ProfitCenter.ControllingArea
  association [1..1] to I_Currency                 as _Currency on  $projection.TransactionCurrency = _Currency.Currency     
  association [1..1] to I_BusinessPartner          as _BusinessPartner on $projection.BusinessPartner = _BusinessPartner.BusinessPartner  
  association [1..1] to I_ContractAccountHeader    as _CAHeader on  $projection.ContractAccount = _CAHeader.ContractAccount
  association [1..1] to I_ContractAccountPartner   as _CAPartner on  $projection.BusinessPartner = _CAPartner.BusinessPartner
                                                                 and $projection.ContractAccount = _CAPartner.ContractAccount
  association [0..1] to I_CAProviderContractHeader as _ProviderContract  on  $projection.CASubApplication = 'P'
                                                                         and $projection.CAContract = _ProviderContract.CAProviderContract
  association [1..1] to I_CADocumentBPItemLogical  as _DocBPItem on  $projection.CADocumentNumber       = _DocBPItem.CADocumentNumber
                                                                 and $projection.CARepetitionItemNumber = _DocBPItem.CARepetitionItemNumber
                                                                 and $projection.CABPItemNumber         = _DocBPItem.CABPItemNumber
                                                                 and $projection.CASubItemNumber        = _DocBPItem.CASubItemNumber
  association [0..1] to I_ControllingArea          as _ControllingArea on  $projection.controllingarea   = _ControllingArea.ControllingArea
  association [1..1] to I_CAMainTransaction        as _MainTransaction on  $projection.CAApplicationArea = _MainTransaction.CAApplicationArea
                                                                       and $projection.CAMainTransaction = _MainTransaction.CAMainTransaction
  association [1..1] to I_CASubTransaction         as _SubTransaction on  $projection.CAApplicationArea = _SubTransaction.CAApplicationArea
                                                                      and $projection.CAMainTransaction = _SubTransaction.CAMainTransaction
                                                                      and $projection.CASubTransaction  = _SubTransaction.CASubTransaction
  association [0..1] to I_CADocumentType           as _DocType on  $projection.CADocumentType = _DocType.CADocumentType
                                                               and $projection.CAApplicationArea = _DocType.CAApplicationArea   
  association [1..1] to I_CADunningLockReason      as _DunningLockRsn on $projection.CADunningLockReason = _DunningLockRsn.CADunningLockReason                                                                                                                                    
  association [0..1] to I_CADunningExceptionReason as _DunExceptionReason on $projection.CADunningExceptionReason = _DunExceptionReason.CADunningExceptionReason
  association [1..1] to I_CAApplicationArea        as _ApplArea on  $projection.CAApplicationArea = _ApplArea.CAApplicationArea                                                                             
{
      //@ObjectModel.foreignKey.association: '_DunHeader' 
  key laufd                                                  as CAMassRunDate,
  key cast(laufi as laufi_kk preserving type )               as CAMassRunID,
      @ObjectModel.foreignKey.association: '_BusinessPartner'  
      //@ObjectModel.foreignKey.association: '_CAPartner'
//  key cast(cast(gpart as abap.char(10)) as /scdl/dl_partyno) as BusinessPartner,
  key cast(gpart as bu_partner preserving type )             as BusinessPartner,
      @ObjectModel.foreignKey.association: '_CAHeader'
  key cast(vkont as vkont_gfn_kk preserving type )           as ContractAccount,
      //@ObjectModel.foreignKey.association: '_DocBPItem'   
  key opbel                                                  as CADocumentNumber,
  key opupw                                                  as CARepetitionItemNumber,
  key opupk                                                  as CABPItemNumber,
  key opupz                                                  as CASubItemNumber,
  
      /* organizational and master data */
      @ObjectModel.foreignKey.association: '_CompCode'      
      bukrs                                                  as CompanyCode,
      vtref                                                  as CAContract,
      subap                                                  as CASubApplication,
      @ObjectModel.foreignKey.association: '_BusinessArea'
      cast(cast(gsber as abap.char(4)) as fis_rbusa)         as BusinessArea,      
      @ObjectModel.foreignKey.association: '_Segment'
      cast(cast(segment as abap.char(10)) as fb_segment)     as Segment,
      @ObjectModel.foreignKey.association: '_ProfitCenter'      
      cast(cast(prctr as abap.char(10)) as fis_prctr)        as ProfitCenter,
      @ObjectModel.foreignKey.association: '_Division'      
      cast(cast(spart as abap.char(2)) as spart)             as Division,
      
      /* amounts */
      @ObjectModel.foreignKey.association: '_Currency'      
      cast(waers as fis_rwcur)                               as TransactionCurrency,   
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      betrw                                                  as CAAmountInTransactionCurrency,
      
      /* dates */
      faedn                                                  as CANetDueDate,
      ausdt                                                  as CAIssueDate,
      
      /* document data */
      @ObjectModel.foreignKey.association: '_ApplArea'            
      applk                                                  as CAApplicationArea,      
      @ObjectModel.foreignKey.association: '_MainTransaction'
      hvorg                                                  as CAMainTransaction,
      @ObjectModel.foreignKey.association: '_SubTransaction'
      tvorg                                                  as CASubTransaction,
      kofiz                                                  as CAAccountDeterminationCode,
      @ObjectModel.foreignKey.association: '_DocType'
      blart                                                  as CADocumentType,
      stakz                                                  as CAStatisticalItemCode,
      
      @ObjectModel.foreignKey.association: '_DunningLockRsn'
      mansp                                                  as CADunningLockReason,
      @ObjectModel.foreignKey.association: '_DunExceptionReason'
      poken                                                  as CADunningExceptionReason,
      @ObjectModel.foreignKey.association: '_ControllingArea'       
      _CompCode.ControllingArea,            
      
      _CompCode,
      _BusinessArea,
      _Segment,
      _Division,
      _ProfitCenter,
      _Currency,
      _BusinessPartner,
      _CAHeader,
      _CAPartner,
      _ProviderContract,
      _DocBPItem,
      _ControllingArea,
      _MainTransaction,
      _SubTransaction,
      _DocType,   
      _DunningLockRsn,   
      _DunExceptionReason,
      _ApplArea
}
