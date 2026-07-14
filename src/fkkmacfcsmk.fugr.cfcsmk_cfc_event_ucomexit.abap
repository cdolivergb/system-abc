FUNCTION CFCSMK_CFC_EVENT_UCOMEXIT.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       IMPORTING
*"             VALUE(I_APPL_OBJ) LIKE  CFC_APPLOBJ
*"                             STRUCTURE  CFC_APPLOBJ
*"       TABLES
*"              T_APPL_ITEM_ITAB STRUCTURE  FKKMACFCSMK_DISPL
*"       CHANGING
*"             VALUE(CX_HANDLE) LIKE  BOOLE-BOOLE
*"             VALUE(R_UCOMM) LIKE  SY-UCOMM
*"             VALUE(RS_SELFIELD) TYPE  SLIS_SELFIELD
*"----------------------------------------------------------------------

*  break-point.

*  DATA: LT_MARKED_ITEMS LIKE FKKCFZST_DISPL OCCURS 10 WITH HEADER LINE,
*       L_MARKED_ITEM LIKE FKKCFZST_DISPL,
  DATA: LT_MARKED_ITEMS LIKE FKKMACFCSMK_DISPL
          OCCURS 10 WITH HEADER LINE,
       L_MARKED_ITEM LIKE FKKMACFCSMK_DISPL,

       LX_EXIT_DIALOG LIKE BOOLE-BOOLE.

*-Initialisierung: OK-CODE wird innerhalb dieses User-Exits behandelt
  CX_HANDLE = FALSE.

*-CASE refresh, sperren, entsperren, gc_doitem_fcode, gc_f2_fcode
  CASE R_UCOMM.

************************************************************************
    WHEN 'REFRESH'.
*-refresh ohne neue Selektion
      CALL FUNCTION 'CFC_STATE_REFRESH_FROM_DB'
           EXPORTING
                I_APPLOBJ       = I_APPL_OBJ
                I_NO_ITEM_STATE = GC_STATE_CLEARED
           TABLES
                T_APPL_TAB      = T_APPL_ITEM_ITAB.

*-Ikone setzen abhaengig von state and lock-user
      CALL FUNCTION 'CFC_SET_ICON_FOR_DISPLAY'
           EXPORTING
                I_APPLOBJ  = I_APPL_OBJ
           TABLES
                T_APPL_TAB = T_APPL_ITEM_ITAB.


*-Refresh-command for ALV and col_stable ROW_STABLE
      RS_SELFIELD-REFRESH = TRUE.
      RS_SELFIELD-COL_STABLE = TRUE.
      RS_SELFIELD-ROW_STABLE = TRUE.

*-fcode handled inside
      CX_HANDLE = TRUE.

************************************************************************
*-Sperren
    WHEN 'SPERREN'.
      DATA: VGL LIKE FKKMACFCSMK_DISPL OCCURS 10 WITH HEADER LINE.

*-alle Eintraege mit der selben Kombination GPART / VKONT werden
*-markiert
      CLEAR VGL[].
      REFRESH VGL[].
      VGL[] = T_APPL_ITEM_ITAB[].
      LOOP AT T_APPL_ITEM_ITAB WHERE MARK = 'X'.
        LOOP AT VGL WHERE GPART = T_APPL_ITEM_ITAB-GPART
                    AND   VKONT = T_APPL_ITEM_ITAB-VKONT.
          VGL-MARK = 'X'.
          MODIFY VGL.
        ENDLOOP.
      ENDLOOP.

      IF SY-SUBRC <> 0.
        CALL FUNCTION 'CFC_MESSAGE_STORE'
             EXPORTING
                  I_MSGID = GC_MSGID_CFC
                  I_MSGTY = GC_MSG_SUCCESS
                  I_MSGNO = '081'.
        IF 1 = 2.
          MESSAGE I081(>CFC).
        ENDIF.
        EXIT.
      ENDIF.

      T_APPL_ITEM_ITAB[] = VGL[].

      PERFORM LOCK_UNLOCK_ITEM TABLES T_APPL_ITEM_ITAB
                                      LT_MARKED_ITEMS
                                USING I_APPL_OBJ
                                      GC_STATE_FREE
                                      GC_STATE_IN_WORK.

*-Refresh-command for ALV and col_stable ROW_STABLE
      RS_SELFIELD-REFRESH = TRUE.
      RS_SELFIELD-COL_STABLE = TRUE.
      RS_SELFIELD-ROW_STABLE = TRUE.

*-fcode handled inside
      CX_HANDLE = TRUE.

************************************************************************
    WHEN 'ENTSPERR'.
* --- item Unlocking
*-alle Eintraege mit der selben Kombination GPART / VKONT werden
*-markiert
      CLEAR VGL[].
      REFRESH VGL[].
      VGL[] = T_APPL_ITEM_ITAB[].
      LOOP AT T_APPL_ITEM_ITAB WHERE MARK = 'X'.
        LOOP AT VGL WHERE GPART = T_APPL_ITEM_ITAB-GPART
                    AND   VKONT = T_APPL_ITEM_ITAB-VKONT.
          VGL-MARK = 'X'.
          MODIFY VGL.
        ENDLOOP.
      ENDLOOP.

      IF SY-SUBRC <> 0.
        CALL FUNCTION 'CFC_MESSAGE_STORE'
             EXPORTING
                  I_MSGID = GC_MSGID_CFC
                  I_MSGTY = GC_MSG_SUCCESS
                  I_MSGNO = '081'.
        IF 1 = 2.
          MESSAGE I081(>CFC).
        ENDIF.
        EXIT.
      ENDIF.

      T_APPL_ITEM_ITAB[] = VGL[].

      PERFORM LOCK_UNLOCK_ITEM TABLES T_APPL_ITEM_ITAB
                                      LT_MARKED_ITEMS
                                USING I_APPL_OBJ
                                      GC_STATE_IN_WORK
                                      GC_STATE_FREE.

*-Refresh-command for ALV and col_stable ROW_STABLE
      RS_SELFIELD-REFRESH = TRUE.
      RS_SELFIELD-COL_STABLE = TRUE.
      RS_SELFIELD-ROW_STABLE = TRUE.
*-fcode handled inside
      CX_HANDLE = TRUE.

************************************************************************
    WHEN GC_DOITEM_FCODE.
*-eigentliche Klaerungslogik
      PERFORM CLARIFY_ITEMS TABLES T_APPL_ITEM_ITAB
                            USING  I_APPL_OBJ
                         CHANGING RS_SELFIELD-EXIT.

*-Refresh-command for ALV and col_stable ROW_STABLE
      RS_SELFIELD-REFRESH = TRUE.
      RS_SELFIELD-COL_STABLE = TRUE.
      RS_SELFIELD-ROW_STABLE = TRUE.
*-fcode handled inside
      CX_HANDLE = TRUE.

************************************************************************
    WHEN GC_F2_FCODE.
*-PICK/F2/Double-click
*-mark item at cursor position and unmark all others
      PERFORM MARK_CLICKED_ITEM TABLES T_APPL_ITEM_ITAB
                                 USING RS_SELFIELD-TABINDEX.

*-Clarify Picked item
      PERFORM CLARIFY_ITEMS TABLES T_APPL_ITEM_ITAB
                            USING  I_APPL_OBJ
                         CHANGING RS_SELFIELD-EXIT.

*-Refresh-command for ALV and col_stable ROW_STABLE
      RS_SELFIELD-REFRESH = TRUE.
      RS_SELFIELD-COL_STABLE = TRUE.
      RS_SELFIELD-ROW_STABLE = TRUE.
*-fcode handled inside
      CX_HANDLE = TRUE.

  ENDCASE.



ENDFUNCTION.
