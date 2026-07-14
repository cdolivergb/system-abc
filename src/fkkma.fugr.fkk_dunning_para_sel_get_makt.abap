FUNCTION FKK_DUNNING_PARA_SEL_GET_MAKT.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_LAUFD) LIKE  FKKCOCC-LAUFD
*"     REFERENCE(I_LAUFI) LIKE  FKKCOCC-LAUFI
*"----------------------------------------------------------------------

LAUFKEY-LAUFD = I_LAUFD.
LAUFKEY-LAUFI = I_LAUFI.

CLEAR T_FAEDN.
REFRESH T_FAEDN.

IMPORT T_FAEDN FROM DATABASE RFDT(VV) ID LAUFKEY.

ENDFUNCTION.
