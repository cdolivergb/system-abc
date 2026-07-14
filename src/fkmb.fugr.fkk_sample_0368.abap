FUNCTION FKK_SAMPLE_0368.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_FKKVKP) TYPE  FKKVKP
*"     VALUE(I_GPART_PAYER) TYPE  ABWRE_KK
*"     VALUE(I_VTREF) TYPE  VTREF_KK OPTIONAL
*"     VALUE(I_EZAWE) TYPE  EZAWE_KK
*"     VALUE(I_EBVTY) TYPE  EBVTY_KK
*"     VALUE(I_AUSDT) TYPE  AUSDT_KK
*"     VALUE(I_EMMND) TYPE  EMMND_KK OPTIONAL
*"  EXPORTING
*"     REFERENCE(E_CHECK_UNSUCCESSFUL) TYPE  XFELD
*"----------------------------------------------------------------------

  CALL FUNCTION 'FKK_CHECK_SEPA_MANDATE'
    EXPORTING
      I_BUKRS                 =  i_fkkvkp-stdbk
      I_GPART                 =  i_fkkvkp-gpart
      I_GPART_PAYER           =  i_gpart_payer
      I_VKONT                 =  i_fkkvkp-vkont
      I_VTREF                 =  i_vtref
      I_EZAVE                 =  i_ezawe
      I_EBVTY                 =  i_ebvty
      I_AUSDT                 =  i_ausdt
      I_EMMND                 =  i_emmnd                   "Note 1979354
    IMPORTING
      CHECK_UNSUCCESSFUL      =  e_check_unsuccessful
    EXCEPTIONS
      SEPA_NOT_ACTIVE         = 1
      INVALID_PAYMENT_METHOD  = 2
      MISSING_IBAN            = 3
      MISSING_SWIFT           = 4
      BANK_NOT_FOUND          = 5
      NOT_VALID               = 6
      ERROR_MESSAGE           = 7.

  IF SY-SUBRC NE 0.
*   Avoid error message in job log - no error message      "Note 2416180
  ENDIF.

ENDFUNCTION.
