FUNCTION fkk_display_dunhist_xmsto.
*"----------------------------------------------------------------------
*"*"Globale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_BASICS) TYPE  FKK_MAD_BASICS
*"----------------------------------------------------------------------

  CALL FUNCTION 'FKK_DISPLAY_DUNHIST'
    EXPORTING
      i_basics = i_basics.

ENDFUNCTION.
