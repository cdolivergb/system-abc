FUNCTION fkk_dunn_get_due_date.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(X_MAHNV) LIKE  TFK047A-MAHNV OPTIONAL
*"     REFERENCE(X_FRIST) LIKE  TFK047B-FRIST OPTIONAL
*"     REFERENCE(X_AUSDT) LIKE  FKKMA_0300-AUSDT
*"     REFERENCE(IF_TFK047U) TYPE  TFK047U OPTIONAL
*"  EXPORTING
*"     REFERENCE(Y_FRDAT) LIKE  FKKMAGRP-FRDAT
*"  EXCEPTIONS
*"      NO_FAC_ID
*"      NO_FAC_DATE
*"      PARAMETER_ERROR
*"----------------------------------------------------------------------

  DATA:
    h_date LIKE scal-date,
    h_ausdt LIKE scal-date,
    h_date_fac LIKE scal-facdate,
    h_ausdt_fac LIKE scal-facdate,
    l_correct_option LIKE scal-indicator.

  DATA: l_xmfac TYPE xmfac_kk,
        l_mfcid TYPE mfcid_kk,
        l_frist TYPE frist_kk.

  IF  if_tfk047u IS INITIAL                      AND
    ( x_mahnv IS INITIAL OR x_frist IS INITIAL ).
    MESSAGE e017(>3) WITH 'FKK_DUNN_GET_DUE_DATE' '' '' ''
                     RAISING parameter_error.
  ENDIF.

  IF if_tfk047u IS INITIAL.
    PERFORM read_tfk047a USING x_mahnv.
    MOVE tfk047a-xmfac TO l_xmfac.
    MOVE tfk047a-mfcid TO l_mfcid.
    MOVE x_frist       TO l_frist.
  ELSE.
    MOVE if_tfk047u-xmfac TO l_xmfac.
    MOVE if_tfk047u-mfcid TO l_mfcid.
    MOVE if_tfk047u-frist TO l_frist.
  ENDIF.

  IF l_xmfac = 'X'.

    IF l_mfcid IS INITIAL.
      IF if_tfk047u IS INITIAL.
        MESSAGE e262 WITH tfk047a-mahnv RAISING no_fac_id.
      ELSE.
        MESSAGE e015(>w) WITH if_tfk047u-step RAISING no_fac_id.
      ENDIF.
    ENDIF.

    IF l_frist IS INITIAL.        " note 2394982
      l_correct_option = '+'.
    ELSE.
      l_correct_option = '-'.
    ENDIF.

    IF h_ausdt_fac IS INITIAL.
      h_ausdt = x_ausdt.
      CALL FUNCTION 'DATE_CONVERT_TO_FACTORYDATE'
        EXPORTING
          correct_option      = l_correct_option
          date                = h_ausdt
          factory_calendar_id = l_mfcid
        IMPORTING
          factorydate         = h_ausdt_fac
        EXCEPTIONS
          OTHERS              = 1.
      IF sy-subrc NE 0.
        MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno
                WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
                RAISING no_fac_date.
      ENDIF.
    ENDIF.
    h_date_fac = h_ausdt_fac + l_frist.

    CALL FUNCTION 'FACTORYDATE_CONVERT_TO_DATE'
      EXPORTING
        factorydate         = h_date_fac
        factory_calendar_id = l_mfcid
      IMPORTING
        date                = h_date
      EXCEPTIONS
        OTHERS              = 1.
    IF sy-subrc NE 0.
      MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
              RAISING no_fac_date.
    ENDIF.
  ELSE.
    h_date = x_ausdt + l_frist.                            "note 144577
*   h_date = h_ausdt + l_frist.    "note 144577
    IF NOT l_mfcid IS INITIAL.
      CALL FUNCTION 'DATE_CONVERT_TO_FACTORYDATE'
        EXPORTING
          correct_option      = '+'
          date                = h_date
          factory_calendar_id = l_mfcid
        IMPORTING
          date                = h_date
        EXCEPTIONS
          OTHERS              = 1.
      IF sy-subrc NE 0.
        MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno
                WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
                RAISING no_fac_date.
      ENDIF.
    ENDIF.
  ENDIF.
  y_frdat = h_date.

ENDFUNCTION.
