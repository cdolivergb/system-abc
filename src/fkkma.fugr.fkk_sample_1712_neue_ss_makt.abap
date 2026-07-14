FUNCTION fkk_sample_1712_neue_ss_makt.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_LOW) TYPE  C
*"     VALUE(I_HIGH) TYPE  C
*"     REFERENCE(I_BASICS) TYPE  FKK_MAD_BASICS
*"  CHANGING
*"     VALUE(C_TEST_NUM) TYPE  I
*"     VALUE(C_SUCCESS_NUM) TYPE  I
*"----------------------------------------------------------------------

* No longer used. Coding has been copied into FKK_SAMPLE_1708
* on August 6, 2002 by GD

*  DATA g_interest_before_charge TYPE xfeld.
*  DATA: ko_cursor TYPE cursor,
*        curs_valid LIKE boole-boole,
*        h_applk LIKE tfkfbc-applk,
*        op_index LIKE sy-tabix,
*        dbcnt LIKE sy-dbcnt,
*        i_request_ok LIKE boole-boole,
*        i_comrq LIKE boole-boole,
*        lin TYPE p,
*        last_vkont LIKE fkkvkp-vkont,
*        belcnt TYPE i.
*  DATA l_tfk047b TYPE tfk047b.
*
** List of partners that could not be locked
*  DATA  t_gpart_enq LIKE igpart  OCCURS 0 WITH HEADER LINE.
** List of accounts that could not be locked
*  DATA  t_vkont_enq LIKE ivkont  OCCURS 0 WITH HEADER LINE.
*
**-Typkonvertierungsdata------------------------------------------------
*  DATA: vkont_low LIKE fkkvk-vkont.
*  DATA: vkont_high LIKE fkkvk-vkont.
*  DATA: gpart_low LIKE fkkop-gpart.
*  DATA: gpart_high LIKE fkkop-gpart.
*
*  DATA: i_fkkvkp LIKE fkkvkp OCCURS 0 WITH HEADER LINE.
*  DATA: count_dunnings TYPE p.
*  DATA: success_count TYPE p.
*  DATA: error_count TYPE p.
*
**-Echtaktivitaetenlauf
*  IF i_basics-status-xsimu = 'X'.
*    p_update = space.
*  ELSE.
*    p_update = 'X'.
*  ENDIF.
*
**-Neutrale Schnittstelle in Abhaengigkeit vom Paralleleisierungsobjekt-
**-ermitteln (Typkonvertierung)-----------------------------------------
*  IF i_basics-tech-object = 'GPART'.
*    gpart_low  = i_low.
*    gpart_high = i_high.
*    i_low      = gpart_low.
*    i_high     = gpart_high.
*  ELSE.
*    IF i_basics-tech-object = 'VKONT'.
*      vkont_low  = i_low.
*      vkont_high = i_high.
*      i_low      = vkont_low.
*      i_high     = vkont_high.
*    ENDIF.
*  ENDIF.
*
*  DATA: l_gpart LIKE igpart OCCURS 0 WITH HEADER LINE,
*        l_vkont LIKE ivkont OCCURS 0 WITH HEADER LINE.
*  DATA: wa_r_vkont TYPE fkkr_vkont.
*  DATA: wa_r_gpart TYPE fkkr_gpart.
*
**-Schnittmenge eines Intervalls mit den Parametertabellen ermitteln
*  CALL FUNCTION 'FKK_DI_INTERVAL_INTERSECTION'
*       EXPORTING
*            i_intlo  = i_low
*            i_inthi  = i_high
*            i_object = i_basics-tech-object  "StGr 12.07.00
*       TABLES
*            t_gpart  = l_gpart
*            t_vkont  = l_vkont
*       EXCEPTIONS
*            is_empty = 1
*            OTHERS   = 2.
** Wenn es in diesem Intervall nichts gibt, dann fertig
*  IF sy-subrc NE 0.
*    EXIT.             " Exit from function module
*  ENDIF.
*
************************************************************************
*
**-I. Vorbereitende Taetigkeiten
*
*  DATA: h_runkey TYPE fkk_mad_runkey.
*  DATA: h_fkk_mad_mahn TYPE fkk_mad_mahn.
** Build the runkey of the dunning activity run.
*  CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
*       EXPORTING
*            i_aktyp  = i_basics-runkey-aktyp
*            i_laufd  = i_basics-runkey-laufd
*            i_laufi  = i_basics-runkey-laufi
*       IMPORTING
*            e_runkey = h_runkey.
*
** Pick up add-on parameters
*  IMPORT addons TO h_fkk_mad_mahn FROM DATABASE rfdt(kk) ID h_runkey.
*  IF sy-subrc <> 0.
*    EXIT.
*  ENDIF.
** Build the runkey of the referenced dunning proposal run.
*  DATA h_runkey_proposalrun TYPE fkk_mad_runkey.
*  CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
*       EXPORTING
*            i_aktyp  = g_aktyp_dun_proposal_fica
*            i_laufd  = h_fkk_mad_mahn-laufd
*            i_laufi  = h_fkk_mad_mahn-laufi
*       IMPORTING
*            e_runkey = h_runkey_proposalrun.
** Read the general parameters of the referenced dunning proposal run:
** (It is assumed that dunning activity and proposal run have the
** same version of FKK_MAD_BASICS)
*  DATA l_basics_proposalrun TYPE fkk_mad_basics.
*  IMPORT basics TO l_basics_proposalrun FROM DATABASE rfdt(kk)
*                                        ID h_runkey_proposalrun.
** Build list of company codes when selections have been made
** (These company codes may be needed to set the interval locks
** via ENQUEUE_EFKKCLEGPI or ENQUEUE_EFKKCLEVKI.)
*  DATA l_buklist LIKE ibuktab OCCURS 0.
*  IF NOT l_basics_proposalrun-ranges-r_bukrs[] IS INITIAL.
*    CALL FUNCTION 'FKK_COMP_CODE_RANGE_RESOLVE'
*         TABLES
*              t_bukrange = l_basics_proposalrun-ranges-r_bukrs[]
*              t_buklist  = l_buklist
*         EXCEPTIONS
*              is_empty   = 1
*              OTHERS     = 2.
*    IF sy-subrc <> 0.
*      REFRESH l_buklist.
*    ENDIF.
*  ELSE.
*    REFRESH l_buklist.
*  ENDIF.
*
*  DATA l_skip_int TYPE xfeld.
** Enqueue all partial intervals
*  PERFORM enqueue_gpart_vkont TABLES   l_gpart     l_vkont
*                                       l_buklist
*                                       t_gpart_enq t_vkont_enq
*                              USING    i_basics-tech-object
*                                       h_runkey
*                              CHANGING l_skip_int.
*  IF l_skip_int = 'X'.
**   The interval I_LOW I_HIGH could not be locked
**   End processing interval I_LOW I_HIGH
*    EXIT.    " Exit from function module
*  ENDIF.
*
*  DATA: h_aktyp TYPE aktyp_kk ,
*        h_resob TYPE resob_kk ,
*        h_resky TYPE resky_kk .
*  PERFORM fill_parameter_for_sec USING    i_basics
*                                 CHANGING h_aktyp h_resob h_resky .
**-Applikation ermitteln------------------------------------------------
*  CALL FUNCTION 'FKK_GET_APPLICATION'
*       IMPORTING
*            e_applk          = para_0300-applk
*       EXCEPTIONS
*            no_appl_selected = 1
*            OTHERS           = 2.
*  IF sy-subrc <> 0.
*    mac_appl_log_msg 'I' '>3' '211'
*                 space space space space
*                 '4' i_basics-appllog-probclass.
*    SET EXTENDED CHECK OFF.
*    IF 1 = 2. MESSAGE s211(>3). ENDIF.
*    SET EXTENDED CHECK ON.
*    EXIT.
*  ENDIF.
*
**-Uebergabestruktur fuer Zeitpunktschnittstelle fuellen----------------
*  para_0300-laufd = i_basics-runkey-laufd.
*  para_0300-laufi = i_basics-runkey-laufi.
*  para_0300-ausdt = i_basics-dates-ausdt.
*  para_0300-xextm = '1'.               "Mahnlauf
*
** for old processes using the applikation from fkkmahnv
*  fkkmahnv-applk = para_0300-applk.
*
**-get name of function module for applikation exits--------------------
*  PERFORM get_function_module_name:
**  TABLES t_fbstab_0310 USING '0310',
*  TABLES t_fbstab_0330 USING '0330',
*  TABLES t_fbstab_0340 USING '0340',
*  TABLES t_fbstab_0360 USING '0360',
*  TABLES t_fbstab_0361 USING '0361',
*  TABLES t_fbstab_0362 USING '0362',
*  TABLES t_fbstab_0370 USING '0370',
*  TABLES t_fbstab_0350 USING '0350',
*  TABLES t_fbstab_0380 USING '0380'.
**  TABLES t_fbstab_0320 USING '0320'.
*
**-Eigentliche Mahnaktivitaeten durchfuehren
*  DATA: sorttab(72) TYPE c OCCURS 100 WITH HEADER LINE.
*
**-Initialisierung------------------------------------------------------
*  CLEAR akt_fkkmako.
*  REFRESH akt_fkkmako.
*
** Before we do anything, we call event 310
** -> should happen before this function module in event 1797
** PERFORM EXE_FUNC_MODULES_0310 USING H_FKK_MAD_MAHN
**                                     I_BASICS-POST-FIKEY
**                                     P_UPDATE
**                               CHANGING H_ERROR_GLOBAL.
*
**-die zum aktuellen Mahnlauf und zum aktuellen Intervall gehörenden----
**-Mahnkoepfe besorgen--------------------------------------------------
*  DATA: laufd LIKE fkkmako-laufd.
*  DATA: laufi LIKE fkkmako-laufi.
*
**-Falls h_fkk_mad_mahn-laufd/h_fkk_mad_mahn-laufi leer, so
**-wird der Mahnaktivitätenlauf gekoppelt gestartet, dann vorbelegen
*  IF  h_fkk_mad_mahn-laufd = '00000000'.
*    laufd = i_basics-runkey-laufd.
*  ELSE.
*    laufd = h_fkk_mad_mahn-laufd.
*  ENDIF.
*  IF  h_fkk_mad_mahn-laufi = space.
*    laufi = i_basics-runkey-laufi.
*  ELSE.
*    laufi = h_fkk_mad_mahn-laufi.
*  ENDIF.
*
** Die SORTTAB kann der Kunde im event 310 setzen. Da der event 310
** nicht in diesem FuBa aufgerufen wird, sondern im event 1797, muss
** der Wert über das 'globale Gedächtnis' einer geeigneten Funktions-
** gruppe übertragen werden.
** get the sorting table out of the global memory
*  CALL FUNCTION 'FKK_DUNNING_PARAMETER_GET'
*       TABLES
*            t_sorttab = sorttab.
*
************* Hier beginnt die Verarbeitung *******************
** Convert interval list L_GPART and L_VKONT into ranges
** (The ranges will be used below for selection)
*  DATA: l_rt_gpart LIKE fkkr_gpart OCCURS 10 WITH HEADER LINE.
*  DATA: l_rt_vkont LIKE fkkr_vkont OCCURS 10 WITH HEADER LINE.
*  LOOP AT l_gpart.
*    MOVE-CORRESPONDING l_gpart TO l_rt_gpart.
*    l_rt_gpart-sign = 'I'.
*    l_rt_gpart-option = 'BT'.
*    APPEND l_rt_gpart.
*  ENDLOOP.
*  LOOP AT l_vkont.
*    MOVE-CORRESPONDING l_vkont TO l_rt_vkont.
*    l_rt_vkont-sign = 'I'.
*    l_rt_vkont-option = 'BT'.
*    APPEND l_rt_vkont.
*  ENDLOOP.
*** In vertragskontouebergreifenden Mahnungen bleibt das Feld
*** VKONT im Mahnkopf leer. Damit diese Mahnköpfe bei der Selektion aus
*** FKKMAKO in jedem Fall erfasst werden, (auch wenn im Mahnvrschlgslauf
*** eine Einschränkung auf Vertragskonten eingegeben wurde und es damit
*** mindestens eine Zeile in l_vkont gibt), wird eine Zeile in der
*** Rangetab mit dem initialen Wert für VKONT gebraucht:
** Man kann es aber auch anders sehen und sagen, wenn Vertragskonto-
** Spezifikationen vorliegen, sollen die vertragskontouebergreifenden
** Mahnungen nicht selektiert werden (=> wieder ausgesternt!)
**  DESCRIBE TABLE l_rt_vkont LINES lin.
**  IF lin > 0.
**    CLEAR l_rt_vkont.
**    l_rt_vkont-sign = 'I'.
**    l_rt_vkont-option = 'BT'.
**    APPEND l_rt_vkont.
**  ENDIF.
*
**-die zum aktuellen Mahnlauf und zum aktuellen Intervall gehörenden----
**-Mahnkoepfe besorgen--------------------------------------------------
*  SELECT * FROM fkkmako INTO TABLE akt_fkkmako
*          WHERE laufd = laufd
*          AND   laufi = laufi
*          AND   gpart IN l_rt_gpart
*          AND   vkont IN l_rt_vkont
*          AND   mdrkd = '00000000'     "nur noch nicht gedruckte
*          AND   xmsto = ' '            " nur nicht storniert
*          ORDER BY (sorttab).
*
*  CLEAR: f_skip, f_leave, f_post.
*
************************************************************************
*
*  CLEAR count_dunnings.
*  CLEAR success_count.
*  CLEAR error_count.
*  LOOP AT akt_fkkmako.
*
*    count_dunnings = count_dunnings + 1.
*    h_error_local  = space.
*
**   Look for single GPARTs or VKONTs which have been locked
*    IF i_basics-tech-object = 'GPART'.
*      READ TABLE t_gpart_enq WITH KEY low = akt_fkkmako-gpart.
*      IF sy-subrc = 0.
**       Current business partner is locked and has to be skipped
*        mac_appl_log_msg 'I' '>6' '373'        " (Horizontal line)
*                akt_fkkmako-gpart space space space
*                  '2' para_0300-probclass.
*        mac_appl_log_msg 'W' '>W' '331'        " Business partner &1
*                akt_fkkmako-gpart space space space
*                  '1' para_0300-probclass.
*        mac_appl_log_msg 'E' '>W' '005'        " is locked (try again)
*                space space space space
*                  '1' para_0300-probclass.
**       Go to next dunning header
*        CONTINUE.          " Next entry LOOP AT akt_fkkmako
*      ENDIF.
*    ELSE.                " i_basics-tech-object = 'VKONT'
*      READ TABLE t_vkont_enq WITH KEY low = akt_fkkmako-vkont.
*      IF sy-subrc = 0.
**       Current contract account is locked and has to be skipped
*        mac_appl_log_msg 'I' '>6' '373'       " (Horizontal line)
*                akt_fkkmako-gpart space space space
*                  '2' para_0300-probclass.
*        mac_appl_log_msg 'W' '>W' '004'       " Contract account &1
*                akt_fkkmako-vkont space space space
*                  '1' para_0300-probclass.
*        mac_appl_log_msg 'E' '>W' '005'       " is locked (try again)
*                space space space space
*                  '1' para_0300-probclass.
**       Go to next dunning header
*        CONTINUE.          " Next entry LOOP AT akt_fkkmako
*      ENDIF.
**     Where-used for messages
*      SET EXTENDED CHECK OFF.
*      IF 0 = 1. MESSAGE: i373(>6), e331(>w), e004(>w), e005(>w). ENDIF.
*      SET EXTENDED CHECK ON.
*    ENDIF.
*
*********************************************************************
***     To avoid unnecessary enqueue/dequeue on the same BP or CA
**    DATA:
**          l_old_gpart LIKE fkkmako-gpart,
**          l_old_vkont LIKE fkkmako-vkont,
**          l_old_opbuk LIKE fkkmako-opbuk.
***       no enqueue/dequeue on the same BP as in previous loop
**    IF  akt_fkkmako-gpart NE l_old_gpart.
**      IF  NOT l_old_gpart IS INITIAL.
***           dequeue old_gpart
**        PERFORM unlock_gpart USING l_old_gpart
**                                   l_old_opbuk.
**        CLEAR l_old_gpart.
**      ENDIF.
***         enqueue new BP
**      PERFORM lock_gpart USING      akt_fkkmako-gpart
**                                    akt_fkkmako-opbuk
**                         CHANGING   h_error_local.
**      IF h_error_local = 'X'.
**        PERFORM log_output.
**        f_skip = 'X'.
**        CLEAR h_error_local.
**        CONTINUE.
**      ENDIF.
**    ENDIF.
**
***       no enqueue/dequeue on the same CA as in previous loop
**    IF akt_fkkmako-vkont NE l_old_vkont.
**      IF NOT l_old_vkont IS INITIAL.
***           dequeue old_vkont
**        PERFORM unlock_vkont USING l_old_vkont
**                                   l_old_opbuk.
**        CLEAR l_old_vkont.
**      ENDIF.
**      IF NOT akt_fkkmako-vkont IS INITIAL.
***           enqueue new_vkont
**        PERFORM lock_vkont USING    akt_fkkmako-vkont
**                                    akt_fkkmako-opbuk
**                          CHANGING  h_error_local.
**        IF h_error_local = 'X'.
**          PERFORM unlock_gpart USING akt_fkkmako-gpart
**                                     akt_fkkmako-opbuk.
**          PERFORM log_output.
**          f_skip = 'X'.
**          CLEAR h_error_local.
**          CONTINUE.
**        ENDIF.
**      ENDIF.
**    ENDIF.
**       store business partner, account, company code for next loop
**    l_old_gpart = akt_fkkmako-gpart.
**    l_old_vkont = akt_fkkmako-vkont.
**    l_old_opbuk = akt_fkkmako-opbuk.
*
************************************************************************
*
**-Zeitpunkt 0330
**-Call of function modules for the new mako entry----------------------
*    PERFORM exe_func_modules_0330 CHANGING h_error_local.
**-if error occurs ignore further processing, log_output----------------
*    IF h_error_local = 'X'.
*      PERFORM log_output.
*      f_skip = 'X'.
*      CLEAR h_error_local.
*      CONTINUE.
*    ENDIF.
*
************************************************************************
*
**-FKKMAZE
**-Get all MAZE entrys for the current MAKO-----------------------------
*    REFRESH i_fkkmaze.
*    CALL FUNCTION 'FKK_DB_FKKMAZE_FORALL_FKKMAKO'
*         EXPORTING
*              x_laufd    = akt_fkkmako-laufd
*              x_laufi    = akt_fkkmako-laufi
*              x_gpart    = akt_fkkmako-gpart
*              x_vkont    = akt_fkkmako-vkont
*              x_mazae    = akt_fkkmako-mazae
*              x_xinfo    = 'X'
*         TABLES
*              yt_fkkmaze = i_fkkmaze
*         EXCEPTIONS
*              not_found  = 1
*              OTHERS     = 2.
**-There are entrys for akt_fkkmako-------------------------------------
*    IF sy-subrc = 0.
**-Get all aktivities from fkkmakt historie-----------------------------
**-> an dieser Stelle sollten eigentlich noch keine Einträge in der
** -> Mahnaktivitätentabelle vorhanden sein.
*      SELECT * FROM  fkkmakt INTO TABLE i_fkkmakt
*             WHERE  laufd       = laufd
*             AND    laufi       = laufi
*             AND    gpart       = akt_fkkmako-gpart
*             AND    vkont       = akt_fkkmako-vkont
*             AND    mazae       = akt_fkkmako-mazae.
*
**-Call of Function modules for the complete dunning data for mako------
*      PERFORM exe_func_modules_0340 CHANGING h_error_local.
**-if error occurs ignore further processing, log_output----------------
*      IF h_error_local = 'X'.
*        PERFORM log_output.
*        f_skip = 'X'.
*        CLEAR h_error_local.
*        CONTINUE.
*      ENDIF.
*
**     Get dunning level customizing
*      CALL FUNCTION 'FKK_GET_TFK047'
*           EXPORTING
*                i_mahnv   = akt_fkkmako-mahnv
*                i_mahns   = akt_fkkmako-mahns
*           IMPORTING
*                e_tfk047b = l_tfk047b
*           EXCEPTIONS
*                OTHERS    = 3.
*      IF sy-subrc <> 0.
*        MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
*                WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
*        PERFORM rollback_work. CONTINUE.
*      ENDIF.
*      IF l_tfk047b-intfirst = 'X'.
**       NEW possibility: Interest BEFORE charges!
**       Calculating and posting the interest
*        PERFORM init_mass_post.
*        PERFORM exe_func_modules_0370 CHANGING h_error_local.
*        PERFORM mass_post CHANGING akt_fkkmako-mibel h_error_local.
*        PERFORM exe_func_modules_0380 CHANGING h_error_local.
**       If error occurs ignore further processing, log_output
*        IF h_error_local = 'X'. PERFORM rollback_work. CONTINUE. ENDIF.
*      ENDIF.
*
**     Calculate and post charge 1
*      PERFORM init_mass_post.
*      PERFORM exe_func_modules_0360 CHANGING h_error_local.
*      PERFORM mass_post CHANGING akt_fkkmako-mg1bl h_error_local.
**     If error occurs ignore further processing, log_output
*      IF h_error_local = 'X'. PERFORM rollback_work. CONTINUE. ENDIF.
**     Calculate and post charge 2
*      PERFORM init_mass_post.
*      PERFORM exe_func_modules_0361 CHANGING h_error_local.
*      PERFORM mass_post CHANGING akt_fkkmako-mg2bl h_error_local.
**     If error occurs ignore further processing, log_output
*      IF h_error_local = 'X'. PERFORM rollback_work. CONTINUE. ENDIF.
**     Calculate and post charge 3
*      PERFORM init_mass_post.
*      PERFORM exe_func_modules_0362 CHANGING h_error_local.
*      PERFORM mass_post CHANGING akt_fkkmako-mg3bl h_error_local.
**     If error occurs ignore further processing, log_output
*      IF h_error_local = 'X'. PERFORM rollback_work. CONTINUE. ENDIF.
*
*      IF l_tfk047b-intfirst = ' '.
**      Old and normal version: calculate and post interest after charge
**       Calculating and posting the interest
*        PERFORM init_mass_post.
*        PERFORM exe_func_modules_0370 CHANGING h_error_local.
*        PERFORM mass_post CHANGING akt_fkkmako-mibel h_error_local.
*        PERFORM exe_func_modules_0380 CHANGING h_error_local.
**       If error occurs ignore further processing, log_output
*        IF h_error_local = 'X'. PERFORM rollback_work. CONTINUE. ENDIF.
*      ENDIF.
*
**     Dunning acitvities
*      PERFORM exe_func_modules_0350 CHANGING h_error_local.
*      IF h_error_local = 'X'. PERFORM rollback_work. CONTINUE. ENDIF.
*
************************************************************************
*
**-UPDATE
*      PERFORM add_update_buffer.
*      PERFORM update_dfkkop.
*      ADD 1 TO success_count.
*      PERFORM mass_update_from_buffer.
** An dieser Stelle muss ein COMMIT durchgeführt werden, um bei einem
** auftretenden Fehler eine Diskrepanz zwischen Buchungen und Einträgen
** in der Spool zu vermeiden.
*      COMMIT WORK.
*    ENDIF.
*
**-endloop akt_fkkmako--------------------------------------------------
*  ENDLOOP.
***********************************************************************
***-UNLOCK
***-unlock vkont/gpart in update mode-----------------------------------
**  PERFORM unlock_gpart USING akt_fkkmako-gpart
**                             akt_fkkmako-opbuk.
**  IF NOT akt_fkkmako-vkont IS INITIAL.
**    PERFORM unlock_vkont USING akt_fkkmako-vkont
**                               akt_fkkmako-opbuk.
**  ENDIF.
*
************************************************************************
*
*  PERFORM log_output.
*
**-Mass-Update Dunning History from akt_fkkmako, i_fkkmaze--------------
**-Mass-Update Aktivities from i_fkkmakt--------------------------------
*  PERFORM mass_update_from_buffer.
*
**-call of function modules at the end of the dunning run---------------
**-> event 320 wird im event 1798 aufgerufen, da dieser nur einmal pro
**-> Job prozessiert werden soll.
** PERFORM EXE_FUNC_MODULES_0320 CHANGING H_ERROR_GLOBAL.
*
**-Update fkkmahnv------------------------------------------------------
** IF H_ERROR_LOCAL = 'X'. PERFORM ROLLBACK_WORK. EXIT. ENDIF.
** if h_error_local = 'X'. h_error_global = 'X'. endif.
*
************************************************************************
*
**-Fuers Protokoll
*  c_test_num   = count_dunnings.
*  c_success_num = success_count.
*
** After each packet do a commit, thus one will
** be able to determine the commit intervall via
** the limit parameters from the technical settings.
*  COMMIT WORK.
*
** Dequeue GPART / VKONT intervals
*  CALL FUNCTION 'FKK_ENQ_INTERVAL_SET'
*       EXPORTING
*            i_dequeue_old_locks = 'X'.

ENDFUNCTION.
