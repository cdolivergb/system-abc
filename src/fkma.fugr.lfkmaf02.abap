*----------------------------------------------------------------------*
***INCLUDE LFKMAF02 .
*----------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Form  get_new_dunning_level
*&---------------------------------------------------------------------*
*       This form is used if the grouping of items should depend on
*       the next dunning level.
*       Use Event 0304 to determine the next dunning level
*----------------------------------------------------------------------*
FORM get_new_dunning_level USING    i_fkkmavs TYPE fkkmavs
                           CHANGING e_mahnn TYPE mahnn_kk
                                    e_mstnn TYPE mstnn_kk
                                    e_xlmst TYPE xlmst_kk.

  READ TABLE t_fbstab_0304 INDEX 1.
  IF sy-subrc <> 0.
    PERFORM function_module_determine
              TABLES t_fbstab_0304
              USING g_applk '0304'.
  ENDIF.
  LOOP AT t_fbstab_0304.
*   Call event 0304 without the tables because the
*   dunning groups are not determined yet.
    CALL FUNCTION t_fbstab_0304-funcc
         EXPORTING
              para_0300     = g_para_0300
              i_fkkmavs     = i_fkkmavs
         IMPORTING
              e_xlmst       = e_xlmst
*         tables
*              it_fkkmavs    = t_fkkmavs
         CHANGING
              c_mahnn       = e_mahnn
              c_mstnn       = e_mstnn
         EXCEPTIONS
              error_message = 1
              OTHERS        = 2.
    IF sy-subrc NE 0.
      MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.
  ENDLOOP.
* Verwendungsnachweis
  SET EXTENDED CHECK OFF.
  IF 1 = 0.  CALL FUNCTION 'FKK_SAMPLE_0304'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                    " get_new_dunning_level
*&---------------------------------------------------------------------*
*&      Form  check_later_dunning_notice
*&---------------------------------------------------------------------*
*       Check if a later dunning notice exists for one of the dunning
*       lines
*----------------------------------------------------------------------*
FORM check_later_dunning_notice  TABLES   u_t_fkkmaze     STRUCTURE fkkmaze
                                          u_t_fkkmaze_rev STRUCTURE fkkmaze
                                 USING    u_gpart         TYPE      gpart_kk
                                 CHANGING c_f_message     TYPE      fkk_msg_text.

  DATA: BEGIN OF short_maze_struc,
              laufd LIKE fkkmaze-laufd,
              laufi LIKE fkkmaze-laufi,
              opbel LIKE fkkmaze-opbel,
              opupw LIKE fkkmaze-opupw,
              opupk LIKE fkkmaze-opupk,
              opupz LIKE fkkmaze-opupz.
  DATA  END OF short_maze_struc.
  DATA later_maze LIKE short_maze_struc.
  DATA l_item_key   TYPE char25.
  DATA l_laufd_text TYPE char10.

* Check if the present dunning notice may be reversed
* It is always allowed to reverse a non-executed dunning notice
* Prepare an internal table of dunning lines without non-executed lines
  DATA lt_fkkmaze LIKE fkkmaze OCCURS 0.
  lt_fkkmaze[] = u_t_fkkmaze[].
  DELETE lt_fkkmaze WHERE mdrkd = '00000000'.

* Are there any dunning lines?
  DESCRIBE TABLE lt_fkkmaze.      " this command fills SY-TFILL
  IF sy-tfill > 0.
*   Check for later dunning notices
    SELECT * FROM fkkmaze
             INTO CORRESPONDING FIELDS OF later_maze
                       FOR ALL ENTRIES IN lt_fkkmaze
                       WHERE opbel = lt_fkkmaze-opbel
                       AND   opupw = lt_fkkmaze-opupw
                       AND   opupk = lt_fkkmaze-opupk
                       AND   opupz = lt_fkkmaze-opupz
                       AND (          mdrkd > lt_fkkmaze-mdrkd
                             OR (     mdrkd = '00000000'
                                  AND ausdt > lt_fkkmaze-ausdt )
                             OR (     mdrkd = lt_fkkmaze-mdrkd
                                  AND ausdt > lt_fkkmaze-ausdt ) )
                       AND   xmsto = space
                       AND   mansp = space
                       AND   xinfo = space.

      IF NOT u_t_fkkmaze_rev[] IS INITIAL.
*---- Dunning lines to be reversed in this transaction
        READ TABLE u_t_fkkmaze_rev WITH KEY laufd = later_maze-laufd
                                            laufi = later_maze-laufi
                                            opbel = later_maze-opbel
                                            opupw = later_maze-opupw
                                            opupk = later_maze-opupk
                                            opupz = later_maze-opupz.
        IF sy-subrc IS INITIAL.
*------ Dunning line was already selected for reversal
          CONTINUE.
        ENDIF.
      ENDIF.

      CONCATENATE later_maze-opbel
                  later_maze-opupw
                  later_maze-opupk
                  later_maze-opupz INTO l_item_key SEPARATED BY '/'.
      WRITE later_maze-laufd TO l_laufd_text.
      MOVE: '>3'             TO c_f_message-msgid,
            'E'              TO c_f_message-msgty,
            '324'            TO c_f_message-msgno,
            l_item_key       TO c_f_message-msgv1,
            u_gpart          TO c_f_message-msgv2,
            l_laufd_text     TO c_f_message-msgv3,
            later_maze-laufi TO c_f_message-msgv4.
      EXIT.
    ENDSELECT.
  ENDIF.


ENDFORM.                    " check_later_dunning_notice

*&---------------------------------------------------------------------*
*&      Form  credit_note_create
*&---------------------------------------------------------------------*
*       Create credit note for the documents which could not be reversed
*       EVENT 1280
*----------------------------------------------------------------------*
FORM credit_note_create  TABLES c_t_message STRUCTURE fkk_msg_text
                         USING  u_fprid     TYPE      fprid_kk
                                u_fikey     TYPE      fikey_kk
                                u_opbel     TYPE      fkk_opbel.

  DATA:    l_t_dfkkop   LIKE TABLE OF dfkkop,
           l_t_message TYPE fkk_t_msg_text.

  STATICS: s_t_fbstab LIKE TABLE OF tfkfbc WITH HEADER LINE.
  STATICS: s_applk    LIKE fkkko-applk.


  SELECT * FROM dfkkop INTO TABLE l_t_dfkkop
                       WHERE opbel = u_opbel.

* for cross reference purpose only
  SET EXTENDED CHECK OFF.
  IF 1 = 2.
    CALL FUNCTION 'FKK_SAMPLE_1280'.
  ENDIF.
  SET EXTENDED CHECK ON.

  IF s_applk IS INITIAL.
    CALL FUNCTION 'FKK_GET_APPLICATION'
      IMPORTING
        e_applk = s_applk.
  ENDIF.

  IF s_t_fbstab[] IS INITIAL.
    CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
      EXPORTING
        i_fbeve  = '1280'
        i_applk  = s_applk
      TABLES
        t_fbstab = s_t_fbstab.
  ENDIF.

  LOOP AT s_t_fbstab.
    CALL FUNCTION s_t_fbstab-funcc
      EXPORTING
        i_fprid    = u_fprid
        i_actid    = '03'
        i_fikey    = u_fikey
        i_upd_task = 'X'
      IMPORTING
*       E_OPBEL      =
        e_message  = l_t_message
      TABLES
        t_fkkop    = l_t_dfkkop.

    IF NOT l_t_message[] IS INITIAL.
      APPEND LINES OF l_t_message TO c_t_message.
      REFRESH l_t_message.
    ENDIF.
  ENDLOOP.


ENDFORM.                    " credit_note_create
*&---------------------------------------------------------------------*
*&      Form  dunning_reverse_check
*&---------------------------------------------------------------------*
*       Additional checks before reversal
*       EVENT 1290
*----------------------------------------------------------------------*
FORM dunning_reverse_check  TABLES   c_t_fkkmako STRUCTURE fkkmako
                                     c_t_message STRUCTURE fkk_msg_text
                            USING    u_fprid     TYPE      fprid_kk
                            CHANGING c_error     TYPE      boole-boole.

  DATA:    l_t_message TYPE fkk_t_msg_text.

  STATICS: s_t_fbstab LIKE TABLE OF tfkfbc WITH HEADER LINE.
  STATICS: s_applk    LIKE fkkko-applk.

* for cross reference purpose only
  SET EXTENDED CHECK OFF.
  IF 1 = 2.
    CALL FUNCTION 'FKK_SAMPLE_1290'.
  ENDIF.
  SET EXTENDED CHECK ON.

  IF s_applk IS INITIAL.
    CALL FUNCTION 'FKK_GET_APPLICATION'
      IMPORTING
        e_applk = s_applk.
  ENDIF.

  IF s_t_fbstab[] IS INITIAL.
    CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
      EXPORTING
        i_fbeve  = '1290'
        i_applk  = s_applk
      TABLES
        t_fbstab = s_t_fbstab.
  ENDIF.

  LOOP AT s_t_fbstab.
    CALL FUNCTION s_t_fbstab-funcc
      EXPORTING
        i_fprid     = u_fprid
      IMPORTING
        e_error     = c_error
        e_t_message = l_t_message
      TABLES
        c_t_fkkmako = c_t_fkkmako.


    IF NOT l_t_message[] IS INITIAL.
      APPEND LINES OF l_t_message TO c_t_message.
      REFRESH l_t_message.
    ENDIF.

    IF NOT c_error IS INITIAL.
      EXIT.
    ENDIF.
  ENDLOOP.

ENDFORM.                    " dunning_reverse_check
*&---------------------------------------------------------------------*
*&      Form  EVENT_0396
*&---------------------------------------------------------------------*
*       Customer check if the reversal of dunning notice is allowed
*----------------------------------------------------------------------*
FORM EVENT_0396 TABLES   c_t_fkkmaze STRUCTURE fkkmaze
                USING    u_applk     LIKE      fkkko-applk
                         u_fkkmako   TYPE      fkkmako.

  DATA: l_f_applk    LIKE fkkko-applk.
  STATICS: s_t_fbstab LIKE TABLE OF tfkfbc WITH HEADER LINE.

* for cross reference purpose only
  SET EXTENDED CHECK OFF.
  IF 1 = 2.
    CALL FUNCTION 'FKK_SAMPLE_0396'.
  ENDIF.
  SET EXTENDED CHECK ON.

  IF u_applk IS INITIAL.
    CALL FUNCTION 'FKK_GET_APPLICATION'
      IMPORTING
        e_applk = l_f_applk.
  ELSE.
    l_f_applk = u_applk.
  ENDIF.

  IF s_t_fbstab[] IS INITIAL.
    CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
      EXPORTING
        i_fbeve  = '0396'
        i_applk  = l_f_applk
      TABLES
        t_fbstab = s_t_fbstab.
  ENDIF.

  LOOP AT s_t_fbstab.
    CALL FUNCTION s_t_fbstab-funcc
      EXPORTING
        i_fkkmako     = u_fkkmako
      TABLES
        it_fkkmaze = c_t_fkkmaze
      EXCEPTIONS
        reversal_not_allowed = 1
        others               = 2.

    IF SY-SUBRC <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty
                                 NUMBER sy-msgno
                                   WITH sy-msgv1
                                        sy-msgv2
                                        sy-msgv3
                                        sy-msgv4
        RAISING reverse_error.
    ENDIF.
  ENDLOOP.

ENDFORM.                    " EVENT_0396
