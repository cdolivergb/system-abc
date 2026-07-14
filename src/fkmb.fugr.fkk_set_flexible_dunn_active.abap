FUNCTION fkk_set_flexible_dunn_active.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_ACTIVE) TYPE  BOOLE_D DEFAULT ABAP_TRUE
*"----------------------------------------------------------------------

  MOVE i_active TO g_flex_dunn_active.

ENDFUNCTION.
