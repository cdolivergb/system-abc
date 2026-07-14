FUNCTION fkk_dunn_get_frequency.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(X_MAHNV) LIKE  TFK047A-MAHNV
*"     REFERENCE(X_MAHND) LIKE  FKKMAVS-MAHND
*"     REFERENCE(X_AUSDT) LIKE  FKKMA_0300-AUSDT
*"     REFERENCE(X_RHYTH) LIKE  TFK047B-RHYTH
*"  EXPORTING
*"     REFERENCE(E_RHYTHM_REACHED) TYPE  BOOLE-BOOLE
*"  EXCEPTIONS
*"      NO_FAC_ID
*"      NO_FAC_DATE
*"----------------------------------------------------------------------

  DATA: h_date LIKE scal-date,
        l_days TYPE i.


  IF x_mahnd IS INITIAL.
    MOVE 'X' TO e_rhythm_reached.
    EXIT.
  ENDIF.

  h_date = x_mahnd.
  l_days = x_rhyth.

  PERFORM read_tfk047a USING x_mahnv.

  IF tfk047a-xmfac = 'X' AND NOT l_days IS INITIAL.
    IF tfk047a-mfcid IS INITIAL.
      MESSAGE e262(>3) WITH tfk047a-mahnv RAISING no_fac_id.
    ENDIF.
    CALL FUNCTION 'FKK_ADD_WORKINGDAY'
      EXPORTING
        i_date      = h_date
        i_days      = l_days
        i_calendar1 = tfk047a-mfcid
      IMPORTING
        e_date      = h_date.
  ELSE.
    ADD l_days TO h_date.
  ENDIF.

  IF h_date > x_ausdt.
    CLEAR e_rhythm_reached.
  ELSE.
    MOVE: 'X' TO e_rhythm_reached.
  ENDIF.

ENDFUNCTION.
