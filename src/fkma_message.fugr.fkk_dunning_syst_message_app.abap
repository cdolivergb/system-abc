FUNCTION FKK_DUNNING_SYST_MESSAGE_APP.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       IMPORTING
*"             VALUE(MSORT) LIKE  FIMSG-MSORT OPTIONAL
*"             VALUE(MSGPR) LIKE  FIMSG-MSGPR OPTIONAL
*"       TABLES
*"              T_FIMSG STRUCTURE  FIMSG
*"----------------------------------------------------------------------

  T_FIMSG-MSORT = MSORT.
  T_FIMSG-MSGID = SY-MSGID.
  T_FIMSG-MSGTY = SY-MSGTY.
  T_FIMSG-MSGNO = SY-MSGNO.
  T_FIMSG-MSGV1 = SY-MSGV1.
  T_FIMSG-MSGV2 = SY-MSGV2.
  T_FIMSG-MSGV3 = SY-MSGV3.
  T_FIMSG-MSGV4 = SY-MSGV4.
  T_FIMSG-MSGPR = MSGPR.
  APPEND T_FIMSG.

ENDFUNCTION.
