FUNCTION fkk_reverse_dunning_hist_entry.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     REFERENCE(I_APPLK) TYPE  APPLK_KK
*"     REFERENCE(I_FIKEY) TYPE  FIKEY_KK
*"     REFERENCE(I_RESOB) TYPE  RESOB_KK OPTIONAL
*"     REFERENCE(I_RESKY) TYPE  RESKY_KK OPTIONAL
*"     REFERENCE(I_NOCHECK_LATER_NOTICE) TYPE  XFELD DEFAULT SPACE
*"     REFERENCE(I_IGNORE_REVERSE_ERROR) TYPE  XFELD DEFAULT SPACE
*"     REFERENCE(I_RVRSN) TYPE  RVRSN_KK OPTIONAL
*"  TABLES
*"      IT_FKKMAZE STRUCTURE  FKKMAZE
*"      ET_OPBEL STRUCTURE  FKK_OPBEL OPTIONAL
*"  EXCEPTIONS
*"      NOT_FOUND
*"      REVERSE_ERROR
*"      LATER_DUNNING_NOTICE_FOUND
*"      CREDIT_RATING_ERROR
*"----------------------------------------------------------------------

*-Gebührenbelege stornieren
************************************************************************
*-Storno vorbereiten
*-Belegart und Ausgleichsgrund aus Buber 1051
  DATA: t_tfk033d LIKE tfk033d.
  DATA: hilf_augrd LIKE dfkkop-augrd.
  DATA: hilf_blart LIKE dfkkop-blart.
  DATA: l_f_message LIKE fkk_msg_text.
  DATA: l_t_fkkmaze_dummy LIKE TABLE OF fkkmaze.
  DATA: lf_fkkstepcount TYPE fkkstepcount.
  DATA: lv_reverse_error TYPE boole_d.
  DATA: lv_desired_probclass TYPE balprobcl.

  FIELD-SYMBOLS <ls_fkkmaze_firstitem> TYPE fkkmaze.

* "/ Customer check of dunning reversal
  PERFORM event_0396 TABLES it_fkkmaze
                     USING  i_applk
                            i_fkkmako.

  IF i_nocheck_later_notice = space.
    PERFORM check_later_dunning_notice
                TABLES
                   it_fkkmaze
                   l_t_fkkmaze_dummy
                USING
                   i_fkkmako-gpart
                CHANGING
                   l_f_message.

    IF NOT l_f_message IS INITIAL.
      MESSAGE ID l_f_message-msgid TYPE l_f_message-msgty
                                 NUMBER l_f_message-msgno
                                   WITH l_f_message-msgv1
                                        l_f_message-msgv2
                                        l_f_message-msgv3
                                        l_f_message-msgv4
                                RAISING later_dunning_notice_found.
    ENDIF.
  ENDIF.


  CLEAR t_tfk033d.
  t_tfk033d-applk = i_applk.
  t_tfk033d-buber = '1050'.

  CALL FUNCTION 'FKK_ACCOUNT_DETERMINE'
    EXPORTING
      i_tfk033d           = t_tfk033d
    IMPORTING
      e_tfk033d           = t_tfk033d
    EXCEPTIONS
      error_in_input_data = 1
*     nothing_found       = 2
      OTHERS              = 3.
  IF sy-subrc <> 0.
    MESSAGE e268(>3) WITH i_applk t_tfk033d-buber.
*   MESSAGE e268(>3) WITH i_applk t_tfk033d-buber RAISING posting_area_error.
  ENDIF.

*-Typkonvertierung
  hilf_blart = t_tfk033d-fun01.
  hilf_augrd = t_tfk033d-fun02.

* Stornieren der Gebühren- und Zinsbelege
* Reversal of charge and interest documents
*  perform reverse_document
*   using hilf_blart hilf_augrd i_fikey i_resob i_resky i_fkkmako-opbuk:
*          I_FKKMAKO-MG1BL, "Gebuehrenbeleg 1
*          I_FKKMAKO-MG2BL, "Gebuehrenbeleg 2
*          I_FKKMAKO-MG3BL, "Gebuehrenbeleg 3
*          I_FKKMAKO-MiBeL. "Verzugszinsen

  DATA l_doc_not_reversed TYPE xfeld.

  REFRESH et_opbel.
* Refresh document table (documents not reversed)
  SELECT SINGLE * FROM dfkkop WHERE opbel = i_fkkmako-mg1bl AND
                                    opupw = '000'           AND
                                    opupk = '0001'          AND
                                    opupz = '000'           AND
                                    gpart = i_fkkmako-gpart.
  IF sy-subrc = 0.
    CLEAR l_doc_not_reversed.
    PERFORM reverse_document USING hilf_blart hilf_augrd i_fikey
                                   i_resob i_resky i_fkkmako-stdbk
                                   i_fkkmako-mg1bl
                                   i_ignore_reverse_error
                                   i_rvrsn
                          CHANGING l_doc_not_reversed. "Gebuehrenbeleg 1
    IF NOT l_doc_not_reversed IS INITIAL.
      APPEND i_fkkmako-mg1bl TO et_opbel.
    ENDIF.

  ENDIF.
  SELECT SINGLE * FROM dfkkop WHERE opbel = i_fkkmako-mg2bl AND
                                    opupw = '000'           AND
                                    opupk = '0001'          AND
                                    opupz = '000'           AND
                                    gpart = i_fkkmako-gpart.
  IF sy-subrc = 0.
    CLEAR l_doc_not_reversed.
    PERFORM reverse_document USING hilf_blart hilf_augrd i_fikey
                                   i_resob i_resky i_fkkmako-stdbk
                                   i_fkkmako-mg2bl
                                   i_ignore_reverse_error
                                   i_rvrsn
                          CHANGING l_doc_not_reversed. "Gebuehrenbeleg 2
    IF NOT l_doc_not_reversed IS INITIAL.
      APPEND i_fkkmako-mg2bl TO et_opbel.
    ENDIF.

  ENDIF.
  SELECT SINGLE * FROM dfkkop WHERE opbel = i_fkkmako-mg3bl AND
                                    opupw = '000'           AND
                                    opupk = '0001'          AND
                                    opupz = '000'           AND
                                    gpart = i_fkkmako-gpart.
  IF sy-subrc = 0.
    CLEAR l_doc_not_reversed.
    PERFORM reverse_document USING hilf_blart hilf_augrd i_fikey
                                   i_resob i_resky i_fkkmako-stdbk
                                   i_fkkmako-mg3bl
                                   i_ignore_reverse_error
                                   i_rvrsn
                          CHANGING l_doc_not_reversed. "Gebuehrenbeleg 3
    IF NOT l_doc_not_reversed IS INITIAL.
      APPEND i_fkkmako-mg3bl TO et_opbel.
    ENDIF.

  ENDIF.

  IF i_fkkmako-mibel IS NOT INITIAL.
    SELECT SINGLE * FROM dfkkop WHERE opbel = i_fkkmako-mibel AND
                                    opupw = '000'           AND
                                    opupk = '0001'          AND
                                    opupz = '000'           AND
                                    gpart = i_fkkmako-gpart.
    IF sy-subrc = 0.
      CLEAR l_doc_not_reversed.
      PERFORM reverse_document USING hilf_blart hilf_augrd i_fikey
                                     i_resob i_resky i_fkkmako-stdbk
                                     i_fkkmako-mibel
                                     i_ignore_reverse_error
                                     i_rvrsn
                            CHANGING l_doc_not_reversed. "Verzugszinsen
      IF NOT l_doc_not_reversed IS INITIAL.
        APPEND i_fkkmako-mibel TO et_opbel.
      ENDIF.
    ENDIF.
  ELSE.
    LOOP AT it_fkkmaze ASSIGNING FIELD-SYMBOL(<ls_fkkmaze>) GROUP BY <ls_fkkmaze>-mibel ASSIGNING FIELD-SYMBOL(<ls_fkkmaze_group>).
      UNASSIGN <ls_fkkmaze_firstitem>.
      LOOP AT GROUP <ls_fkkmaze_group> ASSIGNING <ls_fkkmaze_firstitem>.
        EXIT.
      ENDLOOP.
      IF <ls_fkkmaze_firstitem> IS ASSIGNED AND <ls_fkkmaze_firstitem>-mibel IS NOT INITIAL.
        SELECT SINGLE * FROM dfkkop WHERE opbel = <ls_fkkmaze_firstitem>-mibel AND
                                          opupw = '000'           AND
                                          opupk = '0001'          AND
                                          opupz = '000'           AND
                                          gpart = <ls_fkkmaze_firstitem>-gpart.
        IF sy-subrc = 0.
          CLEAR l_doc_not_reversed.
          PERFORM reverse_document USING hilf_blart hilf_augrd i_fikey
                                         i_resob i_resky i_fkkmako-stdbk
                                         <ls_fkkmaze_firstitem>-mibel
                                         i_ignore_reverse_error
                                         i_rvrsn
                                  CHANGING l_doc_not_reversed. "Verzugszinsen
          IF NOT l_doc_not_reversed IS INITIAL.
            APPEND <ls_fkkmaze_firstitem>-mibel TO et_opbel.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDIF.

* Hier das neue Bonitätskonzept: Stornierte Mahnungen vermindern die
* Bonität.
* Reversal of dunning history entries will decrease credit rating score
  CALL FUNCTION 'FKK_CANCEL_CREDIT_RATING_ENTRY'
    EXPORTING
      i_applk              = i_applk
      i_fkkmako            = i_fkkmako
    EXCEPTIONS
      error_update_dfkkcrp = 1
      error_update_dfkkcrh = 2
      no_fm_0402           = 3
      error_message        = 4
      OTHERS               = 0.
  IF sy-subrc NE 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2  sy-msgv3 sy-msgv4
            RAISING credit_rating_error.
  ENDIF.
* Ausnahme CANCELLED_BEFORE wird hier nicht abgefragt, weil es ja vorkommen kann,
* daß ein Bonitätseintrag schon reorganisiert ist, wenn eine Mahnung
* storniert wird.
* no check of sy-subrc, the credit rating entry might have been
* reorganised

* ------ Storno der Freigabe zur Abgabe an externe Inkassobüros -------*
  CALL FUNCTION 'FKK_COLLECT_AGENCY_REVERSE'
    EXPORTING
      i_xdunn   = 'X'
      i_fkkmako = i_fkkmako
    EXCEPTIONS
*     initial_value = 1
*     not_found = 2
      OTHERS    = 0.

  IF cl_fica_dcm=>dcm_is_active( ) = abap_true.
    DATA(fkkmako_table) = VALUE fkkmako_t( ( i_fkkmako ) ).
    CALL FUNCTION 'FKK_DCM_CANCEL_DS_IF_REQUIRED'
      EXPORTING
        i_fkkmako_table = fkkmako_table
      EXCEPTIONS
        OTHERS          = 1.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 RAISING reverse_error.
    ENDIF.
  ENDIF.

* Hier können sich die Anwendungen noch einklinken
* (z.B. Stornieren Zählersperrung)
* In event 0395 the reversal of other dunning activities
* is necessary.
  PERFORM call_event_0395 TABLES   it_fkkmaze
                          USING    i_fkkmako
                          CHANGING lv_reverse_error.
  IF lv_reverse_error = abap_true.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
        WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
        RAISING reverse_error.
  ENDIF.

  CALL FUNCTION 'FKK_REVERSE_DUNNING_DATA'
    EXPORTING
      i_laufd     = i_fkkmako-laufd
      i_laufi     = i_fkkmako-laufi
      i_gpart     = i_fkkmako-gpart
      i_vkont     = i_fkkmako-vkont
      i_mazae     = i_fkkmako-mazae
      i_set_mdrkd = i_fkkmako-relea
    EXCEPTIONS
      not_found   = 1.


  CHECK sy-subrc IS INITIAL.

* For OM: Delete the correspondence request
  IF cl_fica_features=>is_om_active( ) = 'X'.
* IF cl_fkk_switch_check=>is_cloud( ) = 'X'.
    CALL FUNCTION 'FKK_REVERSE_DUNNING_CORR'
      EXPORTING
        i_fkkmako     = i_fkkmako
        i_update_task = 'X'
      EXCEPTIONS
        OTHERS        = 0.
    IF sy-subrc <> 0.
* Implement suitable error handling here
    ENDIF.
  ENDIF.

* Counter table for capacity planning
  IF NOT i_fkkmako-mdrkd   IS INITIAL AND
     NOT i_fkkmako-limited IS INITIAL.
    IF i_fkkmako-step_replaced IS INITIAL.
*     Reset deletion mark
      SELECT  SINGLE * FROM fkkstepcount INTO lf_fkkstepcount
             WHERE  gpart     = i_fkkmako-gpart
             AND    vkontgrp  = i_fkkmako-vkontgrp
             AND    vtrefgrp  = i_fkkmako-vtrefgrp
             AND    itemgrp   = i_fkkmako-itemgrp
             AND    grpfield  = i_fkkmako-grpfield
             AND    step      = i_fkkmako-step
             AND    deleted   = 'X'.
      IF sy-subrc IS INITIAL.
        MOVE sy-datum TO lf_fkkstepcount-changedate.
        CLEAR lf_fkkstepcount-deleted.
        UPDATE fkkstepcount FROM lf_fkkstepcount.
      ENDIF.
    ELSE.
*     Reduce counter for replaced step
      SELECT  SINGLE * FROM fkkstepcount INTO lf_fkkstepcount
             WHERE  gpart     = i_fkkmako-gpart
             AND    vkontgrp  = i_fkkmako-vkontgrp
             AND    vtrefgrp  = i_fkkmako-vtrefgrp
             AND    itemgrp   = i_fkkmako-itemgrp
             AND    grpfield  = i_fkkmako-grpfield
             AND    step      = i_fkkmako-step_replaced
             AND    deleted   = space.
      IF sy-subrc IS INITIAL.
        IF lf_fkkstepcount-counter EQ '1'.
          DELETE fkkstepcount FROM lf_fkkstepcount.
        ELSE.
          MOVE sy-datum TO lf_fkkstepcount-changedate.
          SUBTRACT 1 FROM lf_fkkstepcount-counter.
          UPDATE fkkstepcount FROM lf_fkkstepcount.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.

* Increase counter for reversed dunning notice
  IF NOT i_fkkmako-relea IS INITIAL.
    SELECT  SINGLE * FROM fkkstepcount INTO lf_fkkstepcount
           WHERE  gpart     = i_fkkmako-gpart
           AND    vkontgrp  = i_fkkmako-vkontgrp
           AND    vtrefgrp  = i_fkkmako-vtrefgrp
           AND    itemgrp   = i_fkkmako-itemgrp
           AND    grpfield  = i_fkkmako-grpfield
           AND    step      = i_fkkmako-step
           AND    deleted   = space.
    IF NOT sy-subrc IS INITIAL.
*     New entry for this master data group
      CLEAR lf_fkkstepcount.
      MOVE: i_fkkmako-gpart    TO lf_fkkstepcount-gpart,
            i_fkkmako-vkontgrp TO lf_fkkstepcount-vkontgrp,
            i_fkkmako-vtrefgrp TO lf_fkkstepcount-vtrefgrp,
            i_fkkmako-itemgrp  TO lf_fkkstepcount-itemgrp,
            i_fkkmako-grpfield TO lf_fkkstepcount-grpfield,
            i_fkkmako-step     TO lf_fkkstepcount-step.
    ENDIF.
    ADD 1                      TO lf_fkkstepcount-counter.
    MOVE sy-datum              TO lf_fkkstepcount-changedate.
    MODIFY fkkstepcount FROM lf_fkkstepcount.
  ENDIF.

ENDFUNCTION.
