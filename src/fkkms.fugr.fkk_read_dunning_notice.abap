FUNCTION fkk_read_dunning_notice.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_DUNNING_KEY) TYPE  FKKMAKO_KEY OPTIONAL
*"     REFERENCE(I_FKKMAKO) TYPE  FKKMAKO OPTIONAL
*"     REFERENCE(I_SKIP_AUTH_CHECK) TYPE  XFELD DEFAULT SPACE
*"  EXPORTING
*"     REFERENCE(E_FKKMAKO) TYPE  FKKMAKO
*"     REFERENCE(E_TEXTS) TYPE  FKKMA_TEXTS_LANGU
*"     REFERENCE(ET_FKKMAZE) TYPE  FKKMAZE_T
*"     REFERENCE(ET_FKKMACTIVITY) TYPE  FKKMACTIVITY_T
*"  EXCEPTIONS
*"      NOT_FOUND
*"      NO_LINES
*"      NO_AUTHORIZATION
*"----------------------------------------------------------------------

  DATA l_dunning_key LIKE i_dunning_key.
  DATA l_mako_key_text(42) TYPE c.
  DATA l_missing_auth TYPE boole-boole.

  IF i_fkkmako IS SUPPLIED.
    l_dunning_key-laufd = i_fkkmako-laufd.
    l_dunning_key-laufi = i_fkkmako-laufi.
    l_dunning_key-gpart = i_fkkmako-gpart.
    l_dunning_key-vkont = i_fkkmako-vkont.
    l_dunning_key-mazae = i_fkkmako-mazae.
    IF i_fkkmako-ausdt IS INITIAL.
* A dunning notice without print date (= not executed dunning notice)
* is not valid.
      WRITE l_dunning_key TO l_mako_key_text.
      MESSAGE e041(>w) WITH l_mako_key_text RAISING not_found.
    ENDIF.
    IF i_skip_auth_check = space.
      CALL FUNCTION 'FKK_DUNNING_HISTORY_AUTH_CHECK'
        EXPORTING
          i_fkkmako         = i_fkkmako
        IMPORTING
          e_x_lines_dropped = l_missing_auth.
      IF l_missing_auth = 'X'.
        MESSAGE e280(>3) RAISING no_authorization.
      ENDIF.
    ENDIF.
    e_fkkmako = i_fkkmako.
  ELSE.
    l_dunning_key = i_dunning_key.
    SELECT SINGLE * FROM fkkmako INTO e_fkkmako
                                 WHERE laufd = l_dunning_key-laufd
                                   AND laufi = l_dunning_key-laufi
                                   AND gpart = l_dunning_key-gpart
                                   AND vkont = l_dunning_key-vkont
                                   AND mazae = l_dunning_key-mazae.
    IF sy-subrc <> 0.
      WRITE l_dunning_key TO l_mako_key_text.
      MESSAGE e041(>w) WITH l_mako_key_text RAISING not_found.
    ELSE.
      IF e_fkkmako-ausdt IS INITIAL.
* A dunning notice without print date (= not executed dunning notice)
* is not valid.
        WRITE l_dunning_key TO l_mako_key_text.
        MESSAGE e041(>w) WITH l_mako_key_text RAISING not_found.
      ENDIF.
      IF i_skip_auth_check = space.
        CALL FUNCTION 'FKK_DUNNING_HISTORY_AUTH_CHECK'
          EXPORTING
            i_fkkmako         = e_fkkmako
          IMPORTING
            e_x_lines_dropped = l_missing_auth.
        IF l_missing_auth = 'X'.
          MESSAGE e280(>3) RAISING no_authorization.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.

  DATA lt_tfkfbc LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
  DATA lx_not_valid TYPE boole-boole.
  SET EXTENDED CHECK OFF.  " where-used for event 0394
  IF 0 = 1. CALL FUNCTION 'FKK_SAMPLE_0394'. ENDIF.
  SET EXTENDED CHECK ON.
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve  = '0394'
    TABLES
      t_fbstab = lt_tfkfbc.
  LOOP AT lt_tfkfbc.
    CALL FUNCTION lt_tfkfbc-funcc
      EXPORTING
        is_fkkmako         = e_fkkmako
      IMPORTING
        ex_is_admin_header = lx_not_valid.
    IF lx_not_valid = 'X'.
      WRITE l_dunning_key TO l_mako_key_text.
      MESSAGE e041(>w) WITH l_mako_key_text RAISING not_found.
    ENDIF.
  ENDLOOP.

  CALL FUNCTION 'FKK_DB_FKKMAZE_FORALL_FKKMAKO'
    EXPORTING
      x_laufd        = l_dunning_key-laufd
      x_laufi        = l_dunning_key-laufi
      x_gpart        = l_dunning_key-gpart
      x_vkont        = l_dunning_key-vkont
      x_mazae        = l_dunning_key-mazae
      x_xinfo        = space " no info items
    TABLES
      yt_fkkmaze     = et_fkkmaze
*      yt_fkkmareduct = et_fkkmared
    EXCEPTIONS
      not_found      = 1
      OTHERS = 2.
  IF sy-subrc <> 0 OR LINES( et_fkkmaze ) = 0.
    WRITE l_dunning_key TO l_mako_key_text.
    MESSAGE e042(>w) WITH l_mako_key_text RAISING no_lines.
  ENDIF.

  CALL FUNCTION 'FKK_READ_DUNNING_ACTIVITIES'
    EXPORTING
      i_dunning_key = l_dunning_key
    TABLES
      et_activities = et_fkkmactivity.
* No activities found is OK.

  IF e_texts IS REQUESTED.
    CALL FUNCTION 'FKK_READ_DUNNING_TEXTS'
      EXPORTING
        i_mahnv       = e_fkkmako-mahnv
        i_mahns       = e_fkkmako-mahns
        i_mstyp       = e_fkkmako-mstyp
        i_strat       = e_fkkmako-strat
        i_step        = e_fkkmako-step
        i_chgty       = e_fkkmako-mg1ty
      IMPORTING
        e_mahnv_txt   = e_texts-mahnv_txt
        e_mahnv_langu = e_texts-mahnv_langu
        e_mahns_txt   = e_texts-mahns_txt
        e_mahns_langu = e_texts-mahns_langu
        e_mstyp_txt   = e_texts-mstyp_txt
        e_mstyp_langu = e_texts-mstyp_langu
        e_strat_txt   = e_texts-strat_txt
        e_strat_langu = e_texts-strat_langu
        e_step_txt    = e_texts-step_txt
        e_step_langu  = e_texts-step_langu
        e_chgty_txt   = e_texts-chgty1_txt
        e_chgty_langu = e_texts-chgty1_langu.
    CALL FUNCTION 'FKK_READ_DUNNING_TEXTS'
      EXPORTING
        i_chgty       = e_fkkmako-mg2ty
      IMPORTING
        e_chgty_txt   = e_texts-chgty2_txt
        e_chgty_langu = e_texts-chgty2_langu.
    CALL FUNCTION 'FKK_READ_DUNNING_TEXTS'
      EXPORTING
        i_chgty       = e_fkkmako-mg3ty
      IMPORTING
        e_chgty_txt   = e_texts-chgty3_txt
        e_chgty_langu = e_texts-chgty3_langu.
    IF e_fkkmako-mintm <> 0.
      e_texts-mintm_txt = text-001.
      e_texts-mintm_langu = sy-langu.
    ELSE.
      CLEAR: e_texts-mintm_txt, e_texts-mintm_langu.
    ENDIF.
  ENDIF.

ENDFUNCTION.
