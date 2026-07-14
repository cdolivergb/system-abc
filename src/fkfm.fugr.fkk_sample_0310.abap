FUNCTION fkk_sample_0310.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FIKEY) LIKE  DFKKRK-FIKEY
*"     REFERENCE(I_UPDATE) TYPE  C DEFAULT SPACE
*"     REFERENCE(I_ITCPO) LIKE  ITCPO STRUCTURE  ITCPO OPTIONAL
*"     REFERENCE(I_FKKMAHNV) LIKE  FKKMAHNV STRUCTURE  FKKMAHNV
*"  TABLES
*"      T_SORTTAB
*"      T_FIMSG STRUCTURE  FIMSG
*"----------------------------------------------------------------------

  _laufd  = i_fkkmahnv-laufd.
  _laufi  = i_fkkmahnv-laufi.
  _fikey  = i_fikey.
  _update = i_update.
  _itcpo  = i_itcpo.
  _fkkmahnv = i_fkkmahnv.
  _applk = i_fkkmahnv-applk.

ENDFUNCTION.
