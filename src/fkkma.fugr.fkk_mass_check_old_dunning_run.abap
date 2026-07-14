FUNCTION FKK_MASS_CHECK_OLD_DUNNING_RUN.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_LAUFD) TYPE  LAUFD_KK
*"     REFERENCE(I_LAUFI) TYPE  LAUFI_KK
*"     REFERENCE(I_AKTYP) TYPE  AKTYP_KK OPTIONAL
*"  EXCEPTIONS
*"      NOT_ALLOWED
*"----------------------------------------------------------------------

  SELECT SINGLE * FROM FKKMAHNV WHERE LAUFD = I_LAUFD
                                AND   LAUFI = I_LAUFI.

  if sy-subrc = 0.
    message e327(>3) with i_laufd i_laufi
      raising not_allowed.
  endif.

  check i_aktyp = g_aktyp_dun_proposal_fica.
  DATA: RUNKEY TYPE FKK_MAD_RUNKEY.
  CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
       EXPORTING
            I_AKTYP  = g_aktyp_dun_activity_fica
             I_LAUFD  = I_LAUFD
                  I_LAUFI  = I_LAUFI
             IMPORTING
                  E_RUNKEY = RUNKEY.


        SELECT SINGLE   * FROM  RFDT
               WHERE  RELID  = 'KK'
               AND    SRTFD  = RUNKEY.
if sy-subrc = 0.
*  message E328(>3) with i_laufd i_laufi
*      raising not_allowed.
endif.



ENDFUNCTION.
