FUNCTION fkk_sample_0313.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(IT_FKKMAVS) TYPE  FKKMAVS_T
*"  EXPORTING
*"     REFERENCE(E_HWAER) TYPE  HWAER_KK
*"----------------------------------------------------------------------
  DATA: wa_fkkmavs TYPE fkkmavs.

* Currency from first open item of the group
  LOOP AT it_fkkmavs INTO wa_fkkmavs WHERE xinfo EQ space AND
                                           pdunn EQ 'X'.
    MOVE wa_fkkmavs-hwaer TO e_hwaer.
    EXIT.
  ENDLOOP.

ENDFUNCTION.
