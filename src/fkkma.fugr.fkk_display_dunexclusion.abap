FUNCTION FKK_DISPLAY_DUNEXCLUSION.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_BASICS) TYPE  FKK_MAD_BASICS
*"----------------------------------------------------------------------

  DATA:
    h_laufi TYPE fkk_mad_basics-runkey-laufi,
    h_laufd TYPE fkk_mad_basics-runkey-laufd,
    h_addons TYPE fkk_mad_mahn.

  h_laufi = i_basics-runkey-laufi.
  h_laufd = i_basics-runkey-laufd.

  SUBMIT rfkkmaex
        WITH laufi = h_laufi
        WITH laufd = h_laufd
        VIA SELECTION-SCREEN
        AND RETURN.

ENDFUNCTION.
