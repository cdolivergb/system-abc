FUNCTION FKK_SET_DUNNING_PRINT_DATA.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(X_APPLK) LIKE  FKKOP-APPLK
*"     REFERENCE(X_LAUFD) LIKE  FKKMAKO-LAUFD
*"     REFERENCE(X_MDRKD) LIKE  FKKMAKO-MDRKD
*"     REFERENCE(X_GPART) LIKE  FKKMAKO-GPART
*"     REFERENCE(X_VKONT) LIKE  FKKMAKO-VKONT
*"     REFERENCE(X_MAZAE) LIKE  FKKMAKO-MAZAE
*"  EXCEPTIONS
*"      NOT_FOUND
*"----------------------------------------------------------------------

DATA T_FKKMAZE LIKE STANDARD TABLE OF FKKMAZE.        "Note 1720647
DATA H_FKKMAKO LIKE FKKMAKO.
DATA T_FKKMAKO LIKE STANDARD TABLE OF FKKMAKO.        "Note 1720647
DATA: l_flg_bw_fkkmako TYPE xfeld,
      l_flg_bw_fkkmaze TYPE xfeld,
      l_flg_bw_error   TYPE xfeld,
      lt_bw_message    TYPE fkk_t_msg_text.           "Note 1720647

  CALL FUNCTION 'FKK_DB_FKKMAKO_SINGLE'
       EXPORTING
            X_LAUFD   = X_LAUFD
            X_LAUFI   = SPACE
            X_GPART   = X_GPART
            X_VKONT   = X_VKONT
            X_MAZAE   = X_MAZAE
       IMPORTING
            Y_FKKMAKO = H_FKKMAKO
       EXCEPTIONS
            NOT_FOUND = 1.
  IF SY-SUBRC NE 0.
    RAISE NOT_FOUND.
  ENDIF.

* fkkmako-mdrkd = x_mdrkd.
  UPDATE FKKMAKO SET MDRKD = X_MDRKD
    WHERE LAUFD = H_FKKMAKO-LAUFD
      AND LAUFI = H_FKKMAKO-LAUFI
      AND GPART = H_FKKMAKO-GPART
      AND VKONT = H_FKKMAKO-VKONT
      AND MAZAE = H_FKKMAKO-MAZAE.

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
    H_FKKMAKO-MDRKD = X_MDRKD.
    APPEND H_FKKMAKO TO T_FKKMAKO.
    CALL FUNCTION 'FKK_BWDUN_DELTA_QUEUE_UPDATE'
      EXPORTING
        IV_XCOMMIT      =  SPACE
        IV_XLAST        =  'X'
        IT_FKKMAKO      =  T_FKKMAKO
      IMPORTING
        EV_ERROR        =  l_flg_bw_error
        ET_MESSAGE      =  lt_bw_message.
  ENDIF.                                            "Note 1720647

* Bonitätseintrag schreiben, wenn Mahnung gedruckt wird.
  CALL FUNCTION 'FKK_WRITE_CREDIT_RATING_ENTRY'
       EXPORTING
            I_APPLK   = X_APPLK
            I_FKKMAKO = H_FKKMAKO.
* KPI Trigger für Credit Management fortschreiben
  CALL METHOD cl_fkk_cr_kpi_trigger=>write_trigger
    EXPORTING
      iv_gpart = H_FKKMAKO-gpart.

* Posten markieren

  CALL FUNCTION 'FKK_DB_FKKMAZE_FORALL_FKKMAKO'
       EXPORTING
            X_LAUFD    = H_FKKMAKO-LAUFD
            X_LAUFI    = H_FKKMAKO-LAUFI
            X_GPART    = H_FKKMAKO-GPART
            X_VKONT    = H_FKKMAKO-VKONT
            X_MAZAE    = H_FKKMAKO-MAZAE
       TABLES
            YT_FKKMAZE = T_FKKMAZE
       EXCEPTIONS
            NOT_FOUND  = 1
            OTHERS     = 2.

  CHECK SY-SUBRC = 0.

  CALL FUNCTION 'FKK_SET_OPSTA_FROM_FKKMAZE'
       TABLES
            XT_FKKMAZE = T_FKKMAZE.

* Write dunning positions into BW queue   -       Note 1720647
* Fkkmaze-mdrkd - SPACE - not in the extraction structure
  IF NOT l_flg_bw_fkkmaze IS INITIAL.
    CALL FUNCTION 'FKK_BWDUN_DELTA_QUEUE_UPDATE'
      EXPORTING
        IV_XCOMMIT      =  SPACE
        IV_XLAST        =  'X'
        IT_FKKMAZE      =  T_FKKMAZE
      IMPORTING
        EV_ERROR        =  l_flg_bw_error
        ET_MESSAGE      =  lt_bw_message.
  ENDIF.                                          "Note 1720647

ENDFUNCTION.
