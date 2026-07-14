@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Dunning Level'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel: { modelingPattern: #NONE,
                representativeKey: 'CADunningLevel',
                sapObjectNodeType.name: 'ContrAcctgDunningLevel',
                supportedCapabilities: [ #CDS_MODELING_ASSOCIATION_TARGET,
                                         #CDS_MODELING_DATA_SOURCE,
                                         #SQL_DATA_SOURCE ],
                usageType: { dataClass: #CUSTOMIZING,
                             serviceQuality: #A,
                             sizeCategory: #S } }

@VDM.viewType: #BASIC

define view entity I_CADunningLevel
  as select from tfk047b

  association [0..*] to I_CADunningLevelText     as _Text             on  $projection.CADunningProcedure = _Text.CADunningProcedure
                                                                      and $projection.CADunningLevel     = _Text.CADunningLevel
  association [1..1] to I_CADunningProcedure     as _DunningProcedure on  $projection.CADunningProcedure = _DunningProcedure.CADunningProcedure
  association [1..1] to I_CADunningLevelCategory as _DunningLevelCat  on  $projection.CADunningLevelCategory = _DunningLevelCat.CADunningLevelCategory
  association [0..1] to I_CAInterestCode         as _InterestCode     on  $projection.CAInterestCode = _InterestCode.CAInterestCode
  association [0..1] to I_CAChargesSchema        as _ChargesSchema    on  $projection.CADunningChargesSchema = _ChargesSchema.CAChargesSchema

{
      @ObjectModel.foreignKey.association: '_DunningProcedure'
  key mahnv    as CADunningProcedure,
      @ObjectModel.text.association: '_Text'
  key mahns    as CADunningLevel,

      vertg    as CANumberOfDaysInArrears,
      rhyth    as CADunningFrequencyInDays,
      frist    as CADaysToPaymentDeadline,
      xpost    as CAAllItemsArePrinted,
      xaend    as CADunningNoticeIsAlwaysCreated,
      bonig    as CACreditWorthinessRatingValue,
      xmfak    as CADunningLevelIsOptional,
      xmsus    as CADunningLevelIsOnlyForIntRsn,
      @ObjectModel.foreignKey.association: '_InterestCode'
      ikey     as CAInterestCode,
      ipost    as CAPostingCodeForDunInterest,
      icalc    as CAInterestIsCalculated,
      @ObjectModel.foreignKey.association: '_ChargesSchema'
      chgid    as CADunningChargesSchema,
      @ObjectModel.foreignKey.association: '_DunningLevelCat'
      mstyp    as CADunningLevelCategory,
      xextm    as CADunningLevelSettingCode,
      avert    as CANumberOfDaysInArrearsExt,
      arhyt    as CADunningFrequencyInDaysExt,
      xnbgm    as CAOnlyItmsOfLastDunLvlAreAllwd,
      mempf    as CADunningRecipientDetnCode,
      intfirst as CAIntrstIsCalculatedBfrCharges,
      eritg    as CADaysBeforeDueDateForReminder,
      minpz    as CAMinimalPctOfAmountStillOpen,
      newdc    as CAIntrstAndChargeIsAddedToHist,
      xdsuc    as CADunningSuccessCanBeEvaluated,

      /* associations */
      _Text,
      _DunningProcedure,
      _DunningLevelCat,
      _InterestCode,
      _ChargesSchema

}
