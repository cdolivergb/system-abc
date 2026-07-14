FUNCTION fkk_sample_9012.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_LAUFD) TYPE  FKKMAKO-LAUFD OPTIONAL
*"     REFERENCE(I_LAUFI) TYPE  FKKMAKO-LAUFI OPTIONAL
*"     REFERENCE(I_STDBK) TYPE  FKKMAKO-STDBK OPTIONAL
*"     REFERENCE(I_CODU) TYPE  XFELD OPTIONAL
*"     REFERENCE(I_RFCDEST) TYPE  RFCDEST OPTIONAL
*"  TABLES
*"      IT_DFKKCFDUNTEL STRUCTURE  DFKKCFDUNTEL OPTIONAL
*"  EXCEPTIONS
*"      NOT_SUCCESSFUL
*"----------------------------------------------------------------------

  IF 0 = 1.
    MESSAGE e320(>3) WITH 'FKK_SAMPLE_9012'  "#EC NOTEXT
                     RAISING not_successful.
  ENDIF.


ENDFUNCTION.
