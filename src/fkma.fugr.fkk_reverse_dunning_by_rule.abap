FUNCTION fkk_reverse_dunning_by_rule.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FPRID) TYPE  FPRID_KK OPTIONAL
*"     REFERENCE(I_F_TFK053R03) TYPE  TFK053R03 OPTIONAL
*"     REFERENCE(I_GPART) TYPE  GPART_KK OPTIONAL
*"     REFERENCE(I_T_GPVKVT) TYPE  FKK_T_GPVKVT OPTIONAL
*"     REFERENCE(I_RT_OPBEL) TYPE  FKK_RT_OPBEL OPTIONAL
*"     REFERENCE(I_FIKEY) TYPE  FIKEY_KK
*"     REFERENCE(I_ERROR_MESSAGE) TYPE  XFELD DEFAULT SPACE
*"     REFERENCE(I_TESTRUN) TYPE  XFELD DEFAULT SPACE
*"  EXPORTING
*"     REFERENCE(E_ERROR) TYPE  BOOLE-BOOLE
*"     REFERENCE(E_T_MESSAGE) TYPE  FKK_T_MSG_TEXT
*"  TABLES
*"      E_T_FKKMAKO STRUCTURE  FKKMAKO OPTIONAL
*"      E_T_FKKMAZE STRUCTURE  FKKMAZE OPTIONAL
*"----------------------------------------------------------------------
  TYPES: BEGIN OF type_gpart_vkont,
           gpart TYPE gpart_kk,
           vkont TYPE vkont_kk,
         END OF type_gpart_vkont.
  DATA : l_t_gpart_vkont TYPE TABLE OF type_gpart_vkont WITH HEADER LINE.

  DATA: l_t_fkkmako      LIKE TABLE OF fkkmako WITH HEADER LINE,
        l_t_fkkmako_rev  LIKE TABLE OF fkkmako WITH HEADER LINE,
        l_t_fkkmaze      LIKE TABLE OF fkkmaze WITH HEADER LINE,
        l_t_gpvkvt       TYPE fkk_t_gpvkvt,
        l_t_message      TYPE fkk_t_msg_text,
        l_t_opbel        TYPE TABLE OF fkk_opbel WITH HEADER LINE.

  DATA: l_f_gpvkvt       LIKE fkk_gpvkvt,
        l_f_message      LIKE fkk_msg_text,
        lt_message       TYPE fkk_t_msg_text,
        lv_error         TYPE xfeld.

  DATA: l_ausdt              LIKE sy-datum,
        l_ausdt_last_line    LIKE sy-datum,
        l_mdrkd_last_line    LIKE sy-datum,
        l_applk              LIKE fkkko-applk,
        l_dunning_line_found LIKE boole-boole.



* MOVE: '040115-001' TO i_fikey.
  IF i_fikey IS INITIAL AND i_testrun IS INITIAL.
    MESSAGE e825(>3) WITH 'I_FIKEY' 'FKK_REVERSE_DUNNING_BY_RULE'.
  ENDIF.

* Fill table with business partners and contract accounts
  IF NOT i_t_gpvkvt[] IS INITIAL.
*   Initial GPART not allowed.
    READ TABLE i_t_gpvkvt WITH KEY gpart = space TRANSPORTING NO FIELDS.
    IF sy-subrc IS INITIAL.
      MESSAGE e825(>3) WITH 'I_T_GPVKVT-GPART' 'FKK_REVERSE_DUNNING_BY_RULE'.
    ELSE.
*     Fill GPART/VKONT
      MOVE: i_t_gpvkvt[] TO l_t_gpvkvt[].
      SORT l_t_gpvkvt BY gpart vkont.

      LOOP AT l_t_gpvkvt INTO l_f_gpvkvt.
        IF l_f_gpvkvt-gpart NE l_t_gpart_vkont-gpart OR
           l_f_gpvkvt-vkont NE l_t_gpart_vkont-vkont.
*------ New GPART/VKONT
          IF NOT l_f_gpvkvt-vkont IS INITIAL.
            READ TABLE l_t_gpart_vkont WITH KEY gpart = l_f_gpvkvt-gpart
                                                vkont = space.
            CHECK NOT sy-subrc IS INITIAL.
*---------- VKONT specified for this business partner?
*---------- One line with VKONT = SPACE => VKONT not specified
          ENDIF.

          MOVE: l_f_gpvkvt-gpart TO l_t_gpart_vkont-gpart,
                l_f_gpvkvt-vkont TO l_t_gpart_vkont-vkont.
          APPEND l_t_gpart_vkont.
        ENDIF.
      ENDLOOP.
*---- Refresh help table
      CLEAR   l_f_gpvkvt.
      REFRESH l_t_gpvkvt.
    ENDIF.

  ELSE.
*   Initial GPART not allowed.
    IF i_gpart IS INITIAL.
      MESSAGE e825(>3) WITH 'I_GPART' 'FKK_REVERSE_DUNNING_BY_RULE'.
    ELSE.
*     Fill GPART
      MOVE i_gpart TO l_t_gpart_vkont-gpart.
      APPEND l_t_gpart_vkont.
    ENDIF.
  ENDIF.


* Authorization check for Changing
  AUTHORITY-CHECK OBJECT 'F_KKDU'
                 ID 'FBTCH' FIELD '32'
                 ID 'BEGRU' DUMMY.
  IF sy-subrc <> 0.
    IF NOT i_error_message IS INITIAL.
      MESSAGE e273.
    ELSE.
      MOVE: '>3'  TO l_f_message-msgid,
            'E'   TO l_f_message-msgty,
            '273' TO l_f_message-msgno.
      APPEND l_f_message TO e_t_message.
      MOVE 'X' TO e_error.
      EXIT.
    ENDIF.
  ENDIF.


* Select dunning notices tfk053r03-dpast days ago
  l_ausdt = sy-datum - i_f_tfk053r03-dpast.

* For each business partner/contract account
  LOOP AT l_t_gpart_vkont.

    CLEAR: l_f_gpvkvt, l_t_fkkmako, l_t_fkkmako_rev.
    REFRESH: l_t_gpvkvt, l_t_fkkmako, l_t_fkkmako_rev.


    IF NOT l_t_gpart_vkont-vkont IS INITIAL.
*-- VKONT specified
      MOVE: i_t_gpvkvt[] TO l_t_gpvkvt[].
      DELETE l_t_gpvkvt[] WHERE gpart NE l_t_gpart_vkont-gpart OR
                                vkont NE l_t_gpart_vkont-vkont.
*---- Fill l_t_gpvkvt with entries for one business partner/VKONT
    ENDIF.

    IF NOT i_f_tfk053r03 IS INITIAL.
      SELECT * FROM  fkkmako INTO TABLE l_t_fkkmako
             WHERE gpart  = l_t_gpart_vkont-gpart AND
                   ausdt >= l_ausdt         AND
                   xmsto  = space.
    ELSE.
*---- No customizing for 'days in past'
      SELECT * FROM  fkkmako INTO TABLE l_t_fkkmako
            WHERE gpart  = l_t_gpart_vkont-gpart AND
                  xmsto  = space.
    ENDIF.

*   Items found?
    CHECK sy-subrc EQ 0.
*   Sort latest dunning notice on the top
    SORT l_t_fkkmako BY ausdt DESCENDING.


    CLEAR: l_ausdt_last_line, l_mdrkd_last_line.

    LOOP AT l_t_fkkmako.
*   Reverse only last EXECUTED dunning activity run
      IF NOT i_f_tfk053r03-xlast IS INITIAL  AND
*     Flag 'Only last' is set
         NOT l_mdrkd_last_line IS INITIAL  AND
*        Last reversed item had 'MDRKD' filled
             l_t_fkkmako-ausdt <  l_ausdt_last_line.
*            No other items with the same AUSDT
        EXIT.
      ENDIF.

      CLEAR:   l_t_fkkmaze,
               l_dunning_line_found.
      REFRESH: l_t_fkkmaze.
*---- Get dunning lines
      CALL FUNCTION 'FKK_DB_FKKMAZE_FORALL_FKKMAKO'
        EXPORTING
          x_laufd    = l_t_fkkmako-laufd
          x_laufi    = l_t_fkkmako-laufi
          x_gpart    = l_t_fkkmako-gpart
          x_vkont    = l_t_fkkmako-vkont
          x_mazae    = l_t_fkkmako-mazae
        TABLES
          yt_fkkmaze = l_t_fkkmaze
        EXCEPTIONS
          OTHERS     = 0.

      IF l_t_gpvkvt[] IS INITIAL AND
         i_rt_opbel[] IS INITIAL.
*---- Selection tables not filled
        READ TABLE l_t_fkkmaze WITH KEY xinfo = space
                                        xmsus = space.
        IF sy-subrc IS INITIAL.
          MOVE: 'X' TO l_dunning_line_found.
        ENDIF.

      ELSEIF NOT l_t_gpvkvt[] IS INITIAL   AND
                 i_rt_opbel[] IS INITIAL.
*---- Select with GPART/VKONT/VTREF
        LOOP AT l_t_gpvkvt INTO l_f_gpvkvt.
          IF l_f_gpvkvt-vtref IS INITIAL.
*-------- VTREF not specified
            READ TABLE l_t_fkkmaze WITH KEY
                                   gpart = l_f_gpvkvt-gpart
                                   vkont = l_f_gpvkvt-vkont
                                   xinfo = space
                                   xmsus = space.
          ELSE.
            READ TABLE l_t_fkkmaze WITH KEY
                                   gpart = l_f_gpvkvt-gpart
                                   vkont = l_f_gpvkvt-vkont
                                   vtref = l_f_gpvkvt-vtref
                                   xinfo = space
                                   xmsus = space.
          ENDIF.
          IF sy-subrc IS INITIAL.
            MOVE: 'X' TO l_dunning_line_found.
            EXIT.
          ENDIF.
        ENDLOOP.

      ELSEIF NOT i_rt_opbel[] IS INITIAL.
*---- Select with OPBEL
        LOOP AT l_t_fkkmaze WHERE opbel IN i_rt_opbel AND
                                  xinfo =  space      AND
                                  xmsus =  space.

          IF NOT l_t_gpart_vkont-vkont IS INITIAL.
*-------- Contract accounts processed separetely?
*         Relevant for 'only last dunning notice'
            CHECK l_t_fkkmaze-vkont EQ l_t_gpart_vkont-vkont.
          ENDIF.
          MOVE: 'X' TO l_dunning_line_found.
          EXIT.
        ENDLOOP.
      ENDIF.

      CHECK NOT l_dunning_line_found IS INITIAL.               "relevant lines?

*---- Last AUSDT/MDRKD for reversion of 'only latest printed dunning notice'
      MOVE: l_t_fkkmako-ausdt TO l_ausdt_last_line,
            l_t_fkkmako-mdrkd TO l_mdrkd_last_line.
*---- Append table for reversal
      APPEND l_t_fkkmako TO l_t_fkkmako_rev.
    ENDLOOP.  "Loop at l_t_fkkmako


    REFRESH l_t_message.
*-- EVENT 1290: Additional checks before reversal
    PERFORM dunning_reverse_check TABLES   l_t_fkkmako_rev
                                           l_t_message
                                  USING    i_fprid
                                  CHANGING e_error.

    IF NOT l_t_message[] IS INITIAL.
*---- Append messages from event 1290 to message protocol
      APPEND LINES OF l_t_message TO e_t_message.
    ENDIF.
    CHECK e_error IS INITIAL.
    CHECK NOT l_t_fkkmako_rev[] IS INITIAL.
    SORT l_t_fkkmako_rev BY ausdt DESCENDING.

    LOOP AT l_t_fkkmako_rev.

      CLEAR:   l_t_fkkmaze.
      REFRESH: l_t_fkkmaze.
*---- Get dunning lines
      CALL FUNCTION 'FKK_DB_FKKMAZE_FORALL_FKKMAKO'
        EXPORTING
          x_laufd    = l_t_fkkmako_rev-laufd
          x_laufi    = l_t_fkkmako_rev-laufi
          x_gpart    = l_t_fkkmako_rev-gpart
          x_vkont    = l_t_fkkmako_rev-vkont
          x_mazae    = l_t_fkkmako_rev-mazae
        TABLES
          yt_fkkmaze = l_t_fkkmaze
        EXCEPTIONS
          OTHERS     = 0.

*---- Later dunning notice found?
      PERFORM check_later_dunning_notice TABLES   l_t_fkkmaze
                                                  e_t_fkkmaze
                                         USING    l_t_fkkmako_rev-gpart
                                         CHANGING l_f_message.
      IF NOT l_f_message IS INITIAL.
        IF NOT i_error_message IS INITIAL.
          MESSAGE ID l_f_message-msgid TYPE l_f_message-msgty
                                     NUMBER l_f_message-msgno
                                       WITH l_f_message-msgv1
                                            l_f_message-msgv2
                                            l_f_message-msgv3
                                            l_f_message-msgv4.
        ELSE.
          APPEND l_f_message TO e_t_message.
          CLEAR l_f_message.
          MOVE 'X' TO e_error.
          EXIT.
        ENDIF.
      ENDIF.


      IF NOT i_testrun IS INITIAL.
*------ Fill Tables with reversed dunning notices for test run
        APPEND l_t_fkkmako_rev TO e_t_fkkmako.
        APPEND LINES OF l_t_fkkmaze TO e_t_fkkmaze.

*---- Production run
      ELSE.
*------ Mahnkopf sperren
        CALL FUNCTION 'ENQUEUE_EFKKMAKO2'
          EXPORTING
            mode_fkkmako   = 'E'
            mandt          = sy-mandt
            laufd          = l_t_fkkmako_rev-laufd
            laufi          = l_t_fkkmako_rev-laufi
            gpart          = l_t_fkkmako_rev-gpart
            vkont          = l_t_fkkmako_rev-vkont
            mazae          = l_t_fkkmako_rev-mazae
          EXCEPTIONS
            foreign_lock   = 1
            system_failure = 2
            OTHERS         = 3.
        IF sy-subrc <> 0.
          IF NOT i_error_message IS INITIAL.
            MESSAGE e293.
          ELSE.
            MOVE: '>3'  TO l_f_message-msgid,
                  'E'   TO l_f_message-msgty,
                  '293' TO l_f_message-msgno.
            APPEND l_f_message TO e_t_message.
            CLEAR l_f_message.
            MOVE 'X' TO e_error.
            EXIT.
          ENDIF.
        ENDIF.

        CALL FUNCTION 'FKK_GET_APPLICATION'
          IMPORTING
            e_applk = l_applk
          EXCEPTIONS
            OTHERS  = 0.

        CALL FUNCTION 'FKK_REVERSE_DUNNING_HIST_ENTRY'
          EXPORTING
            i_fkkmako                  = l_t_fkkmako_rev
            i_applk                    = l_applk
            i_fikey                    = i_fikey
            i_nocheck_later_notice     = 'X'
            i_ignore_reverse_error     = i_f_tfk053r03-xcrdt
          TABLES
            it_fkkmaze                 = l_t_fkkmaze
            et_opbel                   = l_t_opbel
          EXCEPTIONS
            not_found                  = 1
            reverse_error              = 2
            later_dunning_notice_found = 3
            credit_rating_error        = 4
            error_message              = 5
            OTHERS                     = 6.

        IF sy-subrc = 0.
*-------- Fill Tables with reversed dunning notices
          MOVE 'X' TO l_t_fkkmako_rev-xmsto.
          APPEND l_t_fkkmako_rev TO e_t_fkkmako.
          APPEND LINES OF l_t_fkkmaze TO e_t_fkkmaze.
*-------- Success message
          MOVE: '>3'     TO l_f_message-msgid,
                'S'      TO l_f_message-msgty,
                '267'    TO l_f_message-msgno,
                l_t_fkkmako_rev-laufd TO l_f_message-msgv1,
                l_t_fkkmako_rev-laufi TO l_f_message-msgv2,
                l_t_fkkmako_rev-gpart TO l_f_message-msgv3,
                l_t_fkkmako_rev-vkont TO l_f_message-msgv4.
          APPEND l_f_message TO e_t_message.
          CLEAR  l_f_message.
          IF 1 = 2.
            MESSAGE s267(>3).                               "#EC *
          ENDIF.

*-------- Create credit note
          IF NOT i_f_tfk053r03-xcrdt IS INITIAL AND
             NOT l_t_opbel[] IS INITIAL.
            LOOP AT l_t_opbel.
              REFRESH l_t_message.
              PERFORM credit_note_create TABLES l_t_message
                                         USING  i_fprid
                                                i_fikey
                                                l_t_opbel.
              CHECK NOT l_t_message[] IS INITIAL.
*------------ Append messages from event 1280 to message protocol (no EXIT)
              APPEND LINES OF l_t_message TO e_t_message.
            ENDLOOP.
          ENDIF.

        ELSE.
          CALL FUNCTION 'DEQUEUE_EFKKMAKO2'
            EXPORTING
              mode_fkkmako = 'E'
              mandt        = sy-mandt
              laufd        = l_t_fkkmako_rev-laufd
              laufi        = l_t_fkkmako_rev-laufi
              gpart        = l_t_fkkmako_rev-gpart
              vkont        = l_t_fkkmako_rev-vkont
              mazae        = l_t_fkkmako_rev-mazae
            EXCEPTIONS
              OTHERS       = 0.

          IF NOT i_error_message IS INITIAL.
            MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
          ELSE.
            MOVE: sy-msgid TO l_f_message-msgid,
                  'E'      TO l_f_message-msgty,
                  sy-msgno TO l_f_message-msgno,
                  sy-msgv1 TO l_f_message-msgv1,
                  sy-msgv2 TO l_f_message-msgv2,
                  sy-msgv3 TO l_f_message-msgv3,
                  sy-msgv4 TO l_f_message-msgv4.
            APPEND l_f_message TO e_t_message.
            CLEAR l_f_message.
            MOVE 'X' TO e_error.
            EXIT.
          ENDIF.
        ENDIF.

      ENDIF.     "Production run

    ENDLOOP.   "Loop at l_t_fkkmako_rev

    IF NOT e_error IS INITIAL.
      EXIT.
    ENDIF.
  ENDLOOP.   "Loop at l_t_gpart


* Message text
  DATA: l_f_msg_log  LIKE msg_log,
        l_f_msg_text LIKE msg_text.

  IF NOT e_error IS INITIAL.
*-- Delete success messages -> ROLLBACK
    DELETE e_t_message WHERE msgty EQ 'S'.
    REFRESH e_t_fkkmako.
    REFRESH e_t_fkkmaze.
  ELSE.
*   Update BW
    CALL FUNCTION 'FKK_BWDUN_DELTA_QUEUE_UPDATE'
      EXPORTING
        iv_xsimu   = i_testrun
        iv_xcommit = ' '
        iv_xlast   = 'X'
        it_fkkmako = e_t_fkkmako[]
      IMPORTING
        ev_error   = lv_error
        et_message = lt_message.

    IF NOT lv_error IS INITIAL.
*     In case of error add messages to log
      APPEND LINES OF lt_message TO e_t_message.
    ENDIF.
  ENDIF.

  IF NOT e_t_message[] IS INITIAL.
    LOOP AT e_t_message INTO l_f_message.

      MOVE-CORRESPONDING l_f_message TO l_f_msg_log.
      CALL FUNCTION 'MESSAGE_TEXTS_READ'
        EXPORTING
          msg_log_imp  = l_f_msg_log
        IMPORTING
          msg_text_exp = l_f_msg_text.

      MOVE: l_f_msg_text-msgtx TO l_f_message-text.
      MODIFY e_t_message FROM l_f_message TRANSPORTING text.

    ENDLOOP.
  ENDIF.


ENDFUNCTION.
