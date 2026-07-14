FUNCTION fkk_sample_1712.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(I_LOW) TYPE  C
*"     VALUE(I_HIGH) TYPE  C
*"     REFERENCE(I_BASICS) TYPE  FKK_MAD_BASICS OPTIONAL
*"     VALUE(I_INDEXSERVER) TYPE  INDEXSERVER_KK OPTIONAL
*"  TABLES
*"      T_COUNTER STRUCTURE  FKK_MASS_ACT_COUNT OPTIONAL
*"  CHANGING
*"     VALUE(C_TEST_NUM) TYPE  I
*"     VALUE(C_SUCCESS_NUM) TYPE  I
*"     VALUE(C_ERROR_NUM) TYPE  I OPTIONAL
*"     VALUE(C_ITVL_REST) TYPE  XFELD OPTIONAL
*"  EXCEPTIONS
*"      ERROR_MESSAGE
*"----------------------------------------------------------------------

  DATA g_interest_before_charge TYPE xfeld.
  DATA: ko_cursor    TYPE cursor,
        curs_valid   LIKE boole-boole,
        h_applk      LIKE tfkfbc-applk,
        op_index     LIKE sy-tabix,
        dbcnt        LIKE sy-dbcnt,
        i_request_ok LIKE boole-boole,
        i_comrq      LIKE boole-boole,
        lin          TYPE p,
        last_vkont   LIKE fkkvkp-vkont,
        belcnt       TYPE i,
        lt_msg       TYPE bal_t_msg,
        wa_fkkop     TYPE fkkop.
  DATA: l_tfk047b TYPE tfk047b,
        l_tfk047u TYPE tfk047u.

* List of partners that could not be locked
  DATA  t_gpart_enq LIKE igpart  OCCURS 0 WITH HEADER LINE.
* List of accounts that could not be locked
  DATA  t_vkont_enq LIKE ivkont  OCCURS 0 WITH HEADER LINE.

*-Typkonvertierungsdata------------------------------------------------
  DATA: vkont_low LIKE fkkvk-vkont.
  DATA: vkont_high LIKE fkkvk-vkont.
  DATA: gpart_low LIKE fkkop-gpart.
  DATA: gpart_high LIKE fkkop-gpart.

  DATA: i_fkkvkp LIKE fkkvkp OCCURS 0 WITH HEADER LINE.
  DATA: count_dunnings TYPE p.
  DATA: success_count TYPE p.
  DATA: error_count TYPE p.
  DATA  l_objkey TYPE swo_typeid.
  DATA: h_error_local TYPE boole_d,
        l_value       TYPE fkk_mass_act_count-value.

  DATA: l_intfirst     TYPE intfirst_kk,
        lv_mako_active TYPE xfeld,
        lt_message     TYPE fkk_t_msg_text,
        lv_message     TYPE fkk_msg_text,
        lv_inttp       TYPE inttp_kk,
        lv_error       TYPE xfeld,
        lt_laufdi      TYPE fkkbwlaufdi_t,
        lv_laufdi      TYPE fkkbwlaufdi.

*------- ... For situation handling ------------
  DATA: lt_fimsg TYPE TABLE OF fimsg.

*------- ... for optimized database access
  DATA: lo_opt           TYPE REF TO if_fkk_optimization_settings,
        lv_activ_vkp_buf TYPE c,
        lv_activ_bp_buf  TYPE c.

  DATA l_probclass LIKE i_basics-appllog-probclass.
  l_probclass = i_basics-appllog-probclass.

* Initialize restart flag. Default is no restart.
  CLEAR c_itvl_rest.

*-Echtaktivitaetenlauf
  IF i_basics-status-xsimu = 'X'.
    p_update = space.
  ELSE.
    p_update = 'X'.
  ENDIF.

* set H_OBJECT rather early and never code on I_BASICS-TECH-OBJECT (which may be GPART_GRP and not GPART!)
* MAKT / 1712 is not called with I_INDEXSERVER, but there are common FORM-routines shared with MAHN / 1708 like
* FORM FINAL_LAP, which use H_OBJECT instead of I_BASICS-TECH-OBJECT => set H_OBJECT also here!
  h_indexserver = i_indexserver.
  h_object      = i_basics-tech-object.
  IF h_object = 'GPART_GRP'.
    h_object_ori = h_object.
    h_object     = 'GPART'.
  ENDIF.
  IF h_object = 'VKONT_GRP'.
    h_object_ori = h_object.
    h_object     = 'VKONT'.
  ENDIF.

*-----------------------------------------------------------------------
* selection with indexserver? fill RNG_COLOGRP now
*-----------------------------------------------------------------------
  DATA: lt_cologrp TYPE fkk_rt_cologrp,
        ls_cologrp TYPE fkkr_cologrp,
        lv_comp    TYPE cologrp_comp_kk.
  REFRESH: rng_cologrp.
  IF i_indexserver NE space.
* ... TFK090A for AKTYP MAKT is FICAM
    lv_comp = 'FICAM'.
    CALL FUNCTION 'FKK_SCALE_OUT_READ_INDEXSERVER'
      EXPORTING
        i_comp          = lv_comp
        i_indexserver   = i_indexserver
      IMPORTING
        e_range_cologrp = lt_cologrp.
    IF lines( lt_cologrp ) > 0.
      APPEND LINES OF lt_cologrp TO rng_cologrp.
* ...if nothing found (no entry in TFK_COLGRP_ISD for this indexserver): add dummy value in order to guarantee that
* ...NOTHING is selected in following SELECT FROM DFKKOP
    ELSE.
      ls_cologrp-sign   = 'I'.
      ls_cologrp-option = 'EQ'.
      ls_cologrp-low    = 'NOHIT'.
      ls_cologrp-high   = 'NOHIT'.
      APPEND ls_cologrp TO lt_cologrp.
      APPEND LINES OF lt_cologrp TO rng_cologrp.
    ENDIF.
  ENDIF.

************************************************************************
*-I. Vorbereitende Taetigkeiten

* determine number of jobs (for final lap)
  DATA: lv_fake_jobnr TYPE n.
  DATA lv_jobnr       TYPE n.

  CALL FUNCTION 'FKK_AKTIV2_JOBS_IN_TOTAL'
    EXPORTING
      i_basics        = i_basics
    IMPORTING
      e_jobs_in_total = h_jobs.

* get interval number and job number (for final lap)
  CALL FUNCTION 'FKK_AKTIV2_JOBNR_GET'
    IMPORTING
      e_jobnr      = lv_jobnr
      e_jobnr_long = h_jobno_long
      e_fake_jobnr = lv_fake_jobnr.

  IF lv_fake_jobnr > lv_jobnr. " If DCP is enabled the number of 'real' jobs will always be 1 hence we will use a fake number in addition
    h_jobno = lv_fake_jobnr.
    h_jobno_long = lv_fake_jobnr.
  ELSE.
    h_jobno = lv_jobnr.
  ENDIF.

  CALL FUNCTION 'FKK_AKTIV2_INTNR_GET'
    IMPORTING
      e_intnr = h_intnr.

  DATA: h_runkey TYPE fkk_mad_runkey.
  DATA: h_fkk_mad_mahn TYPE fkk_mad_mahn.
* Build the runkey of the dunning activity run.
  CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
    EXPORTING
      i_aktyp  = i_basics-runkey-aktyp
      i_laufd  = i_basics-runkey-laufd
      i_laufi  = i_basics-runkey-laufi
    IMPORTING
      e_runkey = h_runkey.

* Pick up add-on parameters
  IMPORT addons TO h_fkk_mad_mahn FROM DATABASE rfdt(kk) ID h_runkey. "#EC ENHOK
  IF sy-subrc <> 0.
    EXIT.
  ENDIF.
* Build the runkey of the referenced dunning proposal run.
  DATA h_runkey_proposalrun TYPE fkk_mad_runkey.
  IF h_fkk_mad_mahn-laufd <> '00000000'.                    "871147
    CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
      EXPORTING
        i_aktyp  = g_aktyp_dun_proposal_fica
        i_laufd  = h_fkk_mad_mahn-laufd
        i_laufi  = h_fkk_mad_mahn-laufi
      IMPORTING
        e_runkey = h_runkey_proposalrun.
  ELSE.
*   No explicit run identification found. This occurs if the
*   addon parameters had been saved by FKK_SAMPLE_1795 when saving
*   the corresponding MAKT parameters for a proposal run.
    CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
      EXPORTING
        i_aktyp  = g_aktyp_dun_proposal_fica
        i_laufd  = i_basics-runkey-laufd
        i_laufi  = i_basics-runkey-laufi
      IMPORTING
        e_runkey = h_runkey_proposalrun.
  ENDIF.
* Read the general parameters of the referenced dunning proposal run:
* (It is assumed that dunning activity and proposal run have the
* same version of FKK_MAD_BASICS)
  DATA l_basics_proposalrun TYPE fkk_mad_basics.
  IMPORT basics TO l_basics_proposalrun FROM DATABASE rfdt(kk)
                                        ID h_runkey_proposalrun.
* Build list of company codes when selections have been made
* (These company codes may be needed to set the interval locks
* via ENQUEUE_EFKKCLEGPI or ENQUEUE_EFKKCLEVKI.)
  DATA l_buklist LIKE ibuktab OCCURS 0.
  IF NOT l_basics_proposalrun-ranges-r_bukrs[] IS INITIAL.
    CALL FUNCTION 'FKK_COMP_CODE_RANGE_RESOLVE'
      TABLES
        t_bukrange = l_basics_proposalrun-ranges-r_bukrs[]
        t_buklist  = l_buklist
      EXCEPTIONS
        is_empty   = 1
        OTHERS     = 2.
    IF sy-subrc <> 0.
      REFRESH l_buklist.
    ENDIF.
  ELSE.
    REFRESH l_buklist.
  ENDIF.

*-Uebergabestruktur fuer Zeitpunktschnittstelle fuellen----------------
  para_0300-laufd = i_basics-runkey-laufd.
  para_0300-laufi = i_basics-runkey-laufi.
  para_0300-ausdt = i_basics-dates-ausdt.
  para_0300-probclass = i_basics-appllog-probclass.
  para_0300-xextm = '1'.                            "Mahnlauf

*-Neutrale Schnittstelle in Abhaengigkeit vom Paralleleisierungsobjekt-
*-ermitteln (Typkonvertierung)-----------------------------------------
  IF h_object = 'GPART'.
    gpart_low  = i_low.
    gpart_high = i_high.
    i_low      = gpart_low.
    i_high     = gpart_high.
  ELSE.
    IF h_object = 'VKONT'.
      vkont_low  = i_low.
      vkont_high = i_high.
      i_low      = vkont_low.
      i_high     = vkont_high.
    ENDIF.
  ENDIF.

  DATA: l_gpart LIKE igpart OCCURS 0 WITH HEADER LINE,
        l_vkont LIKE ivkont OCCURS 0 WITH HEADER LINE.

*-T_vkont/T_gpart in andere Struktur fuer FKK_DI_INTERVAL_INTERSECTION
*-umwandeln
  DATA: wa_r_vkont TYPE fkkr_vkont.
  DATA: wa_r_gpart TYPE fkkr_gpart.

* standard behaviour: take ranges from i_basics and low-high from interval and intersect
  IF gv_final_lap IS INITIAL.
    LOOP AT l_basics_proposalrun-ranges-r_vkont INTO wa_r_vkont.
      MOVE-CORRESPONDING wa_r_vkont TO l_vkont.
      APPEND l_vkont.
    ENDLOOP.
    LOOP AT l_basics_proposalrun-ranges-r_gpart INTO wa_r_gpart.
      MOVE-CORRESPONDING wa_r_gpart TO l_gpart.
      APPEND l_gpart.
    ENDLOOP.

*-Schnittmenge eines Intervalls mit den Parametertabellen ermitteln
    CALL FUNCTION 'FKK_DI_INTERVAL_INTERSECTION'
      EXPORTING
        i_intlo  = i_low
        i_inthi  = i_high
        i_object = h_object  "StGr 12.07.00
      TABLES
        t_gpart  = l_gpart
        t_vkont  = l_vkont
      EXCEPTIONS
        is_empty = 1
        OTHERS   = 2.
* Wenn es in diesem Intervall nichts gibt, dann fertig
    IF sy-subrc NE 0.
* ... maybe final lap is to be processed NOW
      PERFORM final_lap USING h_runkey i_basics.
      EXIT.
    ENDIF.

* ...final lap speciality: enqueued gpart/vkonts are in GT_ENQTAB-tables, take these cross interval
  ELSE.
    LOOP AT gt_finlap_gp INTO gs_finlap_gp.
      l_gpart-low  = gs_finlap_gp-gpart.
      l_gpart-high = gs_finlap_gp-gpart.
      APPEND l_gpart.
    ENDLOOP.
    LOOP AT gt_finlap_vk INTO gs_finlap_vk.
      l_vkont-low  = gs_finlap_vk-vkont.
      l_vkont-high = gs_finlap_vk-vkont.
      APPEND l_vkont.
    ENDLOOP.
  ENDIF.

  DATA l_skip_int TYPE xfeld.
* Enqueue all partial intervals
  PERFORM enqueue_gpart_vkont TABLES   l_gpart     l_vkont
                                       l_buklist
                                       t_gpart_enq t_vkont_enq
                              USING    h_object
                                       h_runkey
                                       i_low          " Note 1530552
                                       i_high         " Note 1530552
                              CHANGING l_skip_int.
  IF l_skip_int = 'X'.
*   Perhaps we have a second try with an interval restart
*   (Customizing TFK090A-MAX_ITVL_RETRIES limits the number)
    c_itvl_rest = 'X'.
*   The interval I_LOW I_HIGH could not be locked
*   End processing interval I_LOW I_HIGH
    EXIT.    " Exit from function module
  ENDIF.

  DATA: h_aktyp TYPE aktyp_kk,
        h_resob TYPE resob_kk,
        h_resky TYPE resky_kk.
  PERFORM fill_parameter_for_sec USING    i_basics
                                 CHANGING h_aktyp h_resob h_resky .
*-Applikation ermitteln------------------------------------------------
  CALL FUNCTION 'FKK_GET_APPLICATION'
    IMPORTING
      e_applk          = para_0300-applk
    EXCEPTIONS
      no_appl_selected = 1
      OTHERS           = 2.
  IF sy-subrc <> 0.
*    mac_appl_log_msg 'I' '>3' '211'
*                 space space space space
*                 '4' i_basics-appllog-probclass.
    CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
      EXPORTING
        i_msgty                  = 'I'
        i_msgid                  = '>3'
        i_msgno                  = '211'
        i_msgv1                  = space
        i_msgv2                  = space
        i_msgv3                  = space
        i_msgv4                  = space
        i_probclass_this_message = '4'
      CHANGING
        i_desired_probclass      = l_probclass.
    SET EXTENDED CHECK OFF.
    IF 1 = 2. MESSAGE s211(>3). ENDIF.
    SET EXTENDED CHECK ON.
    EXIT.
  ENDIF.

* for old processes using the applikation from fkkmahnv
  fkkmahnv-applk = para_0300-applk.

*-get name of function module for applikation exits--------------------
  PERFORM get_function_module_name:
*  TABLES t_fbstab_0310 USING '0310',
  TABLES t_fbstab_0330 USING '0330',
  TABLES t_fbstab_0340 USING '0340',
  TABLES t_fbstab_0360 USING '0360',
  TABLES t_fbstab_0361 USING '0361',
  TABLES t_fbstab_0362 USING '0362',
  TABLES t_fbstab_0370 USING '0370',
  TABLES t_fbstab_0350 USING '0350',
  TABLES t_fbstab_0351 USING '0351',
  TABLES t_fbstab_0380 USING '0380'.
*  TABLES t_fbstab_0320 USING '0320'.

*-Eigentliche Mahnaktivitaeten durchfuehren
  DATA: sorttab(72) TYPE c OCCURS 100 WITH HEADER LINE.

*-Initialisierung------------------------------------------------------
  CLEAR akt_fkkmako.
  REFRESH akt_fkkmako.

* Before we do anything, we call event 310
* -> should happen before this function module in event 1797
* PERFORM EXE_FUNC_MODULES_0310 USING H_FKK_MAD_MAHN
*                                     I_BASICS-POST-FIKEY
*                                     P_UPDATE
*                               CHANGING H_ERROR_GLOBAL.

*-die zum aktuellen Mahnlauf und zum aktuellen Intervall gehörenden----
*-Mahnkoepfe besorgen--------------------------------------------------
  DATA: laufd LIKE fkkmako-laufd.
  DATA: laufi LIKE fkkmako-laufi.

*-Falls h_fkk_mad_mahn-laufd/h_fkk_mad_mahn-laufi leer, so
*-wird der Mahnaktivitätenlauf gekoppelt gestartet, dann vorbelegen
  IF  h_fkk_mad_mahn-laufd = '00000000'.
    laufd = i_basics-runkey-laufd.
  ELSE.
    laufd = h_fkk_mad_mahn-laufd.
  ENDIF.
  IF  h_fkk_mad_mahn-laufi = space.
    laufi = i_basics-runkey-laufi.
  ELSE.
    laufi = h_fkk_mad_mahn-laufi.
  ENDIF.

* Die SORTTAB kann der Kunde im event 310 setzen. Da der event 310
* nicht in diesem FuBa aufgerufen wird, sondern im event 1797, muss
* der Wert über das 'globale Gedächtnis' einer geeigneten Funktions-
* gruppe übertragen werden.
* get the sorting table out of the global memory
  CALL FUNCTION 'FKK_DUNNING_PARAMETER_GET'
    TABLES
      t_sorttab = sorttab.

************ Hier beginnt die Verarbeitung *******************
* Convert interval list L_GPART and L_VKONT into ranges
* (The ranges will be used below for selection)
  DATA: l_rt_gpart LIKE fkkr_gpart OCCURS 10 WITH HEADER LINE.
  DATA: l_rt_vkont LIKE fkkr_vkont OCCURS 10 WITH HEADER LINE.
  IF h_object = 'GPART'.
    LOOP AT l_gpart.
      MOVE-CORRESPONDING l_gpart TO l_rt_gpart.
      l_rt_gpart-sign = 'I'.
      l_rt_gpart-option = 'BT'.
      APPEND l_rt_gpart.
    ENDLOOP.
    LOOP AT l_vkont.
      MOVE-CORRESPONDING l_vkont TO l_rt_vkont.
      l_rt_vkont-sign = 'I'.
      IF NOT l_vkont-high IS INITIAL.
        l_rt_vkont-option = 'BT'.
      ELSE.
        l_rt_vkont-option = 'EQ'.
      ENDIF.
      APPEND l_rt_vkont.
    ENDLOOP.
*   VKONT space for contact account overlapping dunnings
    DESCRIBE TABLE l_rt_vkont LINES lin.
    IF lin > 0.
      CLEAR l_rt_vkont.
      l_rt_vkont-sign = 'I'.
      l_rt_vkont-option = 'BT'.
      APPEND l_rt_vkont.
    ENDIF.
  ELSE.
    IF h_object = 'VKONT'.
      LOOP AT l_vkont.
        MOVE-CORRESPONDING l_vkont TO l_rt_vkont.
        l_rt_vkont-sign = 'I'.
        l_rt_vkont-option = 'BT'.
        APPEND l_rt_vkont.
      ENDLOOP.
*     VKONT space for contact account overlapping dunnings
      DESCRIBE TABLE l_rt_vkont LINES lin.
      IF lin > 0 AND f_add_space = 'X'.
        CLEAR l_rt_vkont.
        l_rt_vkont-sign = 'I'.
        l_rt_vkont-option = 'BT'.
        APPEND l_rt_vkont.
        CLEAR f_add_space.   " SPACE only with the first interval
      ENDIF.
      LOOP AT l_gpart.
        MOVE-CORRESPONDING l_gpart TO l_rt_gpart.
        l_rt_gpart-sign = 'I'.
        IF NOT l_gpart-high IS INITIAL.
          l_rt_gpart-option = 'BT'.
        ELSE.
          l_rt_gpart-option = 'EQ'.
        ENDIF.
        APPEND l_rt_gpart.
      ENDLOOP.
    ENDIF.
  ENDIF.
** In vertragskontouebergreifenden Mahnungen bleibt das Feld
** VKONT im Mahnkopf leer. Damit diese Mahnköpfe bei der Selektion aus
** FKKMAKO in jedem Fall erfasst werden, (auch wenn im Mahnvorschlgslauf
** eine Einschränkung auf Vertragskonten eingegeben wurde und es damit
** mindestens eine Zeile in l_vkont gibt), wird eine Zeile in der
** Rangetab mit dem initialen Wert für VKONT gebraucht:
* Man kann es aber auch anders sehen und sagen, wenn Vertragskonto-
* Spezifikationen vorliegen, sollen die vertragskontouebergreifenden
* Mahnungen nicht selektiert werden (=> wieder ausgesternt!)
* VKONT SPACE has been added again! See the note 1173866
*  DESCRIBE TABLE l_rt_vkont LINES lin.
*  IF lin > 0.
*    CLEAR l_rt_vkont.
*    l_rt_vkont-sign = 'I'.
*    l_rt_vkont-option = 'BT'.
*    APPEND l_rt_vkont.
*  ENDIF.

** process dunning proposals
*  CLEAR count_dunnings.
*  CLEAR success_count.
*  CLEAR error_count.
*
** Messages with EXCEPTIONS ERROR_MESSAGE should not appear in joblog
*  CALL FUNCTION 'BP_SET_MSG_HANDLING'
*    EXPORTING
*      handlingtype         = btc_suppress_msgs_on_handler
*    EXCEPTIONS
*      invalid_handlingtype = 1
*      setting_failed       = 2
*      OTHERS               = 3.
*
*  PERFORM get_next_mako TABLES l_rt_gpart l_rt_vkont
*                        USING i_low i_high
*                              laufd laufi
*                              h_fkk_mad_mahn
*                        CHANGING lv_mako_active
*                                 count_dunnings
*                                 success_count
*                                 error_count.

*-die zum aktuellen Mahnlauf und zum aktuellen Intervall gehörenden----
*-Mahnkoepfe besorgen--------------------------------------------------
  IF h_fkk_mad_mahn-xrelea IS INITIAL.
    SELECT * FROM fkkmako INTO TABLE akt_fkkmako
            WHERE laufd = laufd
            AND   laufi = laufi
            AND   gpart IN l_rt_gpart
            AND   vkont IN l_rt_vkont
            AND   mdrkd = '00000000'     "nur noch nicht gedruckte
            AND   xmsto = ' '            " nur nicht storniert
            AND   cologrp IN rng_cologrp " scale out
            ORDER BY (sorttab).
*   Delete not released dunning notices
    DELETE akt_fkkmako WHERE relea EQ 'X'.
    IF sy-subrc = 0.
      CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
        EXPORTING
          i_msgty                  = 'W'
          i_msgid                  = '>W'
          i_msgno                  = '026'
          i_msgv1                  = laufd
          i_msgv2                  = laufi
          i_msgv3                  = space
          i_msgv4                  = space
          i_probclass_this_message = '4'
        CHANGING
          i_desired_probclass      = para_0300-probclass.
    ENDIF.

  ELSE.
    SELECT * FROM fkkmako INTO TABLE akt_fkkmako
          WHERE gpart   IN l_rt_gpart
          AND   vkont   IN l_rt_vkont
          AND   mdrkd    = '00000000'
          AND   xmsto    = ' '
          AND   limited  = 'X'
          AND   relea    = ' '
          AND   reldate NE '00000000'
          AND   cologrp IN rng_cologrp " scale out
    ORDER BY (sorttab).
  ENDIF.


  CLEAR: f_skip, f_leave, f_post.

************************************************************************
  CLEAR count_dunnings.
  CLEAR success_count.
  CLEAR error_count.

* Messages with EXCEPTIONS ERROR_MESSAGE should not appear in joblog
  CALL FUNCTION 'BP_SET_MSG_HANDLING'
    EXPORTING
      handlingtype         = btc_suppress_msgs_on_handler
    EXCEPTIONS
      invalid_handlingtype = 1
      setting_failed       = 2
      OTHERS               = 3.

* Prepare for BW Delta Queue
  CALL FUNCTION 'FKK_BWDUN_ACTIVE_CHECK'
    CHANGING
      ev_mako_active = lv_mako_active.

  IF NOT lv_mako_active IS INITIAL AND
    i_basics-status-xsimu IS INITIAL.                                 "Note 2378213
    IF h_object EQ 'GPART'.
      MOVE '1' TO lv_inttp.
    ELSE.
      MOVE '2' TO lv_inttp.
    ENDIF.
    IF h_fkk_mad_mahn-xrelea IS INITIAL.
*     Only one dunning proposal run (laufd/laufi) is in process
      MOVE: laufd TO lv_laufdi-laufd,
            laufi TO lv_laufdi-laufi.
      APPEND lv_laufdi TO lt_laufdi.
    ELSE.
*     For 'dunning notices from release procedure' > 1 dunning proposal runs are possible
      LOOP AT akt_fkkmako ASSIGNING <fkkmako>.
        CHECK <fkkmako>-laufd NE lv_laufdi-laufd OR
              <fkkmako>-laufi NE lv_laufdi-laufi.
        MOVE-CORRESPONDING <fkkmako> TO lv_laufdi.
        COLLECT lv_laufdi INTO lt_laufdi.
      ENDLOOP.
    ENDIF.

    IF NOT akt_fkkmako[] IS INITIAL.
      CALL FUNCTION 'FKK_BWDUN_DELTA_QUEUE_PREP'
        EXPORTING
          it_laufdi = lt_laufdi
          iv_intlo  = i_low
          iv_inthi  = i_high
          iv_inttp  = lv_inttp.
    ENDIF.
  ENDIF.


  CALL FUNCTION 'FKKMACNT_INIT'
    EXPORTING
      i_aktyp = i_basics-runkey-aktyp
    EXCEPTIONS
      OTHERS  = 0.

*------- ... for optimized database access
  lo_opt           = cl_fkk_optimization_settings=>get_instance( ).
  lv_activ_bp_buf  = lo_opt->is_active( cl_fkk_optimization_settings=>cc_fica_dunnact_prefetch_bp ).
  lv_activ_vkp_buf = lo_opt->is_active( cl_fkk_optimization_settings=>cc_fica_dunnact_prefetch_ca ).

  IF lv_activ_bp_buf = 'X'.
    PERFORM get_bupa_prepare.
  ENDIF.

  IF lv_activ_vkp_buf = 'X'.
    PERFORM get_contracc_prepare.
  ENDIF.

  LOOP AT akt_fkkmako ASSIGNING <fkkmako>.

    count_dunnings = count_dunnings + 1.
    h_error_local  = space.

*--------------------------------------------------------------------*
*   For Situation Handling
*--------------------------------------------------------------------*
    CALL FUNCTION 'FKK_SITUATION_SET_APPDATA'
      EXPORTING
        iv_bukrs = <fkkmako>-stdbk
        iv_gpart = <fkkmako>-gpart
        iv_vkont = <fkkmako>-vkont.
*--------------------------------------------------------------------*

    CLEAR l_objkey.
    l_objkey(8)    = <fkkmako>-laufd.
    l_objkey+8(6)  = <fkkmako>-laufi.
    l_objkey+14(10) = <fkkmako>-gpart.
    l_objkey+24(12) = <fkkmako>-vkont.
    l_objkey+36(6)  = <fkkmako>-mazae.
*    CALL FUNCTION 'EMMA_LOG_BUS_OBJECT_OPEN'
*      EXPORTING
*        iv_tcode   = 'FPVB'
*        iv_objtype = 'CA_DUNNING'
*        iv_objkey  = l_objkey.
    CALL FUNCTION 'FKK_AKTIV2_EMMA_REG_BUS_OBJ'
      EXPORTING
        i_bparea           = 'DUNN'
        i_bpcode           = 'DUNNACT'
        i_main_bus_objtype = 'CA_DUNNING'
        i_main_bus_objkey  = l_objkey.


*   Look for single GPARTs or VKONTs which have been locked
    IF h_object = 'GPART'.
      READ TABLE t_gpart_enq WITH KEY low = <fkkmako>-gpart.
      IF sy-subrc = 0.
*       Current business partner is locked and has to be skipped

        CLEAR lt_fimsg.
        APPEND VALUE #( msgty = 'W' msgid = '>W' msgno = '331' msgv1 = <fkkmako>-gpart msgpr = '1' ) TO lt_fimsg.
        APPEND VALUE #( msgty = 'E' msgid = '>W' msgno = '005' msgpr = '1' ) TO lt_fimsg.

        PERFORM log_cloud TABLES lt_fimsg.
        PERFORM log_300   TABLES lt_fimsg.

*       collect for final lap
        gs_enqtab_gp-gpart = <fkkmako>-gpart.
        APPEND gs_enqtab_gp TO gt_enqtab_gp.
*       Go to next dunning header
        CONTINUE.          " Next entry LOOP AT akt_fkkmako
      ENDIF.
    ELSE.                " i_basics-tech-object = 'VKONT'
      READ TABLE t_vkont_enq WITH KEY low = <fkkmako>-vkont.
      IF sy-subrc = 0.
*       Current contract account is locked and has to be skipped

        CLEAR lt_fimsg.
        APPEND VALUE #( msgty = 'W' msgid = '>W' msgno = '004' msgv1 = <fkkmako>-vkont msgpr = '1' ) TO lt_fimsg.
        APPEND VALUE #( msgty = 'E' msgid = '>W' msgno = '005' msgpr = '1' ) TO lt_fimsg.

        PERFORM log_cloud TABLES lt_fimsg.
        PERFORM log_300   TABLES lt_fimsg.

*       collect for final lap
        gs_enqtab_vk-vkont = <fkkmako>-vkont.
        APPEND gs_enqtab_vk TO gt_enqtab_vk.
*       Go to next dunning header
        CONTINUE.          " Next entry LOOP AT akt_fkkmako
      ENDIF.
*     Where-used for messages
      SET EXTENDED CHECK OFF.
      IF 0 = 1. MESSAGE: i373(>6), e331(>w), e004(>w), e005(>w). ENDIF.
      SET EXTENDED CHECK ON.
    ENDIF.

********************************************************************
**     To avoid unnecessary enqueue/dequeue on the same BP or CA
*    DATA:
*          l_old_gpart LIKE fkkmako-gpart,
*          l_old_vkont LIKE fkkmako-vkont,
*          l_old_opbuk LIKE fkkmako-opbuk.
**       no enqueue/dequeue on the same BP as in previous loop
*    IF  <fkkmako>-gpart NE l_old_gpart.
*      IF  NOT l_old_gpart IS INITIAL.
**           dequeue old_gpart
*        PERFORM unlock_gpart USING l_old_gpart
*                                   l_old_opbuk.
*        CLEAR l_old_gpart.
*      ENDIF.
**         enqueue new BP
*      PERFORM lock_gpart USING      <fkkmako>-gpart
*                                    <fkkmako>-opbuk
*                         CHANGING   h_error_local.
*      IF h_error_local = 'X'.
*        PERFORM log_output.
*        f_skip = 'X'.
*        CLEAR h_error_local.
*        CONTINUE.
*      ENDIF.
*    ENDIF.
*
**       no enqueue/dequeue on the same CA as in previous loop
*    IF <fkkmako>-vkont NE l_old_vkont.
*      IF NOT l_old_vkont IS INITIAL.
**           dequeue old_vkont
*        PERFORM unlock_vkont USING l_old_vkont
*                                   l_old_opbuk.
*        CLEAR l_old_vkont.
*      ENDIF.
*      IF NOT <fkkmako>-vkont IS INITIAL.
**           enqueue new_vkont
*        PERFORM lock_vkont USING    <fkkmako>-vkont
*                                    <fkkmako>-opbuk
*                          CHANGING  h_error_local.
*        IF h_error_local = 'X'.
*          PERFORM unlock_gpart USING <fkkmako>-gpart
*                                     <fkkmako>-opbuk.
*          PERFORM log_output.
*          f_skip = 'X'.
*          CLEAR h_error_local.
*          CONTINUE.
*        ENDIF.
*      ENDIF.
*    ENDIF.
*       store business partner, account, company code for next loop
*    l_old_gpart = <fkkmako>-gpart.
*    l_old_vkont = <fkkmako>-vkont.
*    l_old_opbuk = <fkkmako>-opbuk.

************************************************************************
*-Zeitpunkt 0330
*-Call of function modules for the new mako entry----------------------
    PERFORM exe_func_modules_0330 CHANGING h_error_local.
*-if error occurs ignore further processing, log_output----------------
    IF h_error_local = 'X'.
      ADD 1 TO error_count.
      PERFORM log_output.
      f_skip = 'X'.
      CLEAR h_error_local.
      CONTINUE.
    ENDIF.

************************************************************************
*-FKKMAZE
*-Get all MAZE entrys for the current MAKO-----------------------------
    REFRESH i_fkkmaze.
    CALL FUNCTION 'FKK_DB_FKKMAZE_FORALL_FKKMAKO'
      EXPORTING
        x_laufd        = <fkkmako>-laufd
        x_laufi        = <fkkmako>-laufi
        x_gpart        = <fkkmako>-gpart
        x_vkont        = <fkkmako>-vkont
        x_mazae        = <fkkmako>-mazae
        x_xinfo        = 'X'
      TABLES
        yt_fkkmaze     = i_fkkmaze
        yt_fkkmareduct = i_fkkmareduct
      EXCEPTIONS
        not_found      = 1
        OTHERS         = 2.
*-There are entrys for akt_fkkmako-------------------------------------
    IF sy-subrc = 0.
*-Get all aktivities from fkkmakt historie-----------------------------
      SELECT * FROM  fkkmactivities INTO TABLE i_fkkmactivities
           WHERE  laufd       = <fkkmako>-laufd
           AND    laufi       = <fkkmako>-laufi
           AND    gpart       = <fkkmako>-gpart
           AND    vkont       = <fkkmako>-vkont
           AND    mazae       = <fkkmako>-mazae.

      SELECT * FROM  fkkmakt INTO TABLE i_fkkmakt  "In standard dunning no entries should be in FKKMAKT
           WHERE  laufd       = <fkkmako>-laufd
           AND    laufi       = <fkkmako>-laufi
           AND    gpart       = <fkkmako>-gpart
           AND    vkont       = <fkkmako>-vkont
           AND    mazae       = <fkkmako>-mazae.

*-Call of Function modules for the complete dunning data for mako------
      PERFORM exe_func_modules_0340 CHANGING h_error_local.
*-if error occurs ignore further processing, log_output----------------
      IF h_error_local = 'X'.
        ADD 1 TO error_count.
        PERFORM log_output.
        f_skip = 'X'.
        CLEAR h_error_local.
        CONTINUE.
      ENDIF.

      IF NOT <fkkmako>-step IS INITIAL.
        CALL FUNCTION 'FKK_GET_TFK047U'
          EXPORTING
            i_step          = <fkkmako>-step
          IMPORTING
            e_tfk047u       = l_tfk047u
          EXCEPTIONS
            not_found       = 1
            parameter_error = 2
            OTHERS          = 3.
        IF sy-subrc <> 0.
          MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                  WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
          PERFORM rollback_work. CONTINUE.
        ELSE.
          MOVE l_tfk047u-intfirst TO l_intfirst.
        ENDIF.

      ELSE.
*     Get dunning level customizing
        CALL FUNCTION 'FKK_GET_TFK047'
          EXPORTING
            i_mahnv   = <fkkmako>-mahnv
            i_mahns   = <fkkmako>-mahns
          IMPORTING
            e_tfk047b = l_tfk047b
          EXCEPTIONS
            OTHERS    = 3.
        IF sy-subrc <> 0.
          MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                  WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
          PERFORM rollback_work. CONTINUE.
        ELSE.
          MOVE l_tfk047b-intfirst TO l_intfirst.
        ENDIF.
      ENDIF.

*     Process all released dunning proposals.
      IF NOT h_fkk_mad_mahn-xrelea IS INITIAL.
*       Take over AUSDT and write processed dunning header keys into application log
        MOVE <fkkmako>-ausdt TO para_0300-ausdt.
        CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
          EXPORTING
            i_msgty                  = 'I'
            i_msgid                  = '>W'
            i_msgno                  = '030'
            i_msgv1                  = <fkkmako>-laufd
            i_msgv2                  = <fkkmako>-laufi
            i_msgv3                  = <fkkmako>-gpart
            i_msgv4                  = <fkkmako>-mazae
            i_probclass_this_message = '1'
          CHANGING
            i_desired_probclass      = para_0300-probclass.
      ENDIF.

      REFRESH i_dunning_int.
      IF l_intfirst = 'X'.
*       NEW possibility: Interest BEFORE charges!
*       Calculating and posting the interest
        PERFORM init_mass_post.
        PERFORM exe_func_modules_0370 CHANGING h_error_local.
        IF NOT l_tfk047b-newdc IS INITIAL OR NOT l_tfk047u-newdc IS INITIAL.
          PERFORM set_opsta_interest_doc.
        ENDIF.
        PERFORM mass_post_interest CHANGING <fkkmako>-mibel h_error_local.
        PERFORM exe_func_modules_0380 CHANGING h_error_local.
*       If error occurs ignore further processing, log_output
        IF h_error_local = 'X'.
          ADD 1 TO error_count.
          PERFORM rollback_work.
          CONTINUE.
        ENDIF.
        PERFORM interest_doc_memory_set.
      ENDIF.

*     Calculate and post charge 1
      PERFORM init_mass_post.
      PERFORM exe_func_modules_0360 CHANGING h_error_local.
      IF NOT l_tfk047b-newdc IS INITIAL OR NOT l_tfk047u-newdc IS INITIAL.
        LOOP AT i_fkkop INTO wa_fkkop.
*         " New documents are without repetitions -> OPSTA = 001
          MOVE '001' TO wa_fkkop-opsta.
          MODIFY i_fkkop FROM wa_fkkop TRANSPORTING opsta.
        ENDLOOP.
      ENDIF.
      PERFORM mass_post CHANGING <fkkmako>-mg1bl h_error_local.
*     If error occurs ignore further processing, log_output
      IF h_error_local = 'X'.
        ADD 1 TO error_count.
        PERFORM rollback_work.
        CONTINUE.
      ENDIF.
*     Calculate and post charge 2
      PERFORM init_mass_post.
      PERFORM exe_func_modules_0361 CHANGING h_error_local.
      IF NOT l_tfk047b-newdc IS INITIAL OR NOT l_tfk047u-newdc IS INITIAL.
        LOOP AT i_fkkop INTO wa_fkkop.
*         " New documents are without repetitions -> OPSTA = 001
          MOVE '001' TO wa_fkkop-opsta.
          MODIFY i_fkkop FROM wa_fkkop TRANSPORTING opsta.
        ENDLOOP.
      ENDIF.
      PERFORM mass_post CHANGING <fkkmako>-mg2bl h_error_local.
*     If error occurs ignore further processing, log_output
      IF h_error_local = 'X'.
        ADD 1 TO error_count.
        PERFORM rollback_work.
        CONTINUE.
      ENDIF.
*     Calculate and post charge 3
      PERFORM init_mass_post.
      PERFORM exe_func_modules_0362 CHANGING h_error_local.
      IF NOT l_tfk047b-newdc IS INITIAL OR NOT l_tfk047u-newdc IS INITIAL.
        LOOP AT i_fkkop INTO wa_fkkop.
*         " New documents are without repetitions -> OPSTA = 001
          MOVE '001' TO wa_fkkop-opsta.
          MODIFY i_fkkop FROM wa_fkkop TRANSPORTING opsta.
        ENDLOOP.
      ENDIF.
      PERFORM mass_post CHANGING <fkkmako>-mg3bl h_error_local.
*     If error occurs ignore further processing, log_output
      IF h_error_local = 'X'.
        ADD 1 TO error_count.
        PERFORM rollback_work.
        CONTINUE.
      ENDIF.
      IF l_intfirst = ' '.
*       Old and normal version: calculate and post interest after charge
*       Calculating and posting the interest
        PERFORM init_mass_post.
        PERFORM exe_func_modules_0370 CHANGING h_error_local.
        IF NOT l_tfk047b-newdc IS INITIAL OR NOT l_tfk047u-newdc IS INITIAL.
          PERFORM set_opsta_interest_doc.
        ENDIF.
        PERFORM mass_post_interest CHANGING <fkkmako>-mibel h_error_local.
        PERFORM exe_func_modules_0380 CHANGING h_error_local.
*       If error occurs ignore further processing, log_output
        IF h_error_local = 'X'.
          ADD 1 TO error_count.
          PERFORM rollback_work.
          CONTINUE.
        ENDIF.
      ELSE.
        PERFORM interest_doc_memory_get.
      ENDIF.

*     Create dunning lines for new documents
      IF NOT l_tfk047b-newdc IS INITIAL OR NOT l_tfk047u-newdc IS INITIAL.
        PERFORM create_dunning_lines_new_doc.
      ENDIF.

      IF cl_fica_dcm=>dcm_is_active( ) = abap_true.
        CALL FUNCTION 'FKK_DCM_UPDATE_DEBT_SET'
          EXPORTING
            i_dunning_header  = <fkkmako>
            i_dunning_items   = i_fkkmaze[]
            i_simulation_mode = i_basics-status-xsimu
            i_problem_class   = para_0300-probclass
            i_indexserver     = h_indexserver
          IMPORTING
            e_error           = h_error_local.

        IF h_error_local = 'X'.
          ADD 1 TO error_count.
          PERFORM rollback_work.
          CONTINUE.
        ENDIF.
      ENDIF.


*     Dunning acitvities
      PERFORM exe_func_modules_0350 TABLES   t_fbstab_0351
                                    CHANGING h_error_local.
      IF h_error_local = 'X'.
        ADD 1 TO error_count.
        PERFORM rollback_work.
        CONTINUE.
      ENDIF.
************************************************************************
*-UPDATE
      PERFORM add_update_buffer.
      PERFORM update_dfkkop.
      ADD 1 TO success_count.
      PERFORM mass_update_from_buffer.
* An dieser Stelle muss ein COMMIT durchgeführt werden, um bei einem
* auftretenden Fehler eine Diskrepanz zwischen Buchungen und Einträgen
* in der Spool zu vermeiden.
      COMMIT WORK.

      IF NOT lv_mako_active IS INITIAL AND <fkkmako>-xinfo IS INITIAL.
        CLEAR: lv_error, lt_message.
        DELETE u_fkkmaze WHERE NOT xinfo IS INITIAL.  "No info items in BW
        CALL FUNCTION 'FKK_BWDUN_DELTA_QUEUE_UPDATE'
          EXPORTING
            iv_xsimu          = i_basics-status-xsimu
            iv_xcommit        = 'X'
            iv_xlast          = ' '
            it_fkkmako        = u_fkkmako[]
            it_fkkmaze        = u_fkkmaze[]
            it_fkkmactivities = u_fkkmactivities[]
          IMPORTING
            ev_error          = lv_error
            et_message        = lt_message.

        IF NOT lv_error IS INITIAL.
          LOOP AT lt_message INTO lv_message.
            CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
              EXPORTING
                i_msgty                  = 'W'
                i_msgid                  = lv_message-msgid
                i_msgno                  = lv_message-msgno
                i_msgv1                  = lv_message-msgv1
                i_msgv2                  = lv_message-msgv2
                i_msgv3                  = lv_message-msgv3
                i_msgv4                  = lv_message-msgv4
                i_probclass_this_message = '2'.
          ENDLOOP.
        ENDIF.
      ENDIF.

      PERFORM flush_update_buffer.
    ENDIF.

    CALL FUNCTION 'FKK_AKTIV2_EMMA_UNREG_BUS_OBJ'
      EXPORTING
        i_ma_desired_probclass = para_0300-probclass
        i_emma_priority        = '4'.

*-endloop akt_fkkmako--------------------------------------------------
  ENDLOOP.

* reset the msg handling flag
  CALL FUNCTION 'BP_SET_MSG_HANDLING'
    EXPORTING
      handlingtype         = btc_show_msgs_on_handler
    EXCEPTIONS
      invalid_handlingtype = 1
      setting_failed       = 2
      OTHERS               = 3.

**********************************************************************
**-UNLOCK
**-unlock vkont/gpart in update mode-----------------------------------
*  PERFORM unlock_gpart USING akt_fkkmako-gpart
*                             akt_fkkmako-opbuk.
*  IF NOT akt_fkkmako-vkont IS INITIAL.
*    PERFORM unlock_vkont USING akt_fkkmako-vkont
*                               akt_fkkmako-opbuk.
*  ENDIF.

************************************************************************

*  CALL FUNCTION 'EMMA_LOG_BUS_OBJECT_CLOSE'
*    EXPORTING
*      iv_tcode   = 'FPVB'
*      iv_objtype = 'CA_DUNNING'.

  PERFORM log_output.

*-Mass-Update Dunning History from akt_fkkmako, i_fkkmaze--------------
*-Mass-Update Aktivities from i_fkkmakt--------------------------------
  PERFORM mass_update_from_buffer.

*-call of function modules at the end of the dunning run---------------
*-> event 320 wird im event 1798 aufgerufen, da dieser nur einmal pro
*-> Job prozessiert werden soll.
* PERFORM EXE_FUNC_MODULES_0320 CHANGING H_ERROR_GLOBAL.

*-Update fkkmahnv------------------------------------------------------
* IF H_ERROR_LOCAL = 'X'. PERFORM ROLLBACK_WORK. EXIT. ENDIF.
* if h_error_local = 'X'. h_error_global = 'X'. endif.

************************************************************************
*-Fuers Protokoll
  c_test_num    = count_dunnings.
  c_success_num = success_count.
  c_error_num   = error_count.

  MOVE count_dunnings TO l_value.
  CALL FUNCTION 'FKKMACNT_ADD_COUNTER'
    EXPORTING
      i_countid = '01'
      i_value   = l_value.
  MOVE success_count TO l_value.
  CALL FUNCTION 'FKKMACNT_ADD_COUNTER'
    EXPORTING
      i_countid = '02'
      i_value   = l_value.
  MOVE error_count TO l_value.
  CALL FUNCTION 'FKKMACNT_ADD_COUNTER'
    EXPORTING
      i_countid = '03'
      i_value   = l_value.

* After each packet do a commit, thus one will
* be able to determine the commit intervall via
* the limit parameters from the technical settings.
  COMMIT WORK.

  IF NOT lv_mako_active IS INITIAL.
    CLEAR: lv_error, lt_message.
    CALL FUNCTION 'FKK_BWDUN_DELTA_QUEUE_UPDATE'
      EXPORTING
        iv_xsimu   = i_basics-status-xsimu
        iv_xcommit = 'X'
        iv_xlast   = 'X'
      IMPORTING
        ev_error   = lv_error
        et_message = lt_message.

    IF NOT lv_error IS INITIAL.
      LOOP AT lt_message INTO lv_message.
        CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
          EXPORTING
            i_msgty                  = 'W'
            i_msgid                  = lv_message-msgid
            i_msgno                  = lv_message-msgno
            i_msgv1                  = lv_message-msgv1
            i_msgv2                  = lv_message-msgv2
            i_msgv3                  = lv_message-msgv3
            i_msgv4                  = lv_message-msgv4
            i_probclass_this_message = '2'.
      ENDLOOP.
    ENDIF.
  ENDIF.

* Dequeue GPART / VKONT intervals
  CALL FUNCTION 'FKK_ENQ_INTERVAL_SET'
    EXPORTING
      i_dequeue_old_locks = 'X'.

* Get the full counter table for the present interval
  CALL FUNCTION 'FKKMACNT_GET'
    TABLES
      et_fkk_mass_act_count = t_counter.

* export enqueued GPART / VKONT for final lap processing
*  IF  H_JOBS                 GT 1
  IF gv_final_lap           EQ space.
    CASE h_object.
      WHEN 'GPART'.
        CALL FUNCTION 'FKK_FINLAP_EXPORT'
          EXPORTING
            i_basics     = i_basics
            i_runkey     = h_runkey
            i_jobno      = h_jobno
            i_jobno_long = h_jobno_long
            it_gpart     = gt_enqtab_gp.
      WHEN 'VKONT'.
        CALL FUNCTION 'FKK_FINLAP_EXPORT'
          EXPORTING
            i_basics     = i_basics
            i_runkey     = h_runkey
            i_jobno      = h_jobno
            i_jobno_long = h_jobno_long
            it_vkont     = gt_enqtab_vk.
    ENDCASE.
  ENDIF.

* set preliminiary counters in global fields, may be changed in FINAL_LAP
  gv_rfdt_test_num    = c_test_num.
  gv_rfdt_success_num = c_success_num.
  gv_rfdt_error_num   = c_error_num.
  gt_rfdt_counter[]   = t_counter[].

* ...test, if final lap is to be processed now
  IF gv_final_lap IS INITIAL.
    PERFORM final_lap USING h_runkey i_basics.
  ENDIF.

  CONSTANTS: lc_feature_toggle_id TYPE sftgl_ft_id VALUE 'FICAPBLDUNNING'.
  DATA: lv_toggle_on TYPE abap_bool.

  IF ( cl_feature_toggle=>is_defined( lc_feature_toggle_id ) = abap_true ).
    IF ( cl_feature_toggle=>is_active( lc_feature_toggle_id ) = abap_true ).
      lv_toggle_on = abap_true.
    ENDIF.
  ENDIF.

  IF lv_toggle_on = abap_true.
    cl_fkk_pbl_dunning=>get_instance( )->enrich_paytform_by_pbl( IMPORTING et_msg = lt_msg ).
    LOOP AT lt_msg INTO DATA(ls_msg).
      CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
        EXPORTING
          i_msgty                  = 'W'
          i_msgid                  = ls_msg-msgid
          i_msgno                  = ls_msg-msgno
          i_msgv1                  = ls_msg-msgv1
          i_msgv2                  = ls_msg-msgv2
          i_msgv3                  = ls_msg-msgv3
          i_msgv4                  = ls_msg-msgv4
          i_probclass_this_message = '2'.
    ENDLOOP.
  ENDIF.

* ...return counters after final lap to export counters (C_*)
  c_test_num    = gv_rfdt_test_num.
  c_success_num = gv_rfdt_success_num.
  c_error_num   = gv_rfdt_error_num.
  t_counter[]   = gt_rfdt_counter[].

ENDFUNCTION.
