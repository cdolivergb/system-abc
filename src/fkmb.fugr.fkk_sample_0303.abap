FUNCTION fkk_sample_0303.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(PARA_0300) LIKE  FKKMA_0300 STRUCTURE  FKKMA_0300
*"     REFERENCE(I_FKKVKP) LIKE  FKKVKP STRUCTURE  FKKVKP
*"  CHANGING
*"     VALUE(C_FKKMAVS) LIKE  FKKMAVS STRUCTURE  FKKMAVS
*"  EXCEPTIONS
*"      WRITE_LOG
*"      NO_LOG
*"----------------------------------------------------------------------

  DATA: ls_vt_i             TYPE dfkk_vt_i,
        lx_flex_dunn_active TYPE xfeld.
  DATA: lt_vtkey_tab        TYPE FKK_VT_I_KEY_TAB,
        ls_vtkey            TYPE FKK_VT_I_KEY.
  DATA: lt_result           TYPE FKK_VT_I_VALID_TAB,
        ls_result           TYPE FKK_VT_I_VALID.
  DATA: lv_subap            TYPE subap_kk,
        ls_fkkmaex          TYPE fkkmaex,
        lt_fkkmavs          TYPE fkkmavs_t.

* Ignore collection management
  CALL FUNCTION 'FKK_GET_FLEXIBLE_DUNN_ACTIVE'
    IMPORTING
      e_flex_dunn_active = lx_flex_dunn_active.
  CHECK lx_flex_dunn_active IS INITIAL.

* get the relevant subap for provider contract
  CALL FUNCTION 'FKK_VT_GET_SUBAP_OF_PROV_CONTR'
    IMPORTING
      EV_SUBAP                           = lv_subap
    EXCEPTIONS
      PROVIDER_CONTRACT_NOT_ACTIVE       = 1
      SUBAP_NOT_ACTIVE                   = 2
      OTHERS                             = 3.
  CHECK sy-subrc = 0.

* Only proceed if we are dealing with the provider contract
  CHECK c_fkkmavs-vtref IS NOT INITIAL AND c_fkkmavs-vtpos IS NOT INITIAL AND c_fkkmavs-subap = lv_subap.

* Check dunning procedure and dunning locks on provider contract
  ls_vtkey-vtkey = c_fkkmavs-vtref.
  ls_vtkey-vtpos = c_fkkmavs-vtpos.
  APPEND ls_vtkey TO lt_vtkey_tab.

  CALL FUNCTION 'FKK_VT_GET_VALID_VTPOS'
    EXPORTING
      IT_VT_I_KEY              = lt_vtkey_tab
*     IV_VALID_TIMESTAMP       =
      IV_LOCK_CHECK_DATE       = para_0300-ausdt
      IX_DUNN                  = 'X'
    IMPORTING
      ET_VT_I_RESULT           = lt_result.

  READ TABLE lt_result INDEX 1 INTO ls_result.

  IF sy-subrc = 0.
    IF ls_result-poken IS INITIAL.
      CHECK ls_result-dunn_par_active = 'X'.
      IF c_fkkmavs-mahnv IS INITIAL.      "dunning procedure on provider contract
        c_fkkmavs-mahnv = ls_result-mahnv.
        IF c_fkkmavs-mahnv IS INITIAL.
          MOVE-CORRESPONDING para_0300 TO ls_fkkmaex.
          ls_fkkmaex-poken = '052'.
          APPEND c_fkkmavs TO lt_fkkmavs.
          CALL FUNCTION 'FKK_SET_DUNNING_EXCLUSION'
            EXPORTING
              i_fkkmaex   = ls_fkkmaex
              it_fkkmavs  = lt_fkkmavs.
          message s691(>1) with c_fkkmavs-vtref c_fkkmavs-gpart RAISING write_log.
        ENDIF.
      ENDIF.
      IF ls_result-lockr_dunn IS NOT INITIAL. "dunning lock on provider contract
        c_fkkmavs-mansp = ls_result-lockr_dunn.
        MOVE-CORRESPONDING para_0300 TO ls_fkkmaex.
        ls_fkkmaex-poken = '051'.
        APPEND c_fkkmavs TO lt_fkkmavs.
        CALL FUNCTION 'FKK_SET_DUNNING_EXCLUSION'
          EXPORTING
            i_fkkmaex   = ls_fkkmaex
            it_fkkmavs  = lt_fkkmavs.
        message s690(>1) with c_fkkmavs-vtref c_fkkmavs-gpart c_fkkmavs-mansp RAISING write_log.
      ENDIF.
    ELSE.
      MOVE-CORRESPONDING para_0300 TO ls_fkkmaex.
      ls_fkkmaex-poken = ls_result-poken. "049 or 050 and message e143(fkkvt_invalid) or e141(fkkvt_invalid)
      APPEND c_fkkmavs TO lt_fkkmavs.
      CALL FUNCTION 'FKK_SET_DUNNING_EXCLUSION'
        EXPORTING
          i_fkkmaex   = ls_fkkmaex
          it_fkkmavs  = lt_fkkmavs.
*      sy-msgty = 'E'.
      RAISE write_log.
    ENDIF.
  ELSE.
    message e308(>4) with 'FKK_SAMPLE_0303' c_fkkmavs-vtref RAISING write_log.
  ENDIF.

* Where-used for the exceptions
  IF 0 = 1.
    RAISE write_log.
  ENDIF.
  IF 0 = 1.
    RAISE no_log.
  ENDIF.

ENDFUNCTION.
