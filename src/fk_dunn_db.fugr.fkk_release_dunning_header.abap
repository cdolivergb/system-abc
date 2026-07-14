FUNCTION fkk_release_dunning_header.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_LAUFD) TYPE  LAUFD_KK
*"     REFERENCE(I_LAUFI) TYPE  LAUFI_KK
*"     REFERENCE(I_GPART) TYPE  GPART_KK
*"     REFERENCE(I_VKONT) TYPE  VKONT_KK
*"     REFERENCE(I_MAZAE) TYPE  MAZAE_KK
*"     REFERENCE(I_RELGROUP) TYPE  RELGROUP_CM_KK OPTIONAL
*"     REFERENCE(I_XRELEASE) TYPE  BOOLEAN OPTIONAL
*"  EXCEPTIONS
*"      NOT_FOUND
*"      LOCKED
*"      PARAMETER_ERROR
*"----------------------------------------------------------------------

  DATA: l_not_found TYPE boolean.



  IF NOT i_relgroup IS INITIAL AND
     NOT i_xrelease IS INITIAL.
    RAISE parameter_error.
  ENDIF.


  CALL FUNCTION 'ENQUEUE_EFKKMAKO2'
    EXPORTING
      mode_fkkmako   = 'E'
      mandt          = sy-mandt
      laufd          = i_laufd
      laufi          = i_laufi
      gpart          = i_gpart
      vkont          = i_vkont
      mazae          = i_mazae
    EXCEPTIONS
      foreign_lock   = 1
      system_failure = 2
      OTHERS         = 3.
  IF sy-subrc <> 0.
    MESSAGE e293(>3) RAISING locked.
  ELSE.

    IF NOT i_xrelease IS INITIAL.
*     Release header. Clear RELEA in database
      UPDATE fkkmako SET relea = space
                     WHERE laufd = i_laufd AND laufi = i_laufi AND
                           gpart = i_gpart AND vkont = i_vkont AND
                           mazae = i_mazae.
    ELSE.
*     Set release group in database
      UPDATE fkkmako SET relgroup = i_relgroup
                     WHERE laufd = i_laufd AND laufi = i_laufi AND
                           gpart = i_gpart AND vkont = i_vkont AND
                           mazae = i_mazae.
    ENDIF.

    IF NOT sy-subrc IS INITIAL.
      MOVE 'X' TO l_not_found.
    ENDIF.
  ENDIF.

  IF NOT l_not_found IS INITIAL.
    CALL FUNCTION 'DEQUEUE_EFKKMAKO2'
      EXPORTING
        mode_fkkmako = 'E'
        mandt        = sy-mandt
        laufd        = i_laufd
        laufi        = i_laufi
        gpart        = i_gpart
        vkont        = i_vkont
        mazae        = i_mazae
      EXCEPTIONS
        OTHERS       = 0.

    RAISE not_found.

  ELSE.
    COMMIT WORK.

    CALL FUNCTION 'DEQUEUE_EFKKMAKO2'
      EXPORTING
        mode_fkkmako = 'E'
        mandt        = sy-mandt
        laufd        = i_laufd
        laufi        = i_laufi
        gpart        = i_gpart
        vkont        = i_vkont
        mazae        = i_mazae
      EXCEPTIONS
        OTHERS       = 0.
  ENDIF.

ENDFUNCTION.
