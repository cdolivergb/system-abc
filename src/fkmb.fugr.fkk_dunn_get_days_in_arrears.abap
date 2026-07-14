FUNCTION fkk_dunn_get_days_in_arrears.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(X_MAHNV) LIKE  TFK047A-MAHNV
*"     REFERENCE(X_FAEDN) LIKE  FKKMAVS-FAEDN
*"     REFERENCE(X_STUDN) LIKE  FKKMAVS-STUDT
*"     REFERENCE(X_AUSDT) LIKE  FKKMA_0300-AUSDT
*"  EXPORTING
*"     REFERENCE(Y_VERTG) TYPE  P
*"  EXCEPTIONS
*"      NO_FAC_ID
*"      NO_FAC_DATE
*"      NO_DUNN_PROC
*"----------------------------------------------------------------------

  DATA:
    h_date LIKE scal-date,
    h_ausdt LIKE scal-date,
    h_date_fac LIKE scal-facdate,
    h_ausdt_fac LIKE scal-facdate.

  IF x_studn > x_faedn.
    h_date = x_studn.
  ELSE.
    h_date = x_faedn.
  ENDIF.
  IF h_date > x_ausdt.
    y_vertg = -1.
    EXIT.
  ENDIF.
  PERFORM read_tfk047a USING x_mahnv.
  IF sy-subrc NE 0.
    MESSAGE e263 WITH x_mahnv RAISING no_dunn_proc.
  ENDIF.
  IF tfk047a-xmfac = 'X'.
    IF tfk047a-mfcid IS INITIAL.
      MESSAGE e262 WITH tfk047a-mahnv RAISING no_fac_id.
    ENDIF.
    IF h_ausdt_fac IS INITIAL.
      h_ausdt = x_ausdt.
      CALL FUNCTION 'DATE_CONVERT_TO_FACTORYDATE'
           EXPORTING
                correct_option      = '-'
                date                = h_ausdt
                factory_calendar_id = tfk047a-mfcid
           IMPORTING
                factorydate         = h_ausdt_fac
           EXCEPTIONS
                calendar_buffer_not_loadable = 01
                correct_option_invalid       = 02
                date_after_range             = 03
                date_before_range            = 04
                date_invalid                 = 05
                factory_calendar_not_found   = 06.
      CASE sy-subrc.
        WHEN 0.
        WHEN 3.
          MESSAGE e353(fk) WITH h_ausdt tfk047a-mfcid
                  RAISING no_fac_date.                 "#EC *
*  Datum & liegt außerhalb des Gültigkeitszeitraums des Fabrikkalender &
        WHEN 4.
          MESSAGE e353(fk) WITH h_ausdt tfk047a-mfcid
                  RAISING no_fac_date.                 "#EC *
* Datum & liegt außerhalb des Gültigkeitszeitraums des Fabrikkalender &
        WHEN 5.
          MESSAGE e650(fk) RAISING no_fac_date.
* Bitte gültiges internes Datum angeben (JJJJMMTT)
        WHEN OTHERS.
          MESSAGE e350(fk) WITH tfk047a-mfcid
                       RAISING NO_FAC_ID.
* Fabrikkalender & ist nicht vorhanden
      ENDCASE.
    ENDIF.

    CALL FUNCTION 'DATE_CONVERT_TO_FACTORYDATE'
         EXPORTING
              correct_option      = '+'
              date                = h_date
              factory_calendar_id = tfk047a-mfcid
         IMPORTING
              factorydate         = h_date_fac
         EXCEPTIONS
              calendar_buffer_not_loadable = 01
              correct_option_invalid       = 02
              date_after_range             = 03
              date_before_range            = 04
              date_invalid                 = 05
              factory_calendar_not_found   = 06.
    CASE sy-subrc.
      WHEN 0.
      WHEN 3.
        MESSAGE e353(fk) WITH h_date tfk047a-mfcid
                RAISING no_fac_date.                    "#EC *
*  Datum & liegt außerhalb des Gültigkeitszeitraums des Fabrikkalender &
      WHEN 4.
        MESSAGE e353(fk) WITH h_date tfk047a-mfcid
                RAISING no_fac_date.                    "#EC *
* Datum & liegt außerhalb des Gültigkeitszeitraums des Fabrikkalender &
      WHEN 5.
        MESSAGE e650(fk) RAISING no_fac_date.
* Bitte gültiges internes Datum angeben (JJJJMMTT)
      WHEN OTHERS.
        MESSAGE e350(fk) WITH tfk047a-mfcid
                     RAISING NO_FAC_ID.
* Fabrikkalender & ist nicht vorhanden
    ENDCASE.

    y_vertg = h_ausdt_fac - h_date_fac.
  ELSE.
    y_vertg = x_ausdt - h_date.
  ENDIF.

ENDFUNCTION.
