FUNCTION FKK_DUNNING_RUN_FIKEY_GEN.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       IMPORTING
*"             VALUE(I_LAUFD) LIKE  FKKMAKO-LAUFD
*"             VALUE(I_LAUFI) LIKE  FKKMAKO-LAUFI
*"       EXPORTING
*"             VALUE(E_FIKPY) LIKE  FKKPY_PARA-FIKPY
*"----------------------------------------------------------------------

  DATA L_DATE LIKE SY-DATUM.
  DATA H_NUM03(3)     TYPE N.

  L_DATE       = I_LAUFD.
  L_DATE+4(4)  = '0101'.
  H_NUM03      = I_LAUFD - L_DATE + 1.

  E_FIKPY+0(2) = I_LAUFD+2(2).
  E_FIKPY+2(3) = H_NUM03.
  E_FIKPY+5(5) = I_LAUFI.

ENDFUNCTION.
