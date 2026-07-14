FUNCTION FKK_DUNNING_PARAMETER_GET.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  EXPORTING
*"     REFERENCE(E_FIKEY) LIKE  DFKKRK-FIKEY
*"     REFERENCE(E_UPDATE) TYPE  C
*"     REFERENCE(E_ITCPO) LIKE  ITCPO STRUCTURE  ITCPO
*"     REFERENCE(E_FKKMAHNV) LIKE  FKKMAHNV STRUCTURE  FKKMAHNV
*"     REFERENCE(E_RF_RDI) TYPE  RF_RDI
*"  TABLES
*"      T_SORTTAB OPTIONAL
*"----------------------------------------------------------------------

  IF T_SORTTAB IS REQUESTED.
    T_SORTTAB[] = _T_SORTTAB[].
  ENDIF.
  E_FIKEY          = _FIKEY.
  E_UPDATE         = _UPDATE.
  E_ITCPO          = _ITCPO.
  E_FKKMAHNV       = _FKKMAHNV.
  E_RF_RDI         = _RF_RDI.

ENDFUNCTION.
