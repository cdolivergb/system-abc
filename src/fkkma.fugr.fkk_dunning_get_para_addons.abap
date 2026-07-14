FUNCTION FKK_DUNNING_GET_PARA_ADDONS.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_AKTYP) TYPE  AKTYP_KK
*"     REFERENCE(I_LAUFD) TYPE  LAUFD_KK
*"     REFERENCE(I_LAUFI) TYPE  LAUFI_KK
*"  EXPORTING
*"     REFERENCE(E_ADDONS) TYPE  FKK_MAD_MAHN
*"     REFERENCE(E_RUNKEY) TYPE  FKK_MAD_RUNKEY
*"  EXCEPTIONS
*"      NOT_FOUND
*"----------------------------------------------------------------------

  DATA: h_runkey TYPE fkk_mad_runkey.
  DATA: h_fkk_mad_mahn TYPE fkk_mad_mahn.

* construct runkey.
  CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
       EXPORTING
            i_aktyp  = i_aktyp
            i_laufd  = i_laufd
            i_laufi  = i_laufi
       IMPORTING
            e_runkey = e_runkey.

* Pick up add-on parameters
  IMPORT addons TO e_addons FROM DATABASE rfdt(kk) ID e_runkey.  "#EC ENHOK
* "#EC ENHOK because function module is mainly used in events of mass activities
* (FKK_MAHN_ADJUST_PARAMETERS already executed, parameters saved with new structure).
* Exception: function module is also used in dunning history, but only for default values
* of the report. This should not cause problems.

  IF sy-subrc <> 0.
    raise not_found.
  ENDIF.




ENDFUNCTION.
