FUNCTION FKK_DUNNING_PARA_SEL_SET_MAKT.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_LAUFD) LIKE  FKKCOCC-LAUFD
*"     REFERENCE(I_LAUFI) LIKE  FKKCOCC-LAUFI
*"----------------------------------------------------------------------

LAUFKEY-LAUFD = I_LAUFD.
LAUFKEY-LAUFI = I_LAUFI.

EXPORT T_FAEDN TO DATABASE RFDT(VV) ID LAUFKEY.

ENDFUNCTION.
