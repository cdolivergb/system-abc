*----------------------------------------------------------------------*
*   INCLUDE LFKMAFE0                                                   *
*----------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Form  EVENT_0395
*&---------------------------------------------------------------------*
FORM call_event_0395 TABLES   it_fkkmaze      STRUCTURE fkkmaze
                     USING    i_fkkmako       STRUCTURE fkkmako
                     CHANGING e_reverse_error TYPE      boole_d.

* declaration
  DATA: h_applk  LIKE fkkko-applk,
        t_fbstab LIKE tfkfbc OCCURS 1 WITH HEADER LINE.

  CALL FUNCTION 'FKK_GET_APPLICATION'
    IMPORTING
      e_applk          = h_applk
    EXCEPTIONS
      no_appl_selected = 1
      OTHERS           = 2.
  IF sy-subrc = 0.
    CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
      EXPORTING
        i_applk       = h_applk
        i_fbeve       = '0395'
      TABLES
        t_fbstab      = t_fbstab
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
  ENDIF.
  IF sy-subrc <> 0.
    MESSAGE e209 WITH '0395'.
  ENDIF.
  LOOP AT t_fbstab.
    CALL FUNCTION t_fbstab-funcc
      EXPORTING
        i_fkkmako     = i_fkkmako
      TABLES
        it_fkkmaze    = it_fkkmaze
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc <> 0.
      MOVE abap_true TO e_reverse_error.
      EXIT.
    ENDIF.
  ENDLOOP.
  IF 1 = 2.
    CALL FUNCTION 'FKK_SAMPLE_0395'
      EXPORTING
        i_fkkmako  = i_fkkmako
      TABLES
        it_fkkmaze = it_fkkmaze.
  ENDIF.

ENDFORM.                               " EVENT_0395
