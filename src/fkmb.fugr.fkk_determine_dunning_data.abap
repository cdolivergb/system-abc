FUNCTION fkk_determine_dunning_data.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(X_APPLK) LIKE  FKKMA_0300-APPLK
*"     REFERENCE(X_LAUFD) LIKE  FKKMA_0300-LAUFD
*"     REFERENCE(X_MAZAE) LIKE  FKKMAKO-MAZAE OPTIONAL
*"     REFERENCE(X_FKKVKP) LIKE  FKKVKP STRUCTURE  FKKVKP
*"     REFERENCE(X_WAERS) LIKE  FKKMAKO-WAERS
*"     REFERENCE(X_UPDATE) LIKE  BOOLE-BOOLE
*"  EXPORTING
*"     REFERENCE(Y_MAZAE) LIKE  FKKMAKO-MAZAE
*"  TABLES
*"      XT_FKKCL STRUCTURE  FKKCL
*"      YT_FKKMAKO STRUCTURE  FKKMAKO OPTIONAL
*"      YT_FKKMAZE STRUCTURE  FKKMAZE OPTIONAL
*"      YT_FIMSG STRUCTURE  FIMSG OPTIONAL
*"  EXCEPTIONS
*"      NO_EVENT_FUNCTION_MODULE
*"----------------------------------------------------------------------

  DATA: t_fbstab           TYPE TABLE OF tfkfbc WITH HEADER LINE,
        l_old_dunning_proc TYPE          xfeld,
        l_dp_or_cm         TYPE          cm_dp_kk,
        e_flag.


  REFRESH: yt_fkkmako, yt_fkkmaze.

* Copy open items in other structure
  i_fkkop[] = xt_fkkcl[].
  REFRESH i_fkkvkp.
  APPEND x_fkkvkp TO i_fkkvkp.

* delete items which are not in correct currency,
* have a clearing restricting, dunning restriction or are
* part of a installment plan or a collective bill.
  DELETE i_fkkop
    WHERE waers NE x_waers
       OR augrs NE space
       OR abwtp NE space
       OR xmanl NE space.

  CHECK lines( i_fkkop ) > 0.

* Flexible dunning active? -> Check if only company codes with the same procedure
  CALL FUNCTION 'FKK_DP_OR_CM_DUNNING'
    EXPORTING
      it_fkkop   = i_fkkop[]
    IMPORTING
      e_dp_or_cm = l_dp_or_cm.

  CASE l_dp_or_cm.
    WHEN '1'.
*     Standard dunning procedure
      MOVE 'X' TO l_old_dunning_proc.
      CLEAR g_flex_dunn_active.
    WHEN '2'.
*     New flexible dunning active
      MOVE 'X' TO g_flex_dunn_active.
    WHEN OTHERS.
      MESSAGE e014(>w).
  ENDCASE.

* look whether there are dunned items yet
  LOOP AT i_fkkop WHERE opsta NE '000'.
    EXIT.
  ENDLOOP.
  IF sy-subrc = 0.
* read complete dunning history for business partner
    CALL FUNCTION 'FKK_READ_DUNNING_HISTORY'
      EXPORTING
        gpart                 = x_fkkvkp-gpart
        vkont                 = x_fkkvkp-vkont
        direct_dunning        = 'X'
        flexible_dunning_only = g_flex_dunn_active
        old_dunning_proc_only = l_old_dunning_proc
      TABLES
        i_fkkmako             = i_fkkmako
        i_fkkmaze             = i_fkkmaze
      EXCEPTIONS
        OTHERS                = 0.
  ENDIF.

  gl_para_0300-applk = x_applk.
  gl_para_0300-laufd = x_laufd.
  gl_para_0300-laufi = space.
* GL_PARA_0300-LAUFI = '&IN001'.     "in anology to migration
  gl_para_0300-ausdt = x_laufd.
  gl_para_0300-xextm = '2'.          "nicht Mahnlauf

  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve       = '0301'
      i_applk       = x_applk
    TABLES
      t_fbstab      = t_fbstab
    EXCEPTIONS
      error_message = 1.
  IF sy-subrc > 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
            RAISING no_event_function_module.
  ENDIF.
  LOOP AT t_fbstab.
    CALL FUNCTION t_fbstab-funcc
      EXPORTING
        para_0300  = gl_para_0300
      IMPORTING
        e_flag     = e_flag
      TABLES
        i_fkkop    = i_fkkop
        i_fkkvkp   = i_fkkvkp
        i_fkkmako  = i_fkkmako
        i_fkkmaze  = i_fkkmaze
        e_fkkmavs  = i_fkkmavs
        e_fkkmagrp = i_fkkmagrp
        e_fimsg    = yt_fimsg
      EXCEPTIONS
        OTHERS     = 0.
    IF e_flag NE space.
      EXIT.
    ENDIF.
  ENDLOOP.
  IF 1 = 2.
    CALL FUNCTION 'FKK_SAMPLE_0301'
      EXPORTING
        para_0300  = gl_para_0300
      IMPORTING
        e_flag     = e_flag
      TABLES
        i_fkkop    = i_fkkop
        i_fkkvkp   = i_fkkvkp
        i_fkkmako  = i_fkkmako
        i_fkkmaze  = i_fkkmaze
        e_fkkmavs  = i_fkkmavs
        e_fkkmagrp = i_fkkmagrp
        e_fimsg    = yt_fimsg
      EXCEPTIONS
        OTHERS     = 0.
  ENDIF.
  CHECK e_flag = space.

  IF NOT g_flex_dunn_active IS INITIAL.
    CALL FUNCTION 'FKK_DUNN_DETERMINE_HWAER'
      CHANGING
        ct_fkkmagrp = i_fkkmagrp[]
        ct_fkkmavs  = i_fkkmavs[].
  ENDIF.

  IF g_flex_dunn_active IS INITIAL.
    CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
      EXPORTING
        i_fbeve       = '0302'
        i_applk       = x_applk
      TABLES
        t_fbstab      = t_fbstab
      EXCEPTIONS
        error_message = 1.
    IF sy-subrc > 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
              RAISING no_event_function_module.
    ENDIF.
    LOOP AT t_fbstab.
      CALL FUNCTION t_fbstab-funcc
        EXPORTING
          para_0300  = gl_para_0300
        IMPORTING
          e_flag     = e_flag
        TABLES
          c_fkkmavs  = i_fkkmavs
          c_fkkmagrp = i_fkkmagrp
          e_fimsg    = yt_fimsg
        EXCEPTIONS
          OTHERS     = 0.
      IF e_flag NE space.
        EXIT.
      ENDIF.
    ENDLOOP.
    IF 1 = 2.
      CALL FUNCTION 'FKK_SAMPLE_0302'
        EXPORTING
          para_0300  = gl_para_0300
        IMPORTING
          e_flag     = e_flag
        TABLES
          c_fkkmavs  = i_fkkmavs
          c_fkkmagrp = i_fkkmagrp
          e_fimsg    = yt_fimsg
        EXCEPTIONS
          OTHERS     = 0.
    ENDIF.
    CHECK e_flag = space.

  ELSE.
    CALL FUNCTION 'FKK_CHECKS_AND_DERIVE_STEP'
      EXPORTING
        is_para_0300 = gl_para_0300
        it_fkkmako   = i_fkkmako[]
        it_fkkmaze   = i_fkkmaze[]
      IMPORTING
        et_fimsg     = yt_fimsg[]
      CHANGING
        ct_fkkmagrp  = i_fkkmagrp[]
        ct_fkkmavs   = i_fkkmavs[].
  ENDIF.

  IF x_applk NE 'R'.     "IS-U can handle multiple dunning groups
*   Sollten es mehr als eine Mahngruppe ergeben haben, werden diese
*   wieder zusammengeworfen.
    DESCRIBE TABLE i_fkkmagrp.
    IF sy-tfill > 1.
      READ TABLE i_fkkmagrp INDEX 1.
      REFRESH i_fkkmagrp.
      i_fkkmagrp-mgrpx = 1.
      IF     g_flex_dunn_active IS INITIAL AND
         NOT x_fkkvkp-mahnv     IS INITIAL.
        i_fkkmagrp-mahnv = x_fkkvkp-mahnv.
      ENDIF.
      APPEND i_fkkmagrp.
      i_fkkmavs-mgrpx = 1.
      MODIFY i_fkkmavs TRANSPORTING mgrpx WHERE mgrpx NE 1.
    ENDIF.
  ENDIF.

  CALL FUNCTION 'FKK_DETERMINE_DUNNING_HISTORY'
    EXPORTING
      i_laufd       = gl_para_0300-laufd
      i_laufi       = gl_para_0300-laufi
      i_ausdt       = gl_para_0300-ausdt
      i_mazae       = x_mazae
      i_extern      = 'X'
    TABLES
      i_fkkmako_old = i_fkkmako
      i_fkkmavs     = i_fkkmavs
      i_fkkmagrp    = i_fkkmagrp
      i_fkkmako     = yt_fkkmako
      i_fkkmaze     = yt_fkkmaze
    EXCEPTIONS
      OTHERS        = 0.

  IF x_update = 'X'.
    APPEND LINES OF:
      yt_fkkmako TO n_fkkmako,
      yt_fkkmaze TO n_fkkmaze.

    PERFORM write_dunning_history ON COMMIT.
  ENDIF.

  SORT yt_fkkmako BY mazae DESCENDING.
  READ TABLE yt_fkkmako INDEX 1.
  IF sy-subrc = 0.
    y_mazae = yt_fkkmako-mazae.
  ENDIF.
  SORT yt_fkkmako.

ENDFUNCTION.
