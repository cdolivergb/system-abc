*&---------------------------------------------------------------------*
*& Report RFKK_DUNEXC_CLEANUP
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT rfkk_dunexc_cleanup MESSAGE-ID >w.

TABLES: fkkmaex.

DATA: lt_fkkmaex  TYPE TABLE OF fkkmaex,
      ls_tfk000c  TYPE tfk000c,
      lv_lines    TYPE i,
      lv_anz(8)   TYPE n,
      lv_answer   TYPE c,
      lv_titlebar TYPE string.

SELECT-OPTIONS: s_ausdt FOR fkkmaex-ausdt,
                s_laufd FOR fkkmaex-laufd,
                s_laufi FOR fkkmaex-laufi.
PARAMETERS: p_simu TYPE xfeld DEFAULT 'X',
            p_disp TYPE xfeld DEFAULT 'X'.

*--- Authority Check -------------------------------------------------
AUTHORITY-CHECK OBJECT 'F_KKDU'
  ID 'FBTCH' FIELD '03'
  ID 'BEGRU' DUMMY.
IF sy-subrc NE 0.
  MESSAGE e084.
  SET SCREEN 0.
  LEAVE SCREEN.
ENDIF.

*****************Main Programm******************************************
INITIALIZATION.
***************

  CALL FUNCTION 'FKK_DB_TFK000C_SINGLE'
    IMPORTING
      e_tfk000c = ls_tfk000c.

  IF ls_tfk000c-xmaex IS INITIAL.
    MESSAGE e083.
    SET SCREEN 0.
    LEAVE SCREEN.
  ENDIF.

  " check for status of destruction object assignment
  CALL FUNCTION 'FKK_CHECK_STATUS_OF_ILM_OBJECT'
    EXPORTING
      i_ilmobj = 'FI_MKKMAEX_DESTRUCTION'
      i_prog   = 'RFKK_DUNEXC_CLEANUP'.

START-OF-SELECTION.
***************

  IF ( s_laufd IS INITIAL OR
       s_laufi IS INITIAL ) AND
      s_ausdt IS INITIAL.
    MESSAGE i508(>3).
    EXIT.
  ENDIF.

  IF p_disp = 'X'.
    SUBMIT rfkkmaex WITH ausdt IN s_ausdt
                    WITH laufd IN s_laufd
                    WITH laufi IN s_laufi AND RETURN.
  ENDIF.

  SELECT * FROM fkkmaex WHERE laufd IN @s_laufd
                          AND laufi IN @s_laufi
                          AND ausdt IN @s_ausdt
           INTO TABLE @lt_fkkmaex.

  lv_lines = lines( lt_fkkmaex ).

  IF lv_lines = 0.
    MESSAGE i078.
  ELSE.
    IF p_simu IS INITIAL.
      lv_anz = lv_lines.
      MESSAGE i079 WITH lv_lines INTO lv_titlebar.
      CALL FUNCTION 'POPUP_TO_CONFIRM'
        EXPORTING
          titlebar       = lv_titlebar
          text_question  = TEXT-001
        IMPORTING
          answer         = lv_answer
        EXCEPTIONS
          text_not_found = 1
          OTHERS         = 2.
      IF sy-subrc = 0 AND
         lv_answer = '1'.

        DELETE fkkmaex FROM TABLE lt_fkkmaex.
        IF sy-subrc = 0.
          MESSAGE i080 WITH lv_lines.
        ELSE.
          MESSAGE e081.
        ENDIF.
      ENDIF.
    ELSE. "simulation mode
      MESSAGE i079 WITH lv_lines.
    ENDIF.
  ENDIF.
