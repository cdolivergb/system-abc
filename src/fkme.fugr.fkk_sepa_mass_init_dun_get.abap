FUNCTION FKK_SEPA_MASS_INIT_DUN_GET.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  EXPORTING
*"     REFERENCE(I_MASS_SEPA) TYPE  XFELD
*"     REFERENCE(T_GPART) TYPE  IGPART_T
*"----------------------------------------------------------------------

  I_MASS_SEPA = g_mass_sepa.
  T_GPART     = g_gpart.

ENDFUNCTION.
