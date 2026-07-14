*-------------------------------------------------------------------
***INCLUDE LFKCAUOW .
*-------------------------------------------------------------------
*&---------------------------------------------------------------------*
*&      Form  LISTE_AFTER_LOOP_TFK047B
*&---------------------------------------------------------------------*
*       führt die eigenen Aktionen in den den viewcluster ein.         *
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM LISTE_AFTER_LOOP_TFK047B.
  CASE FUNCTION.
    WHEN 'NEWL'.
      PERFORM COMMAND_NEWL.
  ENDCASE.
ENDFORM.                               " LISTE_AFTER_LOOP_OWN

*&---------------------------------------------------------------------*
*&      Form  COMMAND_NEWL
*&---------------------------------------------------------------------*
*       text                                                           *
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM COMMAND_NEWL.
  DATA: WA LIKE V_TFK047B,
        MAX_MAHNS LIKE V_TFK047B-MAHNS,
        HDL_MAHNS LIKE V_TFK047B-MAHNS.

  PERFORM HAS_DELETED_ENTRYS CHANGING HDL_MAHNS.
  IF HDL_MAHNS = 0.
*   if no deleted entrys perform generation of new stage
    PERFORM GET_MAX_MAHNS CHANGING MAX_MAHNS.
    MAX_MAHNS = MAX_MAHNS + 1.
    IF MAX_MAHNS <= 99.
      MOVE <INITIAL> TO WA.
      WA-MAHNS = MAX_MAHNS.
      MOVE WA TO <INITIAL>.
    ELSE.
      MESSAGE E203(>9).
    ENDIF.
  ELSE.
*   do not allow new entrys while deleted entrys are in the table
    MESSAGE I204(>9).
    FUNCTION = SPACE.
  ENDIF.
ENDFORM.                               " COMMAND_NEWL
