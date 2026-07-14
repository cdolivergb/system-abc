*----------------------------------------------------------------------*
***INCLUDE LFKKMAF02 .
*----------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Form  enqueue_gpart_vkont
*&---------------------------------------------------------------------*
*       Set interval locks.
*       In case that individual business partners (or contract accounts)
*       are locked the global table GT_GPATAB (or GT_VKOTAB) is filled.
*----------------------------------------------------------------------*
*      -->I_IGPART   Business partner intervalls
*      -->I_VKONT    Contract account intervalls
*      -->IT_BUKTAB  List of relevant company codes the lock has to be
*                    set for
*      -->I_PAROB    Interval object
*      -->I_RUNKEY   Run identification
*      <--E_SKIP_INTERVAL Result: Interval has to be skipped because
*                         it could not be locked
*----------------------------------------------------------------------*
FORM enqueue_gpart_vkont TABLES   i_igpart     STRUCTURE igpart
                                  i_ivkont     STRUCTURE ivkont
                                  it_buktab    STRUCTURE ibuktab
                                  et_gpart_enq STRUCTURE igpart
                                  et_vkont_enq STRUCTURE ivkont
                         USING    i_parob      LIKE tfkdit-object
                                  i_runkey     LIKE fkkclegpi-runkey
                                  u_par_low
                                  u_par_high
                         CHANGING e_skip_interval TYPE xfeld.

  DATA: lt_gpatab LIKE igpatab OCCURS 0 WITH HEADER LINE,
        lt_vkotab LIKE ivkotab OCCURS 0 WITH HEADER LINE.
  DATA: l_t_gpart_range TYPE TABLE OF igpart,          " Note 1530552
        l_gpart_range   LIKE LINE OF l_t_gpart_range.  " Note 1530552
  DATA: l_t_vkont_range TYPE TABLE OF ivkont,          " Note 1530552
        l_vkont_range   LIKE LINE OF l_t_vkont_range.  " Note 1530552

  CLEAR: e_skip_interval.

* Enqueue depending on interval object
  IF i_parob = 'GPART'.
* <  50 ranges from selections belonging to this interval:
*   => enqueues every single range (10-20, 40, 50-55, ...)
* >= 50 ranges
*   => enqueue whole interval (1 - 1000)
    DESCRIBE TABLE i_igpart LINES sy-tfill.          " Note 1530552
    IF sy-tfill < 50.                                " Note 1530552
      MOVE i_igpart[] TO l_t_gpart_range[].          " Note 1530552
    ELSE.
      MOVE  u_par_low  TO  l_gpart_range-low.        " Note 1530552
      MOVE  u_par_high TO  l_gpart_range-high.       " Note 1530552
      APPEND l_gpart_range TO l_t_gpart_range.       " Note 1530552
    ENDIF.
    LOOP AT l_t_gpart_range INTO l_gpart_range.      " Note 1530552
      CALL FUNCTION 'FKK_ENQ_INTERVAL_SET'
        EXPORTING
          i_gpart_low          = l_gpart_range-low   " Note 1530552
          i_gpart_high         = l_gpart_range-high  " Note 1530552
          i_dequeue_old_locks  = space
          i_runkey             = i_runkey
          i_allow_single_locks = 'X'  " note 517885
          i_indexserver        = h_indexserver
        TABLES
          t_buktab             = it_buktab
          t_gpatab             = lt_gpatab
        EXCEPTIONS
          OTHERS               = 4.
      IF sy-subrc NE 0.
*       Interval could not be locked
*        mac_appl_log_msg sy-msgty sy-msgid sy-msgno
*                sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
*                  '1' para_0300-probclass.
*        mac_appl_log_msg 'E' '>2' '129'
*                'GPART' i_igpart-low i_igpart-high space
*                  '1' para_0300-probclass.
        CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
          EXPORTING
            i_msgty                  = sy-msgty
            i_msgid                  = sy-msgid
            i_msgno                  = sy-msgno
            i_msgv1                  = sy-msgv1
            i_msgv2                  = sy-msgv2
            i_msgv3                  = sy-msgv3
            i_msgv4                  = sy-msgv4
            i_probclass_this_message = '1'
          CHANGING
            i_desired_probclass      = para_0300-probclass.

        CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
          EXPORTING
            i_msgty                  = 'E'
            i_msgid                  = '>2'
            i_msgno                  = '129'
            i_msgv1                  = 'GPART'
            i_msgv2                  = l_gpart_range-low  " Note 1530552
            i_msgv3                  = l_gpart_range-high " Note 1530552
            i_msgv4                  = space
            i_probclass_this_message = '1'
          CHANGING
            i_desired_probclass      = para_0300-probclass.
*       Where-used for message
        SET EXTENDED CHECK OFF.
        IF 0 = 1. MESSAGE e129(>2). ENDIF.
        SET EXTENDED CHECK ON.
        e_skip_interval = 'X'.
*        move-corresponding sy to t_msg.
*        perform message_append using t_msg-msgno 'X'.
*        clear messa.
*        messa-msgno = '129'.
*        messa-msgv1 = i_parob.
*        messa-msgv2 = t_gpart-low.
*        messa-msgv3 = t_gpart-high.
*        perform message_skip_interval using messa.
        EXIT.             "from LOOP
      ENDIF.
      LOOP AT lt_gpatab.
        et_gpart_enq-low = et_gpart_enq-high = lt_gpatab-gpart.
        COLLECT et_gpart_enq.
      ENDLOOP.
    ENDLOOP.
  ELSEIF i_parob = 'VKONT'.
* <  50 ranges from selections belonging to this interval:
*   => enqueues every single range (10-20, 40, 50-55, ...)
* >= 50 ranges
*   => enqueue whole interval (1 - 1000)
    DESCRIBE TABLE i_ivkont LINES sy-tfill.          " Note 1530552
    IF sy-tfill < 50.                                " Note 1530552
      MOVE i_ivkont[] TO l_t_vkont_range[].          " Note 1530552
    ELSE.
      MOVE  u_par_low  TO  l_vkont_range-low.        " Note 1530552
      MOVE  u_par_high TO  l_vkont_range-high.       " Note 1530552
      APPEND l_vkont_range TO l_t_vkont_range.       " Note 1530552
    ENDIF.
    LOOP AT l_t_vkont_range INTO l_vkont_range.
      CALL FUNCTION 'FKK_ENQ_INTERVAL_SET'
        EXPORTING
          i_vkont_low          = l_vkont_range-low   " Note 1530552
          i_vkont_high         = l_vkont_range-high  " Note 1530552
          i_dequeue_old_locks  = space
          i_allow_single_locks = 'X'  " note 517885
          i_indexserver        = h_indexserver
        TABLES
          t_buktab             = it_buktab
          t_vkotab             = lt_vkotab
        EXCEPTIONS
          OTHERS               = 4.
      IF sy-subrc NE 0.
*       Interval could not be locked
*        mac_appl_log_msg sy-msgty sy-msgid sy-msgno
*                sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
*                  '1' para_0300-probclass.
*        mac_appl_log_msg 'E' '>2' '129'
*                'VKONT' i_ivkont-low i_ivkont-high space
*                  '1' para_0300-probclass.
        CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
          EXPORTING
            i_msgty                  = sy-msgty
            i_msgid                  = sy-msgid
            i_msgno                  = sy-msgno
            i_msgv1                  = sy-msgv1
            i_msgv2                  = sy-msgv2
            i_msgv3                  = sy-msgv3
            i_msgv4                  = sy-msgv4
            i_probclass_this_message = '1'
          CHANGING
            i_desired_probclass      = para_0300-probclass.

        CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
          EXPORTING
            i_msgty                  = 'E'
            i_msgid                  = '>2'
            i_msgno                  = '129'
            i_msgv1                  = 'VKONT'
            i_msgv2                  = l_vkont_range-low   " Note 1530552
            i_msgv3                  = l_vkont_range-high  " Note 1530552
            i_msgv4                  = space
            i_probclass_this_message = '1'
          CHANGING
            i_desired_probclass      = para_0300-probclass.
*       Where-used for message
        SET EXTENDED CHECK OFF.
        IF 0 = 1. MESSAGE e129(>2). ENDIF.
        SET EXTENDED CHECK ON.
        e_skip_interval = 'X'.
*        move-corresponding sy to t_msg.
*        perform message_append using t_msg-msgno 'X'.
*        clear messa.
*        messa-msgno = '129'.
*        messa-msgv1 = i_parob.
*        messa-msgv2 = t_vkont-low.
*        messa-msgv3 = t_vkont-high.
*        perform message_skip_interval using messa.
        EXIT.                 "from LOOP
      ENDIF.
      LOOP AT lt_vkotab.
        et_vkont_enq-low = et_vkont_enq-high = lt_vkotab-vkont.
        COLLECT et_vkont_enq.
      ENDLOOP.
    ENDLOOP.
  ELSE.
    MESSAGE a247(>2)." Parallelisierung nur nach GPART und VKONT möglich
  ENDIF.

  IF e_skip_interval = 'X'.
*   Release what has been locked
    CALL FUNCTION 'FKK_ENQ_INTERVAL_SET'
      EXPORTING
        i_dequeue_old_locks = 'X'.
  ENDIF.

ENDFORM.                    " enqueue_gpart_vkont

*&---------------------------------------------------------------------*
*&      Form  event_0399_for_modify_commands
*&---------------------------------------------------------------------*
FORM event_0399_for_modify_commands TABLES pt_fkkmako STRUCTURE fkkmako
                                           pt_fkkmakt STRUCTURE fkkmakt
                                           pt_fkkmaze STRUCTURE fkkmaze.

  STATICS t_fbstab_0399 LIKE tfkfbc OCCURS 0 WITH HEADER LINE.
  STATICS l_applk TYPE applk_kk.
  READ TABLE t_fbstab_0399 INDEX 1.
  IF sy-subrc NE 0.
    IF l_applk IS INITIAL.
      CALL FUNCTION 'FKK_GET_APPLICATION'
        IMPORTING
          e_applk = l_applk
        EXCEPTIONS
          OTHERS  = 0.
    ENDIF.
    CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
      EXPORTING
        i_fbeve  = '0399'
        i_applk  = l_applk
      TABLES
        t_fbstab = t_fbstab_0399
      EXCEPTIONS
        OTHERS   = 0.
  ENDIF.
  LOOP AT t_fbstab_0399.
    CALL FUNCTION t_fbstab_0399-funcc
      TABLES
        t_fkkmakt_modify = pt_fkkmakt
        t_fkkmako_modify = pt_fkkmako
        t_fkkmaze_modify = pt_fkkmaze.
*     Where-used list
    SET EXTENDED CHECK OFF.
    IF 1 = 0.  CALL FUNCTION 'FKK_SAMPLE_0399'. ENDIF.
    SET EXTENDED CHECK ON.
  ENDLOOP.

ENDFORM.                    " event_0399_for_modify_commands

*&---------------------------------------------------------------------*
*&      Form  event_0366
*&---------------------------------------------------------------------*
* Event 0366 decides whether items from payment orders ahould also be
* selected. Items with DFKKOP-XPYOR = 'X' are normally not relevant
* for dunning but event 0366 may say the opposite)
*----------------------------------------------------------------------*
*      --> pt_fbstab_0366             Function module table
*      <-- p_ignore_payorder_items    Dunning process should ignore
*                                     items from payment orders.
*----------------------------------------------------------------------*
FORM event_0366 TABLES    pt_fbstab_0366 STRUCTURE tfkfbc
                USING     p_basics TYPE fkk_mad_basics
                          p_addons_mahn TYPE fkk_mad_mahn
                CHANGING  p_ignore_payorder_items TYPE xfeld
                          p_sel_prenotifications  TYPE xfeld.      "Note 1928924

* Call the event function module
  LOOP AT pt_fbstab_0366.
    CALL FUNCTION pt_fbstab_0366-funcc
      EXPORTING
        i_basics                = p_basics
        i_addons_mahn           = p_addons_mahn
      IMPORTING
        e_ignore_payorder_items = p_ignore_payorder_items
        e_sel_prenotifications  = p_sel_prenotifications.          "Note 1928924
  ENDLOOP.
* Where-used
  IF 0 = 1.
    CALL FUNCTION 'FKK_SAMPLE_0366'
      IMPORTING
        e_ignore_payorder_items = p_ignore_payorder_items
        e_sel_prenotifications  = p_sel_prenotifications.          "Note 1928924
  ENDIF.

ENDFORM.                    " event_0366
*&---------------------------------------------------------------------*
*&      Module  INITIALIZE_1285  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE initialize_1285 OUTPUT.
  CLEAR h_wmode.

  CALL FUNCTION 'FKK_AKTIV2_WMODE_GET'
    IMPORTING
      e_wmode = h_wmode.

  IF h_wmode = '03'.
    LOOP AT SCREEN.
      CHECK screen-group1 EQ 'IO'.
      screen-input = 0.
      MODIFY SCREEN.
    ENDLOOP.
  ENDIF.
ENDMODULE.                 " INITIALIZE_1285  OUTPUT
*&---------------------------------------------------------------------*
*&      Form  event_0335
*&---------------------------------------------------------------------*
*
*----------------------------------------------------------------------*
FORM event_0335  TABLES   ut_gpart_disp STRUCTURE igpart
                 USING    u_gpart       TYPE      gpart_kk
                          u_vkont       TYPE      vkont_kk.

  DATA: lt_fimsg LIKE TABLE OF fimsg  WITH HEADER LINE.


  CLEAR: t_fkkmared[], t_fkkmared.

  LOOP AT t_fbstab_0335 WHERE funcc NE 'FKK_SAMPLE_0335'.
    CALL FUNCTION t_fbstab_0335-funcc
      EXPORTING
        para_0300  = para_0300
        i_gpart    = u_gpart
        i_vkont    = u_vkont
      TABLES
        i_fkkmavs  = t_fkkmavs
        i_fkkmagrp = t_fkkmagrp
        c_fkkmared = t_fkkmared
        e_fimsg    = lt_fimsg.
  ENDLOOP.

* log the result
  PERFORM log_300 TABLES lt_fimsg.


* where used
  CHECK 1 = 0.
  CALL FUNCTION 'FKK_SAMPLE_0335'
    EXPORTING
      para_0300  = para_0300
      i_gpart    = u_gpart
      i_vkont    = u_vkont
    TABLES
      i_fkkmavs  = t_fkkmavs
      i_fkkmagrp = t_fkkmagrp
      c_fkkmared = t_fkkmared
      e_fimsg    = lt_fimsg.

ENDFORM.                    " event_0335

*---------------------------------------------------------------------*
*       FORM GET_ACCOUNT_PREPARE                                      *
*---------------------------------------------------------------------*
FORM get_account_prepare.
  DATA:
    lt_acckey   TYPE fkkacckey_t,
    ls_acckey   TYPE fkkacckey,
    lo_opt      type ref to if_fkk_optimization_settings.

  STATICS:
    l_pref_activ TYPE c.

*------- prefetch active ?
  IF l_pref_activ = space.
    lo_opt       = cl_fkk_optimization_settings=>get_instance( ).
    l_pref_activ = lo_opt->is_active( cl_fkk_optimization_settings=>cc_fica_dunnprop_prefetch_ca ).
    TRANSLATE l_pref_activ USING ' N'.
  ENDIF.

  CHECK l_pref_activ = 'X'.

*------- collect the keys for mass select
  CLEAR: lt_acckey[].
  LOOP AT t_acctab.
    MOVE-CORRESPONDING t_acctab TO ls_acckey.
    APPEND ls_acckey TO lt_acckey.
  ENDLOOP.

*------ fill account buffer (for FKK_ACCOUNT_READ)
  DESCRIBE TABLE lt_acckey LINES sy-tfill.
  CALL FUNCTION 'FKK_ACCOUNT_INIT_BUFFER'
    EXPORTING
      iv_refr_only = space
      it_acckey    = lt_acckey.
ENDFORM.


*---------------------------------------------------------------------*
*       FORM GET_DUNNHIST_PREPARE                                      *
*---------------------------------------------------------------------*
FORM get_dunnhist_prepare USING par_flex TYPE xfeld
                                par_old  TYPE xfeld.
  DATA:
    l_activ    TYPE xfeld,
    l_bp       TYPE fkk_gpart,
    lt_bp      TYPE TABLE OF fkk_gpart,
    l_r_mahnv  TYPE fkkr_mahnv,
    l_rt_mahnv TYPE fkk_rt_mahnv.

*------- clear buffer tables
  CLEAR: t_mako_buff[], t_maze_buff[].

*------- build range for flex and old dunning
  l_r_mahnv-option = 'EQ'.
  IF par_flex = 'X' AND par_old = space.
    l_r_mahnv-sign = 'I'.
    APPEND l_r_mahnv TO l_rt_mahnv.
  ELSEIF par_flex = space AND par_old = 'X'.
    l_r_mahnv-sign = 'E'.
    APPEND l_r_mahnv TO l_rt_mahnv.
  ENDIF.

*------- collect all business partners
  LOOP AT t_acctab.
    MOVE-CORRESPONDING t_acctab TO l_bp.
    COLLECT l_bp INTO lt_bp.
  ENDLOOP.

*-------- select dunning header
  CHECK NOT lt_bp[] IS INITIAL.
  SELECT * FROM fkkmako INTO  TABLE t_mako_buff
                        FOR ALL ENTRIES IN lt_bp
                        WHERE gpart = lt_bp-gpart
                        AND   xmsto = space
                        AND   mahnv IN l_rt_mahnv.
  SELECT * FROM fkkmaze INTO  TABLE t_maze_buff
                        FOR ALL ENTRIES IN lt_bp
                        WHERE gpart = lt_bp-gpart
                        AND   xmsto = space
                        AND   mahnv IN l_rt_mahnv.

*--- note 2049476 ---
*--- note 2087279 ---

ENDFORM.
*---------------------------------------------------------------------*
*       FORM GET_CONTRACT_PREPARE                                      *
*---------------------------------------------------------------------*
FORM get_contract_prepare.
  DATA:
    lt_vtrkey           TYPE FKK_VTKEY_TAB,
    ls_vtrkey           TYPE FKK_VTKEY,
    lv_tfill_vt         LIKE sy-tfill,
    lx_flex_dunn_active TYPE xfeld,
    lv_subap            TYPE subap_kk.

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

*------- collect the keys for mass select
  CLEAR: lt_vtrkey[].
  LOOP AT t_vtrtab where vtref <> space and subap = lv_subap.
    ls_vtrkey-vtkey = t_vtrtab-vtref.
    APPEND ls_vtrkey TO lt_vtrkey.
  ENDLOOP.

*------ fill contract buffer (for FKK_VT_GET_VALID_VTPOS in event 0303)
  DESCRIBE TABLE lt_vtrkey LINES lv_tfill_vt.
  CALL FUNCTION 'FKK_DB_VT_SELECT_INIT_BUFFER'
    EXPORTING
      IV_TFILL_VT                 = lv_tfill_vt
      IV_REFR_ONLY                = space
      IT_VTKEY                    = lt_vtrkey
      IV_ADJ_SIZE                 = ' '
      IX_PREFETCH_TR              = ' '
      IX_PREFETCH_VK              = ' '
      IX_PREFETCH_D               = ' '
      IX_PREFETCH_ST              = ' '
      IX_PREFETCH_BIP             = ' '
      IX_PREFETCH_CUCFG           = ' '
      IX_PREFETCH_VTH_LOCKS       = ' '
      IX_PREFETCH_VTI_LOCKS       = 'X'
      IX_PREFETCH_BIP_LOCKS       = ' '
*    IMPORTING
*     ET_VT_VK                    =
            .

ENDFORM.
