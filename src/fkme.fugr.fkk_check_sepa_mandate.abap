FUNCTION FKK_CHECK_SEPA_MANDATE.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_BUKRS) TYPE  BUKRS
*"     VALUE(I_GPART) TYPE  GPART_KK
*"     VALUE(I_GPART_PAYER) TYPE  ABWRE_KK
*"     VALUE(I_VKONT) TYPE  VKONT_KK
*"     VALUE(I_VTREF) TYPE  VTREF_KK OPTIONAL
*"     VALUE(I_EZAVE) TYPE  EZAWE_KK
*"     VALUE(I_EBVTY) TYPE  EBVTY_KK
*"     VALUE(I_AUSDT) TYPE  AUSDT_KK
*"     VALUE(I_EMMND) TYPE  EMMND_KK OPTIONAL
*"  EXPORTING
*"     REFERENCE(CHECK_UNSUCCESSFUL) TYPE  XFELD
*"  EXCEPTIONS
*"      SEPA_NOT_ACTIVE
*"      INVALID_PAYMENT_METHOD
*"      MISSING_IBAN
*"      MISSING_SWIFT
*"      BANK_NOT_FOUND
*"      NOT_VALID
*"----------------------------------------------------------------------
  DATA: L_FKK042Z LIKE FKK042Z,
        T_PBANK   TYPE TYPE_T_PBANK.

  DATA: LT_MANTAB   TYPE SEPA_TAB_DATA_MANDATE_DATA,
        LS_MANTAB   TYPE SEPA_STR_DATA_MANDATE_DATA.
  DATA: L_NOT_VALID TYPE BOOLEAN,
        L_FLG_MISSING_SWIFT TYPE BOOLEAN,
        L_FLG_MISSING_IBAN  TYPE BOOLEAN.
  DATA: L_STATUS    TYPE SEPA_STATUS,
        L_INTKEY    TYPE SEPA_STR_MANDATE_KEY,
        L_CRIT      TYPE SEPA_GET_CRITERIA_MANDATE,
        L_FUNCNAME        TYPE FUNCNAME,                       "Note 1979354
        L_SNDID_LOW       TYPE SEPA_SND_ID,
        L_SNDID_HIGH      TYPE SEPA_SND_ID,
        L_REC_ID          TYPE SEPA_REC_ID,
        L_CRDID           TYPE SEPA_CRDID,
        T_GPART           TYPE IGPART_T,
        L_APPEND          TYPE XFELD,
        LT_M_FAILED       TYPE SEPA_TAB_MANDATE_KEY_EXTERNAL.  "Note 1979354


  FIELD-SYMBOLS: <bank> LIKE LINE OF t_pbank,
                 <t_gpart> LIKE LINE OF t_gpart.               "Note 1979354
  CONSTANTS: C_SEPA_FICA TYPE SEPA_ANWND VALUE '1',
             C_BOR_BUPA  TYPE SWO_OBJTYP VALUE 'BUS1006'.

  CHECK_UNSUCCESSFUL = 'X'.

* Only for active SEPA
  CALL FUNCTION 'SEPA_CUSTOMIZING_READ'
    EXPORTING
     I_ANWND          = C_SEPA_FICA
    EXCEPTIONS
     NOT_ACTIV        = 1
     OTHERS           = 2.
  IF SY-SUBRC NE 0.
*   SEPA is not active for FI-CA - check successful
    CLEAR CHECK_UNSUCCESSFUL.
    MESSAGE E160(SEPA) RAISING SEPA_NOT_ACTIVE.          "Note 1816722
  ENDIF.

* Read attributes for payment methods
  CALL FUNCTION 'FKK_PAYMENT_METHOD_READ'
    EXPORTING
      I_BUKRS   = I_BUKRS
      I_GPART   = I_GPART                                "Note 1816722
      I_VKONT   = I_VKONT
      I_PYMET   = I_EZAVE
    IMPORTING
      E_FKK042Z = L_FKK042Z
    EXCEPTIONS
      ERROR_MESSAGE  = 1                                 "Note 1816722
      OTHERS         = 2.                                "Note 1816722
  IF SY-SUBRC NE 0.
*   Error in reading of payment method
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno    "Note 1816722
          WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
          RAISING INVALID_PAYMENT_METHOD.
  ELSE.
    IF L_FKK042Z-XSEPA EQ SPACE.
*     Payment method is not relevant for SEPA
*     Check successful - no error
      CLEAR CHECK_UNSUCCESSFUL.
      MESSAGE E055(FKK_SEPA) WITH I_EZAVE                "Note 1816722
        RAISING SEPA_NOT_ACTIVE.
    ENDIF.
  ENDIF.

  IF L_FKK042Z-XBKKT IS INITIAL.
*   Payment method is not Bank account - no SEPA check
*   Check successful - no error
    CLEAR CHECK_UNSUCCESSFUL.
    MESSAGE E023(FKK_SEPA) WITH I_GPART I_VKONT
                           RAISING SEPA_NOT_ACTIVE.      "Note 1816722
  ENDIF.

* read partner's banks
  PERFORM READ_PARTNER_BANK TABLES T_PBANK
                             USING I_GPART_PAYER
                                   I_EBVTY               "Note 1979354
                                   I_AUSDT.

* Read parameters for mass selection of SEPA mandate
  IF g_first_call EQ 'X'.
    CALL FUNCTION 'FKK_SEPA_MASS_INIT_DUN_GET'           "Note 1979354
      IMPORTING
        i_mass_sepa  = g_mass_sepa
        t_gpart      = t_gpart.                          "Note 1979354
    CLEAR g_first_call.

  IF g_mass_sepa EQ 'X'.
*   Read all SEPA mandates for mass processing
    L_FUNCNAME = 'SEPA_MANDATES_API_MULT_GET'.
    CALL FUNCTION 'FUNCTION_EXISTS'
      EXPORTING
        FUNCNAME           = L_FUNCNAME
      EXCEPTIONS
        FUNCTION_NOT_EXIST = 1
        ERROR_MESSAGE      = 2
        OTHERS             = 3.
    IF SY-SUBRC = 0.
*     L_CRDID will be derived from BUKRS in SEPA_MANDATES_API_MULT_GET
*      L_CRDID  =  TFK042B-REC_CRDID.
      L_REC_ID = I_BUKRS.
      LOOP AT T_GPART ASSIGNING <t_gpart>.
        L_SNDID_LOW  = <t_gpart>-LOW.
        L_SNDID_HIGH = <t_gpart>-HIGH.
        CALL FUNCTION L_FUNCNAME
          EXPORTING
            IV_ANWND           = C_SEPA_FICA
*            IV_CRDID           = L_CRDID
            IV_REC_ID          = L_REC_ID
            IV_REC_TYPE        = 'BUS0002'     "Company code
            IV_SNDID_LOW       = L_SNDID_LOW
            IV_SNDID_HIGH      = L_SNDID_HIGH
            IX_APPEND          = L_APPEND
          IMPORTING
*           ET_MANDATES        =
            ET_MANDATES_FAILED = LT_M_FAILED.

*       cross ref
        SET EXTENDED CHECK OFF.
        IF 1 = 2.
          CALL FUNCTION 'SEPA_MANDATES_API_MULT_GET'.
        ENDIF.
        SET EXTENDED CHECK ON.
        L_APPEND = 'X'.
      ENDLOOP.
    ENDIF.
  ENDIF.
  ENDIF.

  LOOP AT T_PBANK ASSIGNING <bank>.
*   IBAN is necessary and missing? (S=SWIFT,X=IBAN,Y=SWIFT+IBAN)
    IF L_FKK042Z-XIBAN CA 'XY' AND
      <bank>-IBAN IS INITIAL.
*     Missing IBAN - Validity Mandate check is not necessary
      L_FLG_MISSING_IBAN = 'X'.
      CONTINUE.
    ENDIF.

*   SWIFT-Code is necessary and missing?
    IF L_FKK042Z-XIBAN CA 'SY' AND
      <bank>-SWIFT IS INITIAL.
*     Missing SWIFT - Validity Mandate check is not necessary
      L_FLG_MISSING_SWIFT = 'X'.
      CONTINUE.
    ENDIF.

    CLEAR L_CRIT.
* ...get all mandates for GPART / IBAN / FI-CA
    IF I_EMMND IS NOT INITIAL.                        ">> 1979354
      CALL FUNCTION 'FKK_SEPA_TRANSFORM_TO_LONGID'
        EXPORTING
          I_GPART       =  I_GPART_PAYER
          I_EMMND       =  I_EMMND
        IMPORTING
          E_MNDID       =  L_CRIT-MNDID.
      L_CRIT-MVERS     = '0000'.
    ENDIF.                                            "<< 1979354
    L_CRIT-ANWND     =  C_SEPA_FICA.
    L_CRIT-SND_IBAN  = <bank>-IBAN.
    L_CRIT-SND_TYPE  =  C_BOR_BUPA.          " Business partner
    L_CRIT-SND_ID    =  I_GPART_PAYER.

    CALL FUNCTION 'SEPA_MANDATES_API_GET'
      EXPORTING
        I_SEL_CRITERIA = L_CRIT
      IMPORTING
        ET_MANDATES    = LT_MANTAB.

*    DELETE LT_MANTAB WHERE REC_ID NE IMPORT-OPBUK. Check Company code group!

    LOOP AT LT_MANTAB INTO LS_MANTAB.
      CLEAR: L_NOT_VALID.
      L_INTKEY-MGUID = LS_MANTAB-MGUID.
      CALL FUNCTION 'SEPA_MANDATE_API_CHECK_VALID'
        EXPORTING
          I_ANWND             = C_SEPA_FICA
          I_STR_MANDATE_KEY   = L_INTKEY
* (depending on mandate type, the date should be + 2 / + 5 days...)
          I_DATE              = I_AUSDT
        IMPORTING
          E_MANDATE_NOT_VALID = L_NOT_VALID
          E_MANDATE_STATUS    = L_STATUS
        EXCEPTIONS
          GLOBAL_LOCK_ACTIVE  = 4.
      IF  SY-SUBRC    EQ 0
      AND L_NOT_VALID EQ SPACE
      AND L_STATUS    EQ '1'.
*       Mandate is valid - at least one valid mandate
*       Reference to VKONT                              ">> Note 1889613
        IF  I_VKONT NE SPACE
          AND LS_MANTAB-REF_TYPE EQ 'CA_CONTACC'
          AND LS_MANTAB-REF_ID   NE I_VKONT.
          CHECK_UNSUCCESSFUL = 'X'.
*       Reference for VTREF - Mandate is specific for VTREF
        ELSEIF LS_MANTAB-REF_TYPE EQ 'CA_VTREF'         "Note 2047901
          AND LS_MANTAB-REF_ID   NE I_VTREF.
          CHECK_UNSUCCESSFUL = 'X'.                     "Note 1934796
        ELSE.
          CLEAR CHECK_UNSUCCESSFUL.
          RETURN.
        ENDIF.                                           "<< Note 1889613
      ELSE.
        CHECK_UNSUCCESSFUL = 'X'.
      ENDIF.
    ENDLOOP.
    IF SY-SUBRC NE 0.
*     No valid mandate for bank
      CHECK_UNSUCCESSFUL = 'X'.
    ENDIF.
  ENDLOOP.
  IF SY-SUBRC NE 0.
*   No valid partner bank
    CHECK_UNSUCCESSFUL = 'X'.
    MESSAGE E029(FKK_SEPA) WITH I_VKONT RAISING BANK_NOT_FOUND.
  ENDIF.

  IF CHECK_UNSUCCESSFUL = 'X'.
    IF L_FLG_MISSING_IBAN = 'X'.
*     Missing IBAN
      MESSAGE E008(FKK_SEPA) WITH I_GPART_PAYER RAISING MISSING_IBAN.
    ELSEIF L_FLG_MISSING_SWIFT = 'X'.
*     Missing SWIFT
      MESSAGE E009(FKK_SEPA) WITH I_GPART_PAYER RAISING MISSING_SWIFT.
    ELSE.
*     No valid mandate for any bank
      MESSAGE E151(SEPA) RAISING NOT_VALID.
    ENDIF.
  ENDIF.

ENDFUNCTION.
