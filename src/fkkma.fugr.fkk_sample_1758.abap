FUNCTION fkk_sample_1758.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(I_LOW) TYPE  C
*"     VALUE(I_HIGH) TYPE  C
*"     REFERENCE(I_FKKCOCC) LIKE  FKKCOCC STRUCTURE  FKKCOCC OPTIONAL
*"     REFERENCE(I_FKK_PROT) LIKE  FKKPROT STRUCTURE  FKKPROT OPTIONAL
*"     REFERENCE(I_BASICS) TYPE  FKK_MAD_BASICS OPTIONAL
*"  TABLES
*"      T_COUNTER STRUCTURE  FKK_MASS_ACT_COUNT
*"  CHANGING
*"     VALUE(C_TEST_NUM) TYPE  I
*"     VALUE(C_SUCCESS_NUM) TYPE  I
*"----------------------------------------------------------------------
*

  DATA:
    h_applk TYPE applk_kk,
    h_mdrkd TYPE mdrkd_kk.

  DATA t_tfk033d LIKE tfk033d.

* Freie Selektionen
  DATA tab_twhere TYPE rsds_twhere.
  DATA tab_where TYPE rsds_where.

* Fikey für Massenläufe
  DATA h_resob TYPE resob_kk.
  DATA h_resky TYPE resky_kk.
  DATA h_runkey TYPE fkk_mad_runkey.

*-Typkonvertierungsdata------------------------------------------------
  DATA: vkont_low LIKE fkkvk-vkont.
  DATA: vkont_high LIKE fkkvk-vkont.
  DATA: gpart_low LIKE fkkop-gpart.
  DATA: gpart_high LIKE fkkop-gpart.
  DATA: lv_mako_active TYPE xfeld,
        lt_fkkmako     TYPE fkkmako_t,
        lt_message     TYPE fkk_t_msg_text,
        lv_message     TYPE fkk_msg_text,
        lv_inttp       TYPE inttp_kk,
        lv_error       TYPE xfeld,
        lt_laufdi      TYPE fkkbwlaufdi_t,
        lv_laufdi      TYPE fkkbwlaufdi.

  DATA l_probclass LIKE i_basics-appllog-probclass.
  l_probclass = i_basics-appllog-probclass.

* set H_OBJECT rather early and never code on I_BASICS-TECH-OBJECT (which may be GPART_GRP and not GPART!)
* MAST / 1758 is not called with I_INDEXSERVER, but there may be common FORM-routines shared with MAHN / 1708 like
* FORM FINAL_LAP, which use H_OBJECT instead of I_BASICS-TECH-OBJECT => set H_OBJECT also here!
  h_object = i_basics-tech-object.

*-Neutrale Schnittstelle in Abhaengigkeit vom Paralleleisierungsobjekt-
*-ermitteln (Typkonvertierung)-----------------------------------------
  IF h_object = 'GPART'.
    gpart_low  = i_low.
    gpart_high = i_high.
    i_low      = gpart_low.
    i_high     = gpart_high.
  ELSE.
    IF h_object  = 'VKONT'.
      vkont_low  = i_low.
      vkont_high = i_high.
      i_low      = vkont_low.
      i_high     = vkont_high.
    ENDIF.
  ENDIF.
*-T_vkont/T_gpart in andere Struktur fuer FKK_DI_INTERVAL_INTERSECTION
*-umwandeln
  DATA: l_gpart LIKE igpart OCCURS 0 WITH HEADER LINE,
        l_vkont LIKE ivkont OCCURS 0 WITH HEADER LINE.
  DATA: wa_r_vkont TYPE fkkr_vkont.
  DATA: wa_r_gpart TYPE fkkr_gpart.

  LOOP AT i_basics-ranges-r_vkont INTO wa_r_vkont.
    MOVE-CORRESPONDING wa_r_vkont TO l_vkont.
    APPEND l_vkont.
  ENDLOOP.

  LOOP AT i_basics-ranges-r_gpart INTO wa_r_gpart.
    MOVE-CORRESPONDING wa_r_gpart TO l_gpart.
    APPEND l_gpart.
  ENDLOOP.

*-Schnittmenge eines Intervalls mit den Parametertabellen ermitteln
  CALL FUNCTION 'FKK_DI_INTERVAL_INTERSECTION'
    EXPORTING
      i_intlo  = i_low
      i_inthi  = i_high
      i_object = h_object
    TABLES
      t_gpart  = l_gpart
      t_vkont  = l_vkont
    EXCEPTIONS
      is_empty = 1
      OTHERS   = 2.

  CHECK sy-subrc = 0.

* Build ranges for selection
  DATA: l_rt_gpart LIKE fkkr_gpart OCCURS 10 WITH HEADER LINE.
  DATA: l_rt_vkont LIKE fkkr_vkont OCCURS 10 WITH HEADER LINE.
  LOOP AT l_gpart.
    l_rt_gpart-low = l_gpart-low.
    IF l_gpart-high IS INITIAL.               ">>Note 1837968
      l_rt_gpart-high = l_gpart-low.
    ELSE.
      l_rt_gpart-high = l_gpart-high.
    ENDIF.                                    "<<Note 1837968
    l_rt_gpart-sign = 'I'.
    l_rt_gpart-option = 'BT'.
    APPEND l_rt_gpart.
  ENDLOOP.
  LOOP AT l_vkont.
    l_rt_vkont-low = l_vkont-low.
    IF l_vkont-high IS INITIAL.               ">>Note 1837968
      l_rt_vkont-high = l_vkont-low.
    ELSE.
      l_rt_vkont-high = l_vkont-high.
    ENDIF.                                    "<<Note 1837968
    l_rt_vkont-sign = 'I'.
    l_rt_vkont-option = 'BT'.
    APPEND l_rt_vkont.
  ENDLOOP.


************************************************************************
*-I. Vorbereitende Taetigkeiten
  DATA: h_fkk_mad_mahn TYPE fkk_mad_mahn.

  CALL FUNCTION 'FKK_DUNNING_GET_PARA_ADDONS'
    EXPORTING
      i_aktyp   = i_basics-runkey-aktyp
      i_laufd   = i_basics-runkey-laufd
      i_laufi   = i_basics-runkey-laufi
    IMPORTING
      e_addons  = h_fkk_mad_mahn
      e_runkey  = h_runkey
    EXCEPTIONS
      not_found = 1
      OTHERS    = 2.
  IF sy-subrc <> 0.
    EXIT.
  ENDIF.
*-Applikation ermitteln------------------------------------------------
  CALL FUNCTION 'FKK_GET_APPLICATION'
    IMPORTING
      e_applk          = h_applk
    EXCEPTIONS
      no_appl_selected = 1
      OTHERS           = 2.

  IF sy-subrc <> 0.

    CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
      EXPORTING
        i_msgty                  = 'I'
        i_msgid                  = '>3'
        i_msgno                  = '211'
        i_msgv1                  = space
        i_msgv2                  = space
        i_msgv3                  = space
        i_msgv4                  = space
        i_probclass_this_message = '1'
      CHANGING
        i_desired_probclass      = l_probclass.
    IF 1 = 2. MESSAGE s211(>3). ENDIF.
    EXIT.
  ENDIF.

*--Check Posting Area
*--There are same checks in FM FKK_REVERSE_DUNNING_HIST_ENTRY, but pre-check here ensures only ONE message each interval is thrown and monitored
*--Otherwise, for each dunning history entry, a error is thrown and monitored
  CLEAR t_tfk033d.
  t_tfk033d-applk = h_applk.
  t_tfk033d-buber = '1050'.

  CALL FUNCTION 'FKK_ACCOUNT_DETERMINE'
    EXPORTING
      i_tfk033d           = t_tfk033d
    IMPORTING
      e_tfk033d           = t_tfk033d
    EXCEPTIONS
      error_in_input_data = 1
      OTHERS              = 3.
  IF sy-subrc <> 0.
    CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
      EXPORTING
        i_msgty                  = 'E'
        i_msgid                  = '>3'
        i_msgno                  = '268'
        i_msgv1                  = t_tfk033d-applk
        i_msgv2                  = t_tfk033d-buber
        i_msgv3                  = space
        i_msgv4                  = space
        i_probclass_this_message = '2'
      CHANGING
        i_desired_probclass      = l_probclass.

    IF 1 = 2. MESSAGE e268(>3). ENDIF.
    EXIT.
  ENDIF.

* Reservierungsobjekt für Abstimmschlüssel
  CALL FUNCTION 'FKK_AKTIV_GET_RESOB_FOR_AKTYP'
    EXPORTING
      i_aktyp = i_basics-runkey-aktyp
    IMPORTING
      e_resob = h_resob.

  h_resky = h_runkey.

*-Initialisierung------------------------------------------------------
  CLEAR akt_fkkmako.
  REFRESH akt_fkkmako.

  IF h_fkk_mad_mahn-xdpro IS INITIAL.
    h_mdrkd = '00000000'.
  ELSE.
    h_mdrkd = '99991231'.
  ENDIF.

  tab_where-tablename = 'FKKMAKO'.
  READ TABLE i_basics-freesel-t_where WITH KEY tab_where-tablename
       INTO tab_where.

*-die zum aktuellen Mahnlauf und zum aktuellen Intervall gehörenden----
*-Mahnkoepfe besorgen--------------------------------------------------
  IF h_fkk_mad_mahn-xrelea IS INITIAL.
    SELECT * FROM fkkmako INTO TABLE akt_fkkmako
            WHERE laufd = h_fkk_mad_mahn-laufd
            AND   laufi = h_fkk_mad_mahn-laufi
            AND   gpart IN l_rt_gpart
            AND   vkont IN l_rt_vkont
            AND   mdrkd BETWEEN '00000000' AND h_mdrkd
            AND   xmsto = ' '
            AND (tab_where-where_tab).
  ELSE.
    SELECT * FROM fkkmako INTO TABLE akt_fkkmako
      WHERE gpart IN l_rt_gpart
      AND   vkont IN l_rt_vkont
      AND   mdrkd EQ '00000000'
      AND   xmsto   = ' '
      AND   relea   = 'X'
      AND   reldate LT sy-datum.
  ENDIF.

* Prepare for BW delta queue if printed dunning notices are in selection criteria
* Release procedure concerns only dunning notices without MDRKD
  IF     h_fkk_mad_mahn-xrelea IS INITIAL AND
     NOT h_fkk_mad_mahn-xdpro  IS INITIAL.

    CALL FUNCTION 'FKK_BWDUN_ACTIVE_CHECK'
      CHANGING
        ev_mako_active = lv_mako_active.

    IF NOT lv_mako_active IS INITIAL.
      IF h_object EQ 'GPART'.
        MOVE '1' TO lv_inttp.
      ELSE.
        MOVE '2' TO lv_inttp.
      ENDIF.

      MOVE: h_fkk_mad_mahn-laufd TO lv_laufdi-laufd,
            h_fkk_mad_mahn-laufi TO lv_laufdi-laufi.
      APPEND lv_laufdi TO lt_laufdi.

      IF NOT akt_fkkmako[] IS INITIAL.
        CALL FUNCTION 'FKK_BWDUN_DELTA_QUEUE_PREP'
          EXPORTING
            it_laufdi = lt_laufdi
            iv_intlo  = i_low
            iv_inthi  = i_high
            iv_inttp  = lv_inttp.
      ENDIF.
    ENDIF.
  ENDIF.

  LOOP AT akt_fkkmako ASSIGNING <fkkmako>.
    ADD 1 TO c_test_num.
************************************************************************
*-Set Message-Based Situation App Data: Company Code, Business Partner and Contract Account
    CALL FUNCTION 'FKK_SITUATION_SET_APPDATA'
      EXPORTING
        iv_bukrs = <fkkmako>-stdbk
        iv_gpart = <fkkmako>-gpart
        iv_vkont = <fkkmako>-vkont.

*-FKKMAZE
*-Get all MAZE entrys for the current MAKO-----------------------------
    REFRESH i_fkkmaze.
    CALL FUNCTION 'FKK_DB_FKKMAZE_FORALL_FKKMAKO'
      EXPORTING
        x_laufd    = <fkkmako>-laufd
        x_laufi    = <fkkmako>-laufi
        x_gpart    = <fkkmako>-gpart
        x_vkont    = <fkkmako>-vkont
        x_mazae    = <fkkmako>-mazae
        x_xinfo    = 'X'
      TABLES
        yt_fkkmaze = i_fkkmaze
      EXCEPTIONS
        not_found  = 1
        OTHERS     = 2.

    CALL FUNCTION 'FKK_REVERSE_DUNNING_HIST_ENTRY'
      EXPORTING
        i_fkkmako  = <fkkmako>
        i_applk    = h_applk
        i_fikey    = i_basics-post-fikey
        i_resob    = h_resob
        i_resky    = h_resky
      TABLES
        it_fkkmaze = i_fkkmaze
      EXCEPTIONS
        not_found  = 1
        OTHERS     = 3.

    IF sy-subrc <> 0.
      IF NOT sy-msgty IS INITIAL AND NOT sy-msgno IS INITIAL.
*        mac_appl_log_msg
        CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
          EXPORTING
            i_msgty                  = 'E'
            i_msgid                  = sy-msgid
            i_msgno                  = sy-msgno
            i_msgv1                  = sy-msgv1
            i_msgv2                  = sy-msgv2
            i_msgv3                  = sy-msgv3
            i_msgv4                  = sy-msgv4
            i_probclass_this_message = '2'
          CHANGING
            i_desired_probclass      = l_probclass.
      ENDIF.

      CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
        EXPORTING
          i_msgty                  = 'W'
          i_msgid                  = '>3'
          i_msgno                  = '329'
          i_msgv1                  = <fkkmako>-laufd
          i_msgv2                  = <fkkmako>-laufi
          i_msgv3                  = <fkkmako>-gpart
          i_msgv4                  = <fkkmako>-vkont
          i_probclass_this_message = '2'
        CHANGING
          i_desired_probclass      = l_probclass.
      SET EXTENDED CHECK OFF.
      IF 1 = 2.  MESSAGE e329(>3). ENDIF.   " Where-used for message
      SET EXTENDED CHECK ON.
*     Rollback work for present dunning notice because error occurred
*     I don't know if this function module is neccessary:
      CALL FUNCTION 'FKK_ROLLBACK_POSTING_MEMORY'.
      ROLLBACK WORK.      " !
      CALL FUNCTION 'FKK_OPEN_ITEM_DEQUEUE'.
    ELSE.
* success message
      ADD 1 TO c_success_num.
      CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
        EXPORTING
          i_msgty                  = 'I'
          i_msgid                  = '>3'
          i_msgno                  = '267'
          i_msgv1                  = <fkkmako>-laufd
          i_msgv2                  = <fkkmako>-laufi
          i_msgv3                  = <fkkmako>-gpart
          i_msgv4                  = <fkkmako>-vkont
          i_probclass_this_message = '4'
        CHANGING
          i_desired_probclass      = l_probclass.
      IF 1 = 2.
        MESSAGE i267(>3) WITH <fkkmako>-laufd <fkkmako>-laufi
                              <fkkmako>-gpart <fkkmako>-vkont.
      ENDIF.
*     Do a commit for each dunning notice
      COMMIT WORK.        " !

*     BW update for printed dunning notice
      IF NOT <fkkmako>-mdrkd IS INITIAL AND
         NOT lv_mako_active  IS INITIAL.
        CLEAR: lv_error, lt_message, lt_fkkmako.
        MOVE 'X' TO <fkkmako>-xmsto.
        APPEND <fkkmako> TO lt_fkkmako.

        CALL FUNCTION 'FKK_BWDUN_DELTA_QUEUE_UPDATE'
          EXPORTING
            iv_xcommit = 'X'
            iv_xlast   = ' '
            it_fkkmako = lt_fkkmako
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

      CALL FUNCTION 'FKK_OPEN_ITEM_DEQUEUE'.
    ENDIF.

  ENDLOOP.


* BW update for the last package at the end of the interval
  IF NOT lv_mako_active IS INITIAL.
    CLEAR: lv_error, lt_message, lt_fkkmako.
    CALL FUNCTION 'FKK_BWDUN_DELTA_QUEUE_UPDATE'
      EXPORTING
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
ENDFUNCTION.
