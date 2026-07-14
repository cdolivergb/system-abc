**************************************************
**Transfers entries of table dffkcfduntel
**************************************************
REPORT rfkkmadutltranf.


PARAMETERS: p_laufd  TYPE fkkmako-laufd OBLIGATORY,
            p_laufi  TYPE fkkmako-laufi OBLIGATORY,
            p_stdbk  TYPE fkkmako-stdbk,
            p_all    TYPE all_telitems_kk,
            p_output TYPE xfeld DEFAULT 'X' NO-DISPLAY,
* Hier ist vorgesehen, beim Aufruf des Reports aus event 1799
* das Anwendungsprotokoll des Mahnlaufes zu befuellen:
            p_pr1799 TYPE xfeld DEFAULT ' ' NO-DISPLAY,
            p_probcl TYPE fkk_mad_appllog-probclass NO-DISPLAY,
            p_rfc    TYPE rfcdes-rfcdest,
            p_codu   TYPE xfeld DEFAULT space.


DATA: l_transfered    TYPE sy-dbcnt,
      l_lines         TYPE sy-dbcnt,
      lrt_bukrs       TYPE fkk_rt_bukrs,
      lr_bukrs        TYPE fkkr_bukrs,
      lt_dfkkcfduntel LIKE dfkkcfduntel OCCURS 10000 WITH HEADER LINE,
      l_text TYPE string.

DATA max_state LIKE dfkkcfduntel-state.

FIELD-SYMBOLS: <dfkkcfduntel> TYPE dfkkcfduntel.

INITIALIZATION.

  DATA dunning_runkey TYPE fkk_mad_runkey.

  CLEAR dunning_runkey.
* It is useful to have the run ID selection filled
* automatically. First try with dunning proposal run:
  GET PARAMETER ID 'FKKMADMAHN' FIELD dunning_runkey.
  IF NOT dunning_runkey IS INITIAL AND
                  p_laufd IS INITIAL AND
                  p_laufi IS INITIAL.
    p_laufd = dunning_runkey+4(8).
    p_laufi = dunning_runkey+12(6).
  ELSE.
*   Second try with correspondence dunning run
    GET PARAMETER ID '8CO' FIELD dunning_runkey.
    IF NOT dunning_runkey IS INITIAL AND
                    p_laufd IS INITIAL AND
                    p_laufi IS INITIAL.
      p_laufd = dunning_runkey+4(8).
      p_laufi = dunning_runkey+12(6).
    ENDIF.
  ENDIF.


AT SELECTION-SCREEN.

START-OF-SELECTION.

  IF NOT p_stdbk IS INITIAL.
*   Authority check for transfering entries for selected company code
    AUTHORITY-CHECK OBJECT 'F_KKDUTL'
         ID 'ACTVT' FIELD '61'
         ID 'BUKRS' FIELD p_stdbk.
    IF sy-subrc NE 0.
      MESSAGE e059(>3) WITH 'F_KKDUTL' '61' p_stdbk.
      SET SCREEN 0.
      LEAVE SCREEN.
    ENDIF.
    CLEAR lr_bukrs.
    lr_bukrs-sign = 'I'.
    lr_bukrs-option = 'EQ'.
    lr_bukrs-low = p_stdbk.
    REFRESH lrt_bukrs.
    APPEND lr_bukrs TO lrt_bukrs.
  ELSE.
*   Authority check for transfering entries for all company codes
    AUTHORITY-CHECK OBJECT 'F_KKDUTL'
         ID 'ACTVT' FIELD '61'
         ID 'BUKRS' FIELD '*'.
    IF sy-subrc NE 0.
      MESSAGE e059(>3) WITH 'F_KKDUTL' '61' '*'.
      SET SCREEN 0.
      LEAVE SCREEN.
    ENDIF.
    REFRESH lrt_bukrs.
  ENDIF.

* Determine event function module for transferal
  DATA  l_applk TYPE fkkko-applk.
  DATA:  t_fbstab_9010 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
  DATA:  t_fbstab_9012 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
  DATA:  t_fbstab_9013 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
  DATA   l_msg_open TYPE fimsg.
  DATA   l_msg_close TYPE fimsg.
  DATA   l_msg_transfer TYPE fimsg.

  CALL FUNCTION 'FKK_GET_APPLICATION'
    IMPORTING
      e_applk = l_applk.
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve  = '9010'
      i_applk  = l_applk
    TABLES
      t_fbstab = t_fbstab_9010.
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve  = '9012'
      i_applk  = l_applk
    TABLES
      t_fbstab = t_fbstab_9012.
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve  = '9013'
      i_applk  = l_applk
    TABLES
      t_fbstab = t_fbstab_9013.

  IF p_all = 'X'.
    max_state = '99'.  " no restriction
  ELSE.
    max_state = '02'.  " not status DONE or TRANSFERRED (03/04)
  ENDIF.
* Select all relevant entries into internal table:
  IF p_codu IS INITIAL.
*   Normal dunning
    SELECT * FROM dfkkcfduntel INTO TABLE lt_dfkkcfduntel"#EC CI_NOFIRST
                             WHERE laufd = p_laufd
                             AND   laufi = p_laufi
                             AND   stdbk IN lrt_bukrs
                             AND   cotyp = space " without COTYP
                             AND   state <= max_state.
  ELSE.
*   Correspondence dunning
    SELECT * FROM dfkkcfduntel INTO TABLE lt_dfkkcfduntel"#EC CI_NOFIRST
                             WHERE laufd = p_laufd
                             AND   laufi = p_laufi
                             AND   stdbk IN lrt_bukrs
                             AND   cotyp <> space " with COTYP
                             AND   state <= max_state.
  ENDIF.

  IF sy-subrc = 0.
*   At least one entry found.
*   Number of processsed lines
    DESCRIBE TABLE lt_dfkkcfduntel LINES l_lines.

*   Execute header event (opening event):
    LOOP AT t_fbstab_9012.      " (should be only 1 function module)
      CALL FUNCTION t_fbstab_9012-funcc
        EXPORTING
          i_laufd         = p_laufd
          i_laufi         = p_laufi
          i_stdbk         = p_stdbk
          i_codu          = p_codu
          i_rfcdest       = p_rfc
        TABLES
          it_dfkkcfduntel = lt_dfkkcfduntel
        EXCEPTIONS
          not_successful  = 1
          OTHERS          = 2.
      IF sy-subrc <> 0.
        l_msg_open-msgid = sy-msgid.
        l_msg_open-msgty = sy-msgty.
        l_msg_open-msgno = sy-msgno.
        l_msg_open-msgv1 = sy-msgv1.
        l_msg_open-msgv2 = sy-msgv2.
        l_msg_open-msgv3 = sy-msgv3.
        l_msg_open-msgv4 = sy-msgv4.
      ELSE.
        CLEAR l_msg_open.
      ENDIF.
    ENDLOOP.
*   Where-used
    SET EXTENDED CHECK OFF.
    IF 0 = 1. CALL FUNCTION 'FKK_SAMPLE_9012'. ENDIF.
    SET EXTENDED CHECK ON.
    COMMIT WORK.

*   Process all entries
    READ TABLE t_fbstab_9010 INDEX 1.
    CALL FUNCTION t_fbstab_9010-funcc
      EXPORTING
        i_rfcdest       = p_rfc
        i_codu          = p_codu
      TABLES
        rt_dfkkcfduntel = lt_dfkkcfduntel
      EXCEPTIONS
        transfer_failed = 1
        OTHERS          = 2.
*   The returncode determines whether the transfer was successful
    IF NOT sy-subrc IS INITIAL.
      l_msg_transfer-msgid = sy-msgid.
      l_msg_transfer-msgty = sy-msgty.
      l_msg_transfer-msgno = sy-msgno.
      l_msg_transfer-msgv1 = sy-msgv1.
      l_msg_transfer-msgv2 = sy-msgv2.
      l_msg_transfer-msgv3 = sy-msgv3.
      l_msg_transfer-msgv4 = sy-msgv4.
    ELSE.
*     get successfull entries
      LOOP AT lt_dfkkcfduntel ASSIGNING <dfkkcfduntel>
                              WHERE state =      '04'.
        l_transfered = l_transfered + 1.
        CLEAR <dfkkcfduntel>-workstate.
      ENDLOOP.
*   Where-used
      SET EXTENDED CHECK OFF.
      IF 0 = 1. CALL FUNCTION 'FKK_SAMPLE_9010'. ENDIF.
      SET EXTENDED CHECK ON.
      COMMIT WORK.

*   Execute footer event (closing event):
      LOOP AT t_fbstab_9013.      " (should be only 1 function module)
        CALL FUNCTION t_fbstab_9013-funcc
          EXPORTING
            i_rfcdest      = p_rfc
          EXCEPTIONS
            not_successful = 1
            OTHERS         = 2.
        IF sy-subrc <> 0.
          l_msg_close-msgid = sy-msgid.
          l_msg_close-msgty = sy-msgty.
          l_msg_close-msgno = sy-msgno.
          l_msg_close-msgv1 = sy-msgv1.
          l_msg_close-msgv2 = sy-msgv2.
          l_msg_close-msgv3 = sy-msgv3.
          l_msg_close-msgv4 = sy-msgv4.
        ELSE.
          CLEAR l_msg_close.
        ENDIF.
      ENDLOOP.
*   Where-used
      SET EXTENDED CHECK OFF.
      IF 0 = 1. CALL FUNCTION 'FKK_SAMPLE_9013'. ENDIF.
      SET EXTENDED CHECK ON.
*   Update data base table
      UPDATE dfkkcfduntel FROM TABLE lt_dfkkcfduntel.
      COMMIT WORK.
    ENDIF.
  ENDIF.

  IF p_output = 'X'.
*   Give a small output to inform user
    DATA: l_t_comments TYPE TABLE OF fkk_comment WITH HEADER LINE,
          l_header TYPE char100.

    WRITE: text-200 TO l_header.
*   Message for Open event
    IF NOT l_msg_open IS INITIAL.
      WRITE text-100 TO l_t_comments.
      APPEND l_t_comments.
      WRITE text-101 TO l_t_comments.
      APPEND l_t_comments.
      CONCATENATE l_msg_open-msgid l_msg_open-msgno
                  l_msg_open-msgv1 l_msg_open-msgv2
                  l_msg_open-msgv3 l_msg_open-msgv4
             INTO l_t_comments SEPARATED BY space.
      APPEND l_t_comments.
      CLEAR l_t_comments.
      APPEND l_t_comments.
    ENDIF.

    MOVE l_lines TO l_text.
    CONCATENATE text-002 l_text INTO l_t_comments
                                SEPARATED BY space.
    APPEND l_t_comments.

    MOVE l_transfered TO l_text.
    CONCATENATE text-001 l_text INTO l_t_comments
                                SEPARATED BY space.
    APPEND l_t_comments.

*   Message for Transfer event
    IF NOT l_msg_transfer IS INITIAL.
      CLEAR l_t_comments.
      APPEND l_t_comments.
      WRITE: text-103 TO l_t_comments.
      APPEND l_t_comments.
      WRITE: text-101 TO l_t_comments.
      APPEND l_t_comments.
      CONCATENATE l_msg_transfer-msgid l_msg_transfer-msgno
                  l_msg_transfer-msgv1 l_msg_transfer-msgv2
                  l_msg_transfer-msgv3 l_msg_transfer-msgv4
             INTO l_t_comments SEPARATED BY space.
      APPEND l_t_comments.
    ENDIF.

*   Message for Close event
    IF NOT l_msg_close IS INITIAL.
      CLEAR l_t_comments.
      APPEND l_t_comments.
      WRITE: text-102 TO l_t_comments.
      APPEND l_t_comments.
      WRITE: text-101 TO l_t_comments.
      APPEND l_t_comments.
      CONCATENATE l_msg_close-msgid l_msg_close-msgno
                  l_msg_close-msgv1 l_msg_close-msgv2
                  l_msg_close-msgv3 l_msg_close-msgv4
             INTO l_t_comments SEPARATED BY space.
      APPEND l_t_comments.
    ENDIF.

    PERFORM write_text(rfkk_alv_simple_texts) TABLES l_t_comments
                                              USING  l_header.
  ENDIF.

  IF p_pr1799 = 'X'.
*   Report has been called at the end of a mass activity
*   Here we have the possibility to add messages to the
*   application protocol.
*   (some coding like function module FKK_TOTAL_DUNN_STATISTIC_1799)
*   ...
  ENDIF.
* End
