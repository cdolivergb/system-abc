*&---------------------------------------------------------------------*
*&  Include           LFKMEF01
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Form  READ_PARTNER_BANK
*&---------------------------------------------------------------------*
FORM READ_PARTNER_BANK  TABLES   T_PBANK TYPE TYPE_T_PBANK
                        USING    U_GPART LIKE BUT000-PARTNER
                                 U_EBVTY TYPE EBVTY_KK        "Note 1979354
                                 U_FAEDN TYPE SY-DATLO.

DATA: valdt    TYPE sy-datlo.
DATA: l_t_but0bk TYPE BUT0BK_T,                               "Note 1979354
      l_embvt    TYPE BU_BKVID.                               "Note 1979354
FIELD-SYMBOLS: <bank> LIKE LINE OF l_t_but0bk.                "Note 1979354

  REFRESH T_PBANK.
  CLEAR T_PBANK.

  l_embvt    = U_EBVTY.                                       ">> Note 1979354
  CALL FUNCTION 'FKK_SEPA_GET_BANKS_FOR_BKVID'
    EXPORTING
      I_GPART           =   U_GPART
      I_BKVID           =   l_embvt
      I_VALDT_SEL       =   U_FAEDN
    IMPORTING
      ET_BANKS          =   l_t_but0bk.                       "<< Note 1979354

* Read IBAN and SWIFT
  LOOP AT l_t_but0bk ASSIGNING <bank>.                        "Note 1979354
    IF <bank>-iban IS INITIAL.            "Note 1889613
      CLEAR: valdt.
*     Read IBAN
    CALL FUNCTION 'READ_IBAN'
      EXPORTING
        i_banks           = <bank>-banks
        i_bankl           = <bank>-bankl
        i_bankn           = <bank>-bankn
        i_bkont           = <bank>-bkont
        i_bkref           = <bank>-bkref
      IMPORTING
        e_iban            = <bank>-iban
        e_iban_valid_from = valdt
      EXCEPTIONS
        iban_not_found    = 1.
    IF sy-subrc NE 0 OR valdt GT U_FAEDN.
      CLEAR <bank>-iban.
    ENDIF.
    ENDIF.                                "Note 1889613

    MOVE-CORRESPONDING <bank> TO T_PBANK.
*   Read SWIFT
    PERFORM READ_SWIFT USING T_PBANK-banks
                             T_PBANK-bankl
                    CHANGING T_PBANK-swift.
    APPEND T_PBANK.
  ENDLOOP.

ENDFORM.                    " READ_PARTNER_BANK
*&---------------------------------------------------------------------*
*&      Form  READ_SWIFT
*&---------------------------------------------------------------------*
FORM READ_SWIFT  USING    U_BANKS LIKE BNKA-BANKS
                          U_BANKL LIKE BNKA-BANKL
                 CHANGING C_SWIFT LIKE BNKA-SWIFT.

  READ TABLE T_BNKA WITH KEY BANKS = U_BANKS
                             BANKL = U_BANKL.
  IF SY-SUBRC NE 0.
    CLEAR T_BNKA.
    SELECT SINGLE * FROM BNKA INTO  CORRESPONDING FIELDS OF T_BNKA
                              WHERE BANKS = U_BANKS
                              AND   BANKL = U_BANKL.
    IF SY-SUBRC NE 0.
      CLEAR T_BNKA.
      T_BNKA-BANKS = U_BANKS.
      T_BNKA-BANKL = U_BANKL.
    ENDIF.
    APPEND T_BNKA.
  ENDIF.

  C_SWIFT     = T_BNKA-SWIFT.

ENDFORM.                    " READ_SWIFT
