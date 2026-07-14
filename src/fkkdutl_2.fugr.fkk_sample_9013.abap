FUNCTION fkk_sample_9013.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_RFCDEST) TYPE  RFCDEST OPTIONAL
*"  EXCEPTIONS
*"      NOT_SUCCESSFUL
*"----------------------------------------------------------------------

  IF 0 = 1.
    MESSAGE e320(>3) WITH 'FKK_SAMPLE_9013'   "#EC NOTEXT
                     RAISING not_successful.
  ENDIF.


ENDFUNCTION.
