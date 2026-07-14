FUNCTION fkkma_delete_makomaze.
*"----------------------------------------------------------------------
*"*"Globale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_BASICS) TYPE  FKK_MAD_BASICS
*"     REFERENCE(I_SUPPRESS_DIALOG) TYPE  XFELD DEFAULT SPACE
*"  EXPORTING
*"     REFERENCE(ET_MESSAGES) TYPE  BAPIRET2_TAB
*"----------------------------------------------------------------------
  DATA: lt_fkkmako      TYPE TABLE OF fkkmako,
        wa_fkkmako      TYPE          fkkmako,
        wa_fkkstepcount TYPE fkkstepcount.
  DATA: it_fkkmaze LIKE fkkmaze OCCURS 10000 WITH HEADER LINE.
  DATA: answer(1) TYPE c.              " Antwortfeld
  DATA: char(50)  TYPE c.              " Hilfsfeld
  DATA lt_dfkkcoh LIKE dfkkcoh OCCURS 10000 WITH HEADER LINE.
  DATA: l_t_actvt TYPE TABLE OF activ_auth WITH HEADER LINE.       " Note 1789549
  DATA: ls_message  TYPE bapiret2.

* ">> Authority check - note 1789549
* " Activity 06 - Delete parameters
* " Activity 41 - Delete old parameters from the database
  l_t_actvt = gc_actvt_dele.
  APPEND l_t_actvt.
  l_t_actvt = gc_actvt_dbdele.
  APPEND l_t_actvt.
  LOOP AT l_t_actvt.
    CALL FUNCTION 'FKK_AKTIV2_AUTHORITY_CHECK'
      EXPORTING
        i_aktyp        = i_basics-runkey-aktyp
        i_begru        = i_basics-auth-begru
        i_actvt        = l_t_actvt
      EXCEPTIONS
        not_authorized = 1
        OTHERS         = 2.
    IF sy-subrc <> 0.
      IF i_suppress_dialog <> 'X'.
        MESSAGE e172(>6) WITH 'F_KKMA' i_basics-runkey-aktyp i_basics-auth-begru l_t_actvt.
      ELSE.
        ls_message-type = 'E'.
        ls_message-id = '>6'.
        ls_message-number = '172'.
        ls_message-message_v1 = 'F_KKMA'.
        ls_message-message_v2 = i_basics-runkey-aktyp.
        ls_message-message_v3 = i_basics-auth-begru.
        ls_message-message_v4 = l_t_actvt.
        APPEND ls_message TO et_messages.
        CLEAR ls_message.
        RETURN.
      ENDIF.
    ENDIF.
  ENDLOOP.                             " << Note 1789549

* Check whether the dunning proposal exists
  SELECT SINGLE laufd, laufi, mdrkd FROM fkkmako
        WHERE laufd = @i_basics-runkey-laufd AND laufi = @i_basics-runkey-laufi AND mdrkd IS INITIAL INTO @DATA(ls_temp).

  IF sy-subrc <> 0. " only proceed if the dunning proposal exists
    IF i_suppress_dialog <> 'X'.
      MESSAGE e136(f0) WITH i_basics-runkey-laufd i_basics-runkey-laufi.
    ELSE.
      ls_message-type = 'E'.
      ls_message-id = 'F0'.
      ls_message-number = '136'.
      ls_message-message_v1 = i_basics-runkey-laufd.
      ls_message-message_v2 = i_basics-runkey-laufi.
      APPEND ls_message TO et_messages.
      CLEAR ls_message.
      RETURN.
    ENDIF.
  ENDIF.

* See if dunning proposal can be locked.
* This makes sure that a dunning proposal can not be deleted
* during a dunning activity run which refers to this dunning proposal.
* (An error message is sent if ENQUEUE could not be set)
*  CALL FUNCTION 'FKK_AKTIV2_RUN_ENQUEUE'
*    EXPORTING
*      i_aktyp = g_aktyp_dun_proposal_fica
*      i_laufd = i_basics-runkey-laufd
*      i_laufi = i_basics-runkey-laufi.
* as dunning run locks in DB, a DB lock has to be checked too
* but it has not to be set, ENQUEUE is enough to protect the proposal
  CALL FUNCTION 'FKK_AKTIV2_RUN_ENQUEUE_DB'
    EXPORTING
      i_aktyp         = 'MAXX'
      i_laufd         = i_basics-runkey-laufd
      i_laufi         = i_basics-runkey-laufi
      i_check_db_only = 'X'.

  IF i_suppress_dialog = 'X'.
*   No dialog wanted. Assume that deletion should be executed
    answer = 'J'.
  ELSE.
*   User dialog to confirm the deletion of the dunning proposal
    CALL FUNCTION 'POPUP_TO_CONFIRM_STEP'
      EXPORTING
        defaultoption  = 'Y'
        textline1      = char
        textline2      = TEXT-001
        titel          = TEXT-002
        cancel_display = space
      IMPORTING
        answer         = answer.
  ENDIF.

  IF answer = 'J'.
**-RFDT: exisitert ein geplanter oder laufender Aktivitätenlauf?
*    DATA: status TYPE xfeld, l_simu TYPE xfeld.
*    CLEAR: status, l_simu.
*    CALL FUNCTION 'FKK_AKTIV2_RUN_STATUS_READ'
*         EXPORTING
*              i_aktyp  = g_aktyp_dun_activity_fica
*              i_laufd  = i_basics-runkey-laufd
*              i_laufi  = i_basics-runkey-laufi
*         IMPORTING
*              e_status = status
*              e_simu   = l_simu.
**-geplant oder gestartet
*    IF ( status = 'E' OR status = 'X' ) AND l_simu IS INITIAL.
*      MESSAGE e326(>3).
*    ELSE.

* New: only look if there are executed dunnings!
*-Gibt es gedruckte Mahnungen?
    SELECT COUNT( * ) FROM  fkkmako
           WHERE  laufd  = i_basics-runkey-laufd
           AND    laufi  = i_basics-runkey-laufi
           AND    mdrkd  <> '00000000'
           AND    mdrkd  <> '99991231'.
    IF sy-subrc = 0.
*-es gibt mindestens eine gedruckte Mahnung -> loeschen verboten
      MESSAGE e326(>3).
    ELSE.
* Reset counter for reversed dunnings (capacity planning)
      SELECT * FROM fkkmako INTO TABLE lt_fkkmako
               WHERE laufd = i_basics-runkey-laufd   AND
                     laufi = i_basics-runkey-laufi   AND
                     mdrkd = '99991231' AND
                     xmsto = 'X'.

      LOOP AT lt_fkkmako INTO wa_fkkmako.
        SELECT  SINGLE * FROM fkkstepcount INTO wa_fkkstepcount
               WHERE  gpart     = wa_fkkmako-gpart
               AND    vkontgrp  = wa_fkkmako-vkontgrp
               AND    vtrefgrp  = wa_fkkmako-vtrefgrp
               AND    itemgrp   = wa_fkkmako-itemgrp
               AND    grpfield  = wa_fkkmako-grpfield
               AND    step      = wa_fkkmako-step
               AND    deleted   = space.
        IF sy-subrc IS INITIAL.
          IF wa_fkkstepcount-counter EQ '1'.
            DELETE fkkstepcount FROM wa_fkkstepcount.
          ELSE.
            MOVE sy-datum TO wa_fkkstepcount-changedate.
            SUBTRACT 1 FROM wa_fkkstepcount-counter.
            UPDATE fkkstepcount FROM wa_fkkstepcount.
          ENDIF.
        ENDIF.
      ENDLOOP.

* DM Implementation
      DATA lo_dm_badi TYPE REF TO badi_debt_set.
      TRY.
          GET BADI lo_dm_badi.
          IF lo_dm_badi IS BOUND.

            CALL BADI lo_dm_badi->delete_by_dunning
              EXPORTING
                iv_laufd = i_basics-runkey-laufd
                iv_laufi = i_basics-runkey-laufi.

          ENDIF.
        CATCH cx_badi_not_implemented.
          " Do nothing because is not switched
      ENDTRY.
* END Implementation

      IF cl_fica_dcm=>dcm_is_active( ) = abap_true.
        DATA fkkmako_table TYPE fkkmako_t.
        SELECT * FROM fkkmako INTO TABLE fkkmako_table
                 WHERE laufd  = i_basics-runkey-laufd
                   AND laufi  = i_basics-runkey-laufi.
        CALL FUNCTION 'FKK_DCM_CANCEL_DS_IF_REQUIRED'
          EXPORTING
            i_fkkmako_table = fkkmako_table
          EXCEPTIONS
            OTHERS          = 1.
        IF sy-subrc <> 0.
          ROLLBACK WORK.
          IF i_suppress_dialog NE 'X'.
            MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
          ENDIF.
        ENDIF.
      ENDIF.

*-alle Mahnugnen sind noch nicht gedruckt -> loeschen erlaubt
      DELETE FROM  fkkmako
             WHERE  laufd  = i_basics-runkey-laufd
             AND    laufi  = i_basics-runkey-laufi.
      DELETE FROM  fkkmaze
             WHERE  laufd  = i_basics-runkey-laufd
             AND    laufi  = i_basics-runkey-laufi.
      DELETE FROM  fkkmareduct
             WHERE  laufd  = i_basics-runkey-laufd
             AND    laufi  = i_basics-runkey-laufi.
      DELETE FROM  fkkmactivities
             WHERE  laufd  = i_basics-runkey-laufd
             AND    laufi  = i_basics-runkey-laufi.
* delete also the dunning exceptions
      DELETE FROM  fkkmaex
             WHERE  laufd  = i_basics-runkey-laufd
             AND    laufi  = i_basics-runkey-laufi.

* An activity run in simulation mode may have created entries in
* DFKKCOH and DFKKCOHI. Delete these entries also, but only
* if the correspondence has not been printed yet.
* (Assume that correspondence type 0003 is used as in standard)
      SELECT * FROM dfkkcoh INTO TABLE lt_dfkkcoh
                      WHERE cotyp = '0003' AND
                            laufd = i_basics-runkey-laufd AND
                            laufi = i_basics-runkey-laufi AND
                            xtest = 'X' AND
                            copri = '00000000'.
      LOOP AT lt_dfkkcoh.
        DELETE FROM dfkkcoh  WHERE cotyp = lt_dfkkcoh-cotyp
                             AND   cokey = lt_dfkkcoh-cokey.
        DELETE FROM dfkkcohi WHERE cotyp = lt_dfkkcoh-cotyp
                             AND   cokey = lt_dfkkcoh-cokey.
      ENDLOOP.

* Delete BRF trace data
      DATA: lr_laufd  TYPE fkkr_laufd,
            lr_laufi  TYPE fkkr_laufi,
            lrt_laufd TYPE fkk_rt_laufd,
            lrt_laufi TYPE fkk_rt_laufi.
      MOVE: 'I'  TO lr_laufd-sign,
            'I'  TO lr_laufi-sign,
            'EQ' TO lr_laufd-option,
            'EQ' TO lr_laufi-option,
            i_basics-runkey-laufd TO lr_laufd-low,
            i_basics-runkey-laufi TO lr_laufi-low.
      APPEND lr_laufd TO lrt_laufd.
      APPEND lr_laufi TO lrt_laufi.
      CALL FUNCTION 'FKKCM_BRFTRACE_DELETE'
        EXPORTING
          it_laufd = lrt_laufd
          it_laufi = lrt_laufi.

*-Parametersatz für Mahnvorschlag zurücksetzen
      CALL FUNCTION 'FKK_AKTIV2_RUN_STATUS_UPDATE'
        EXPORTING
          i_aktyp  = g_aktyp_dun_proposal_fica
          i_laufd  = i_basics-runkey-laufd
          i_laufi  = i_basics-runkey-laufi
          i_status = ' '.

* Determine runkey
      DATA: h_runkey TYPE fkk_mad_runkey.
      CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
        EXPORTING
          i_aktyp  = g_aktyp_dun_proposal_fica
          i_laufd  = i_basics-runkey-laufd
          i_laufi  = i_basics-runkey-laufi
        IMPORTING
          e_runkey = h_runkey.

      CALL FUNCTION 'FKK_JOBTAB_DELETE_ENTRIES'
        EXPORTING
          i_progn            = gc_mad_dispatcher
          i_progid           = h_runkey
          i_del_tbtco        = 'X'
          i_select_from_list = ' '
        EXCEPTIONS
          delete_failed      = 1
          OTHERS             = 2.

      CALL FUNCTION 'FKK_DI_TMPCOPY_DELETE'
        EXPORTING
          i_progn       = gc_mad_dispatcher
          i_progid      = h_runkey
        EXCEPTIONS
          enqueue_error = 1
          invalid_input = 2
          OTHERS        = 3.

*    " Check tmpcopy entries for corresponding dunning run
*    " Otherwise error in FKK_DI_TMPCOPY_CREATE
*    " Construct runkey for dunning run (laufd and laufi the same
*    " as in the dunning proposal, otherwise performance problems)
      CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
        EXPORTING
          i_aktyp  = g_aktyp_dun_activity_fica
          i_laufd  = i_basics-runkey-laufd
          i_laufi  = i_basics-runkey-laufi
        IMPORTING
          e_runkey = h_runkey.
*     " Check if there are existing intervals
      CALL FUNCTION 'FKK_DI_TMPCOPY_CHECK'
        EXPORTING
          i_progn        = gc_mad_dispatcher
          i_progid       = h_runkey
        EXCEPTIONS
          copy_not_found = 1
          invalid_input  = 2
          OTHERS         = 3.
      IF sy-subrc = 0.
        CALL FUNCTION 'FKK_AKTIV2_RUN_ENQUEUE'
          EXPORTING
            i_aktyp = g_aktyp_dun_activity_fica
            i_laufd = i_basics-runkey-laufd
            i_laufi = i_basics-runkey-laufi.
*       " Delete existing intervals for dunning run
        CALL FUNCTION 'FKK_DI_TMPCOPY_DELETE'
          EXPORTING
            i_progn       = gc_mad_dispatcher
            i_progid      = h_runkey
          EXCEPTIONS
            enqueue_error = 1
            invalid_input = 2
            OTHERS        = 3.
        CALL FUNCTION 'FKK_AKTIV2_RUN_DEQUEUE'
          EXPORTING
            i_aktyp = g_aktyp_dun_activity_fica
            i_laufd = i_basics-runkey-laufd
            i_laufi = i_basics-runkey-laufi.
      ENDIF.

* Determine all FI-keys for this runkey
      DATA lt_fikeys LIKE fkkfikeystat OCCURS 1 WITH HEADER LINE.
      DATA l_fikpy TYPE fikpy_kk.
      l_fikpy = i_basics-post-fikey.
      l_fikpy+9(1) = '%'.   " The 9. character must be generic
      CALL FUNCTION 'FKK_FIKEY_GET_STATUS_GENERIC'
        EXPORTING
          i_fikey_generic = l_fikpy
        TABLES
          t_fikeys        = lt_fikeys.
* Delete all respective FI-keys
      LOOP AT lt_fikeys WHERE resob = '005' AND
                              resky = h_runkey AND
                              xclos = ' '.
*          CALL FUNCTION 'FKK_FIKEY_DEQUEUE'
*               EXPORTING
*                    i_fikey = lt_fikeys-fikey.
        CALL FUNCTION 'FKK_FIKEY_DELETE'
          EXPORTING
            i_fikey      = lt_fikeys-fikey
          EXCEPTIONS
            not_found    = 1
            not_possible = 2.
        IF sy-subrc = 0.
          CALL FUNCTION 'DEQUEUE_EFKKFIKEY'
            EXPORTING
              fikey  = lt_fikeys-fikey
              _scope = 1.
        ENDIF.
      ENDLOOP.

*-Parametersatz für Mahnaktivitätenlauf löschen
      DATA: runkey TYPE fkk_mad_runkey.
      CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
        EXPORTING
          i_aktyp  = g_aktyp_dun_activity_fica
          i_laufd  = i_basics-runkey-laufd
          i_laufi  = i_basics-runkey-laufi
        IMPORTING
          e_runkey = runkey.

*     "/ Delete parameters from cluster
      DELETE FROM DATABASE rfdt(kk) ID runkey.

      CALL FUNCTION 'FKK_AKTIV2_CHANGED_RESET'.
      CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_DELETE'
        EXPORTING
          i_aktyp = g_aktyp_dun_proposal_fica
          i_laufd = i_basics-runkey-laufd
          i_laufi = i_basics-runkey-laufi.
*     Delete the application log entries of the unsuccessful
*     dunning run. If the dunning run was successful, the
*     deletion of the dunning proposal is not allowed (check
*     at the beginning of this function module)
      CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_DELETE'    "Note 1629001
        EXPORTING
          i_aktyp = g_aktyp_dun_activity_fica
          i_laufd = i_basics-runkey-laufd
          i_laufi = i_basics-runkey-laufi.          "Note 1629001

*     Delete customer data
      DATA: h_applk LIKE fkkko-applk.               ">>Note 2317022
      CALL FUNCTION 'FKK_GET_APPLICATION'
        IMPORTING
          e_applk = h_applk
        EXCEPTIONS
          OTHERS  = 0.
      CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
        EXPORTING
          i_fbeve       = '0397'
          i_applk       = h_applk
        TABLES
          t_fbstab      = t_fbstab_0397
        EXCEPTIONS
          error_message = 1.
      IF sy-subrc = 0.
        LOOP AT t_fbstab_0397.
          CALL FUNCTION t_fbstab_0397-funcc
            EXPORTING
              i_basics            = i_basics
              i_suppress_dialog   = i_suppress_dialog
            EXCEPTIONS
              error_with_rollback = 1.
          IF sy-subrc = 1.
            ROLLBACK WORK.
            IF i_suppress_dialog NE 'X'.
              MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno
                WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
            ENDIF.
          ENDIF.
        ENDLOOP.
*       where-used list
        SET EXTENDED CHECK OFF.
        IF 1 = 2.
          CALL FUNCTION 'FKK_SAMPLE_0397'.
        ENDIF.
        SET EXTENDED CHECK ON.
      ENDIF.                                        "<<Note 2317022
* Parameter wieder eingabebereit setzen
      CALL FUNCTION 'FKK_AKTIV2_WMODE_SET'
        EXPORTING
          i_wmode = '02'
        EXCEPTIONS
          OTHERS  = 0.
      IF i_suppress_dialog <> 'X'.
        MESSAGE i115(f0) WITH i_basics-runkey-laufd i_basics-runkey-laufi.
      ELSE.
        ls_message-type = 'S'.
        ls_message-id = 'F0'.
        ls_message-number = '115'.
        ls_message-message_v1 = i_basics-runkey-laufd.
        ls_message-message_v2 = i_basics-runkey-laufi.
        APPEND ls_message TO et_messages.
        CLEAR ls_message.
      ENDIF.
    ENDIF.
  ENDIF.

ENDFUNCTION.
