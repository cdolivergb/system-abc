*&---------------------------------------------------------------------*
*& Include          RFKK_DELETE_MAKOMAZE_PROT_SAPJ
*& Based on         RFKKFACTFILE_SUB_PROTOCOL_MF01
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Form  PROTOCOL_INIT
*&---------------------------------------------------------------------*

FORM protocol_init
  USING
    p_subobject     TYPE balsubobj
  CHANGING
    p_balloghndl    TYPE balloghndl.

  DATA: ls_bal_s_log    TYPE bal_s_log.    "structure for LOG header

* initialize application log ...........................................
  ls_bal_s_log-extnumber = sy-cprog.
  ls_bal_s_log-aldate    = sy-datum.
  ls_bal_s_log-altime    = sy-uzeit.
  ls_bal_s_log-aluser    = sy-uname.
  ls_bal_s_log-alprog    = sy-cprog.
  ls_bal_s_log-object    = 'FICA'.
  ls_bal_s_log-subobject = p_subobject.

  CALL FUNCTION 'BAL_LOG_CREATE'
    EXPORTING
      i_s_log      = ls_bal_s_log
    IMPORTING
      e_log_handle = p_balloghndl
    EXCEPTIONS
      OTHERS       = 1.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
             WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

    "Add Application Log in SAPJ
  IF sy-batch = abap_true.
    CALL FUNCTION 'BP_ADD_APPL_LOG_HANDLE'
      EXPORTING
        loghandle = p_balloghndl
      EXCEPTIONS
        OTHERS    = 1.
    IF sy-subrc NE 0.
      MESSAGE e002(apj_fw).
    ENDIF.
  ENDIF.

ENDFORM.                    " PROTOCOL_INIT
*&---------------------------------------------------------------------*
*&      Form  PROTOCOL_SAVE
*&---------------------------------------------------------------------*
FORM protocol_save USING p_balloghndl  TYPE  balloghndl.

  DATA lt_log_handle       TYPE bal_t_logh.

  REFRESH lt_log_handle.
  APPEND p_balloghndl TO lt_log_handle.

  CALL FUNCTION 'BAL_DB_SAVE'
    EXPORTING
      i_t_log_handle   = lt_log_handle
    EXCEPTIONS
      log_not_found    = 1
      save_not_allowed = 2
      numbering_error  = 3
      OTHERS           = 4.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    "protocol_save

*&---------------------------------------------------------------------*
*&      Form  PROTOCOL_DISPLAY
*&---------------------------------------------------------------------*
FORM protocol_display USING p_balloghndl  TYPE  balloghndl.
  DATA:
    l_s_display_profile TYPE bal_s_prof,
    lt_log_handle       TYPE bal_t_logh,
    l_s_fcat            TYPE bal_s_fcat.

* get standard display profile
  CALL FUNCTION 'BAL_DSP_PROFILE_SINGLE_LOG_GET'
    IMPORTING
      e_s_display_profile = l_s_display_profile
    EXCEPTIONS
      OTHERS              = 1.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.


* show log file only for the latest balloghndl
  REFRESH lt_log_handle.
  APPEND p_balloghndl TO lt_log_handle.
  CALL FUNCTION 'BAL_DSP_LOG_DISPLAY'
    EXPORTING
*     I_S_LOG_FILTER      =
*     I_T_LOG_CONTEXT_FILTER =
*     I_S_MSG_FILTER      =
*     I_T_MSG_CONTEXT_FILTER =
      i_t_log_handle      = lt_log_handle
*     I_T_MSG_HANDLE      =
      i_s_display_profile = l_s_display_profile
    EXCEPTIONS
      OTHERS              = 1.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.
ENDFORM.                    " PROTOCOL_DISPLAY

*&---------------------------------------------------------------------*
*&      Form  PROTOCOL_MESSAGE_ADD
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*

FORM protocol_message_add USING p_balloghndl  TYPE  balloghndl
                       VALUE(p_probclass) TYPE bal_s_msg-probclass
                                p_msgty       TYPE  sy-msgty
                                p_msgid       TYPE  sy-msgid
                                p_msgno       TYPE  sy-msgno
                                p_level       TYPE ballevel
                                p_msgv1
                                p_msgv2
                                p_msgv3
                                p_msgv4.

  DATA:
  l_s_msg TYPE bal_s_msg.

* define data of message for application log
  l_s_msg-msgty     = p_msgty.
  l_s_msg-msgid     = p_msgid.
  l_s_msg-msgno     = p_msgno.
  l_s_msg-msgv1     = p_msgv1.
  l_s_msg-msgv2     = p_msgv2.
  l_s_msg-msgv3     = p_msgv3.
  l_s_msg-msgv4     = p_msgv4.
  l_s_msg-detlevel  = p_level.
  l_s_msg-probclass = p_probclass.

* add this message to log file

  CALL FUNCTION 'BAL_LOG_MSG_ADD'
    EXPORTING
      i_log_handle  = p_balloghndl
      i_s_msg       = l_s_msg
    EXCEPTIONS
      log_not_found = 1
      OTHERS        = 2.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.


ENDFORM.                    " PROTOCOL_MESSAGE_ADD
