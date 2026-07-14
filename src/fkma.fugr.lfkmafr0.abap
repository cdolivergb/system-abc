*----------------------------------------------------------------------*
*   INCLUDE LFKMAFR0                                                   *
*----------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Form  REVERSE_DOCUMENT
*&---------------------------------------------------------------------*
*      -->P_HILF_BLART  text
*      -->P_HILF_AUGRD  text
*      -->P_FIKEY  text
*      -->P_I_FKKMAKO_MG1BL  text
*----------------------------------------------------------------------*
FORM reverse_document USING    p_blart LIKE fkkko-blart
                               p_augrd LIKE fkkop-augrd
                               p_fikey LIKE fkkko-fikey
                               p_resob LIKE dfkksumc-resob
                               p_resky LIKE dfkksumc-resky
                               p_stdbk LIKE fkkmako-stdbk
                               p_opbel LIKE fkkop-opbel
                               p_ignore_reverse_error TYPE xfeld
                               p_rvrsn TYPE rvrsn_kk
                    CHANGING   p_doc_not_reversed   TYPE xfeld.

  DATA: i_stodt LIKE fkkko-budat.

  IF p_opbel IS INITIAL.
    RETURN.
  ENDIF.

  "Check the posting date, and if needed determine an alternative one
  PERFORM reverse_budat_get USING    p_opbel
                                     p_stdbk
                            CHANGING i_stodt. "reversal posting date

  CONSTANTS co_herkf_reversal TYPE fkkko-herkf VALUE '02'.
  STATICS:  s_massposting     LIKE boole-boole,
            s_checked         LIKE boole-boole.
* mass activity: MEM_RESOB and MEM_RESKY have been stored
  IF s_checked IS INITIAL.
    CALL FUNCTION 'FKK_CREATE_DOC_MASS_CHECK'
      IMPORTING
        E_MASSPOSTING       = s_massposting.
    MOVE 'X' to s_checked.
  ENDIF.

  IF NOT s_massposting IS INITIAL.
    CALL FUNCTION 'FKK_REVERSE_DOC_MASS'
      EXPORTING
        i_opbel                 = p_opbel
        i_blart                 = p_blart
        i_augrd                 = p_augrd
        i_herkf                 = co_herkf_reversal
        i_stodt                 = i_stodt
        i_no_partial            = 'X'
        i_fikey                 = p_fikey
        i_rvrsn                 = p_rvrsn
      EXCEPTIONS
        error_message           = 1
        OTHERS                  = 2.

  ELSE.
    CALL FUNCTION 'FKK_REVERSE_DOC'
      EXPORTING
        i_opbel       = p_opbel
        i_blart       = p_blart
        i_augrd       = p_augrd
        i_fikey       = p_fikey
        i_herkf       = co_herkf_reversal                     " = '02'
        i_stodt       = i_stodt
        i_no_partial  = 'X'
        i_resob       = p_resob
        i_resky       = p_resky
        i_rvrsn       = p_rvrsn
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
  ENDIF.

  IF sy-subrc > 0
    AND NOT ( sy-msgid = '>0' AND sy-msgno = '352' )
    AND NOT ( sy-msgid = '>0' AND sy-msgno = '091' ). " note 423590

    IF NOT p_ignore_reverse_error IS INITIAL.
*-- Document cleared: create credit note
      MOVE: 'X' TO p_doc_not_reversed.
    ELSE.
      MESSAGE ID sy-msgid TYPE 'I' NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
              RAISING reverse_error.
    ENDIF.
  ENDIF.
* Where-used for document source key reversal
  IF 0 = 1. CALL FUNCTION 'FKK_HERKF_02'. ENDIF.

ENDFORM.                               " REVERSE_DOCUMENT
*&---------------------------------------------------------------------*
*&      Form  REVERSE_BUDAT_GET
*&---------------------------------------------------------------------*

FORM reverse_budat_get  USING    iv_opbel TYPE opbel_kk
                                 iv_stdbk TYPE stdbk_kk
                        CHANGING ev_stodt TYPE stodt_kk.

  TYPES: BEGIN OF lty_period_fi, "For DFKKOP
           bukrs TYPE bukrs,
         END OF lty_period_fi.

  TYPES: BEGIN OF lty_period_co, "For DFKKOPK
           bukrs TYPE bukrs,
           hkont TYPE hkont_kk,
         END OF lty_period_co.

  DATA lt_period_fi        TYPE TABLE OF lty_period_fi.
  DATA ls_period_fi        TYPE lty_period_fi.
  DATA lt_period_co        TYPE TABLE OF lty_period_co.
  DATA ls_period_co        TYPE lty_period_co.
  DATA lx_period_fi_closed TYPE xfeld.
  DATA lx_period_co_closed TYPE xfeld.
  DATA lv_budat_orig       TYPE budat_kk.
  DATA lv_stodt_fi_test    TYPE stodt_kk.
  DATA lv_stodt_co_test    TYPE stodt_kk.
  DATA lv_stodt_fi_max     TYPE stodt_kk.
  DATA lv_stodt_co_max     TYPE stodt_kk.

  "Collect company codes from DFKKOP, w/o HKONT
  SELECT DISTINCT bukrs FROM dfkkop
    INTO CORRESPONDING FIELDS OF TABLE lt_period_fi
    WHERE opbel = iv_opbel.

  IF NOT iv_stdbk IS INITIAL.
    ls_period_fi-bukrs = iv_stdbk.
    COLLECT ls_period_fi INTO lt_period_fi.
  ENDIF.

  "Collect company codes from DFKKOPK, with HKONT
  SELECT DISTINCT bukrs hkont FROM dfkkopk
    INTO CORRESPONDING FIELDS OF TABLE lt_period_co
    WHERE opbel = iv_opbel.

  "Get posting date of document to be reversed
  SELECT SINGLE budat INTO lv_budat_orig
    FROM dfkkko WHERE opbel = iv_opbel.
  ev_stodt = lv_budat_orig.

  "Start testing with the posting date of the document to be reversed
  lv_stodt_fi_test = ev_stodt.
  lv_stodt_co_test = ev_stodt.
  lv_stodt_fi_max  = ev_stodt.
  lv_stodt_co_max  = ev_stodt.

  "Check the posting date in FI on BUKRS level. In case of closed
  "company codes, determne the highest alternative posting date.
  LOOP AT lt_period_fi INTO ls_period_fi.
    CALL FUNCTION 'FKK_BUDAT_CHECK'
      EXPORTING
        i_bukrs       = ls_period_fi-bukrs
        i_budat       = lv_stodt_fi_test
      EXCEPTIONS
        error_message = 1.
    IF sy-subrc NE 0.
      CALL FUNCTION 'FKK_GET_BUDAT_SUBSTITUTE'
        EXPORTING
          i_bukrs       = ls_period_fi-bukrs
          i_budat       = lv_stodt_fi_test
        IMPORTING
          e_budat       = lv_stodt_fi_test
        EXCEPTIONS
          error_message = 1.
      IF sy-subrc EQ 0 AND lv_stodt_fi_test GT lv_stodt_fi_max.
        lv_stodt_fi_max = lv_stodt_fi_test.
      ENDIF.
    ENDIF.
  ENDLOOP.

  "Check the posting date in CO on BUKRS/HKONT level.
  LOOP AT lt_period_co INTO ls_period_co.
    CALL FUNCTION 'FKK_CO_PERIOD_CHECK'
      EXPORTING
        i_bukrs            = ls_period_co-bukrs
        i_budat            = lv_stodt_co_test
        i_hkont            = ls_period_co-hkont
      EXCEPTIONS
        period_blocked     = 1
        no_kokrs_for_bukrs = 2
        no_kokrs_active    = 3
        wrong_input        = 4
        no_cost_element    = 5
        OTHERS             = 6.
    IF sy-subrc EQ 1. "Otherwise not CO relevant
      CALL FUNCTION 'FKK_CO_GET_BUDAT_SUBSTITUTE'
        EXPORTING
          iv_bukrs                  = ls_period_co-bukrs
          iv_budat                  = lv_stodt_co_test
          iv_hkont                  = ls_period_co-hkont
          ix_only_future_dates      = abap_true "reversal posting date must be higher than origina posting date
        IMPORTING
          ev_budat                  = lv_stodt_co_test
        EXCEPTIONS
          wrong_input               = 1
          not_co_relevant           = 2
          no_determination_possible = 3
          OTHERS                    = 4.
      IF sy-subrc EQ 0 AND lv_stodt_co_test GT lv_stodt_co_max.
        lv_stodt_co_max = lv_stodt_co_test.
      ENDIF.
    ENDIF.
  ENDLOOP.

  "Use the hightest alternative posting date considering FI and CO
  ev_stodt = COND #( WHEN lv_stodt_fi_max GT lv_stodt_co_max THEN lv_stodt_fi_max ELSE lv_stodt_co_max ).
  IF ev_stodt EQ lv_budat_orig.
    RETURN. "Original posting date works, further checks not needed
  ENDIF.

  "Check whether the posting date works
  LOOP AT lt_period_fi INTO ls_period_fi.
    CALL FUNCTION 'FKK_BUDAT_CHECK'
      EXPORTING
        i_bukrs       = ls_period_fi-bukrs
        i_budat       = ev_stodt
      EXCEPTIONS
        error_message = 1.
    IF sy-subrc NE 0. "Fallback to today
      ev_stodt = sy-datum.
      RETURN.
    ENDIF.
  ENDLOOP.

  LOOP AT lt_period_co INTO ls_period_co.
    CALL FUNCTION 'FKK_CO_PERIOD_CHECK'
      EXPORTING
        i_bukrs            = ls_period_co-bukrs
        i_budat            = ev_stodt
        i_hkont            = ls_period_co-hkont
      EXCEPTIONS
        period_blocked     = 1
        no_kokrs_for_bukrs = 2
        no_kokrs_active    = 3
        wrong_input        = 4
        no_cost_element    = 5
        OTHERS             = 6.
    IF sy-subrc EQ 1.
      ev_stodt = sy-datum.
      RETURN.
    ENDIF.
  ENDLOOP.

ENDFORM.
