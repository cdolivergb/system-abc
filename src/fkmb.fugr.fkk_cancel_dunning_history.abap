FUNCTION FKK_CANCEL_DUNNING_HISTORY.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(X_APPLK) LIKE  FKKMAVS-APPLK
*"     REFERENCE(X_LAUFD) LIKE  FKKMAKO-LAUFD
*"     REFERENCE(X_GPART) LIKE  FKKMAKO-GPART
*"     REFERENCE(X_VKONT) LIKE  FKKMAKO-VKONT
*"     REFERENCE(X_MAZAE) LIKE  FKKMAKO-MAZAE
*"  EXCEPTIONS
*"      NOT_FOUND
*"----------------------------------------------------------------------
DATA T_FKKMAKO LIKE STANDARD TABLE OF FKKMAKO.        "Note 1720647
DATA: l_flg_bw_fkkmako TYPE xfeld,
      l_flg_bw_fkkmaze TYPE xfeld,
      l_flg_bw_error   TYPE xfeld,
      lt_bw_message    TYPE fkk_t_msg_text.           "Note 1720647

  call function 'FKK_DB_FKKMAKO_SINGLE'
       exporting
            x_laufd   = x_laufd
            x_laufi   = space
            x_gpart   = x_gpart
            x_vkont   = x_vkont
            x_mazae   = x_mazae
       importing
            y_fkkmako = fkkmako
       exceptions
            not_found = 1.
  if sy-subrc ne 0.
    raise not_found.
  endif.
  FKKMAKO-XMSTO = 'X'.
  UPDATE FKKMAKO.
  IF SY-SUBRC NE 0.
    RAISE NOT_FOUND.
  ENDIF.

* Write into BW delta queue - note 1720647
  CALL FUNCTION 'FKK_BWDUN_ACTIVE_CHECK'           "Note 1720647
    CHANGING
      EV_MAKO_ACTIVE     =  l_flg_bw_fkkmako
      EV_MAZE_ACTIVE     =  l_flg_bw_fkkmaze.

* Write dunning headers into BW queue
  IF NOT l_flg_bw_fkkmako IS INITIAL.
    APPEND FKKMAKO TO T_FKKMAKO.
    CALL FUNCTION 'FKK_BWDUN_DELTA_QUEUE_UPDATE'
      EXPORTING
        IV_XCOMMIT      =  SPACE
        IV_XLAST        =  'X'
        IT_FKKMAKO      =  T_FKKMAKO
      IMPORTING
        EV_ERROR        =  l_flg_bw_error
        ET_MESSAGE      =  lt_bw_message.
  ENDIF.                                           "Note 1720647

  CALL FUNCTION 'FKK_CANCEL_CREDIT_RATING_ENTRY'
       EXPORTING
            I_APPLK   = X_APPLK
            I_FKKMAKO = FKKMAKO
       EXCEPTIONS
            OTHERS = 0.
* Sy-subrc wird hier nicht abgefragt, weil es ja vorkommen kann,
* daß ein Bonitätseintrag schon reorganisiert ist, wenn eine Mahnung
* storniert wird.
  UPDATE FKKMAZE SET XMSTO = 'X'
    WHERE LAUFD = X_LAUFD
      AND LAUFI = SPACE
      AND GPART = X_GPART
      AND VKONT = X_VKONT    "Vertragskonto mit angeben, da es eindeutig
      AND MAZAE = X_MAZAE.   "sein muß
  IF SY-SUBRC NE 0.
    RAISE NOT_FOUND.
  ENDIF.

* Notice to the note 1720647:
* Write dunning positions into BW queue not necessary
* XMSTO does not exist in FKKMAZEBW_DELTA
* Same as FKK_EDIT_DUNNING_HISTORY_HEAD

ENDFUNCTION.
