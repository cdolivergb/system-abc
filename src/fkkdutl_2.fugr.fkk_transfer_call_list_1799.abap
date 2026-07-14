FUNCTION fkk_transfer_call_list_1799.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       IMPORTING
*"             VALUE(I_FKKCOCC) LIKE  FKKCOCC STRUCTURE  FKKCOCC
*"             VALUE(I_FKK_PROT) LIKE  FKKPROT STRUCTURE  FKKPROT
*"             VALUE(I_BASICS) TYPE  FKK_MAD_BASICS OPTIONAL
*"       TABLES
*"              T_FIMSG STRUCTURE  FIMSG
*"              T_FKKCOINFO STRUCTURE  FKKCOINFO
*"              T_PROT_GPART STRUCTURE  FKKR_GPART OPTIONAL
*"              T_PROT_VKONT STRUCTURE  FKKR_VKONT OPTIONAL
*"----------------------------------------------------------------------

* Only for dunning activity run and correspondence dunning run!
  CHECK i_basics-runkey-aktyp = 'MAKT' OR
        i_basics-runkey-aktyp = 'CODU'.

  CALL FUNCTION 'FKK_TRANSFER_CALL_LIST'
    EXPORTING
      i_basics = i_basics.

ENDFUNCTION.
