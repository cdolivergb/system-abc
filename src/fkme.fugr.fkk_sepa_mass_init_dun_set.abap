FUNCTION FKK_SEPA_MASS_INIT_DUN_SET.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_OBJECT) TYPE  OBJECT_KK
*"     REFERENCE(T_GPART) TYPE  IGPART_T
*"----------------------------------------------------------------------

  IF i_object EQ 'GPART'.
    g_mass_sepa = 'X'.
  ENDIF.

  g_gpart[]   = T_GPART[].


ENDFUNCTION.
