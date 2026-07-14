FUNCTION FKK_DUNNING_PARAMETER_SET.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FIKEY) LIKE  DFKKRK-FIKEY OPTIONAL
*"     REFERENCE(I_UPDATE) TYPE  C OPTIONAL
*"     REFERENCE(I_ITCPO) LIKE  ITCPO STRUCTURE  ITCPO OPTIONAL
*"     REFERENCE(I_FKKMAHNV) LIKE  FKKMAHNV STRUCTURE  FKKMAHNV
*"       OPTIONAL
*"     REFERENCE(I_RF_RDI) TYPE  RF_RDI OPTIONAL
*"  TABLES
*"      T_SORTTAB OPTIONAL
*"----------------------------------------------------------------------
  IF T_SORTTAB IS REQUESTED.
    _T_SORTTAB[] = T_SORTTAB[].
  ELSE.
    _FIKEY        = I_FIKEY.
    _UPDATE       = I_UPDATE.
    _ITCPO        = I_ITCPO.
    _FKKMAHNV     = I_FKKMAHNV.
    _RF_RDI       = I_RF_RDI.
  ENDIF.

ENDFUNCTION.
