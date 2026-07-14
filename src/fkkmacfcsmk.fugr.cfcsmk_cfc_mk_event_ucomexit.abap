FUNCTION CFCSMK_CFC_MK_EVENT_UCOMEXIT.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       IMPORTING
*"             VALUE(I_APPL_OBJ) LIKE  CFC_APPLOBJ
*"                             STRUCTURE  CFC_APPLOBJ
*"       TABLES
*"              T_APPL_ITEM_ITAB
*"       CHANGING
*"             VALUE(CX_HANDLE) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"             VALUE(R_UCOMM) LIKE  SY-UCOMM
*"             VALUE(RS_SELFIELD) TYPE  SLIS_SELFIELD
*"----------------------------------------------------------------------

*break voigtp.

DATA: LT_MARKED_ITEMS LIKE FKKCFZST_DISPL OCCURS 10 WITH HEADER LINE,
      L_MARKED_INDEX LIKE SY-TABIX.

*  default: fcode is not handled inside
   CX_HANDLE = FALSE.

*  Handle application-specific user commands
   CASE R_UCOMM.

    WHEN 'REFRSHDB'.
* --- select all from DB
* --- Hint: This function uses the global where tab and should only
* --- called after selection screen is processed
      CALL FUNCTION 'CFCS_SELECT_DB'
           EXPORTING
                I_APPL_OBJ       = I_APPL_OBJ
                IX_ADMIN_CALLING = GX_ADMIN_CALLING
                IX_USE_ITEMTABLE = GX_USE_ITEMTABLE
           TABLES
                T_APPL_ITEM_ITAB = T_APPL_ITEM_ITAB.
* -- set icons
     CALL FUNCTION 'CFC_SET_ICON_FOR_DISPLAY'
          EXPORTING
               I_APPLOBJ        = I_APPL_OBJ
          TABLES
               T_APPL_TAB    = T_APPL_ITEM_ITAB.

* --- Refresh-command for ALV:
      RS_SELFIELD-REFRESH = TRUE.
* --- fcode handled inside
      CX_HANDLE = TRUE.

    WHEN 'STATEINF'.

      PERFORM GET_ONE_MARKED_ITEM TABLES T_APPL_ITEM_ITAB
                                   USING RS_SELFIELD-TABINDEX
                                 CHANGING L_MARKED_INDEX.

      IF NOT L_MARKED_INDEX IS INITIAL.
* ------ get item of item table
         READ TABLE T_APPL_ITEM_ITAB INDEX L_MARKED_INDEX.

* ----- show popup with stateinfo.
        CALL FUNCTION 'CFC_INFO_POPUP'
           EXPORTING
                I_APPLOBJ   = I_APPL_OBJ
                I_APPL_ITEM = T_APPL_ITEM_ITAB.

* ----- Refresh-command for ALV and col_stable ROW_STABLE
        RS_SELFIELD-REFRESH = TRUE.
        RS_SELFIELD-COL_STABLE = TRUE.
        RS_SELFIELD-ROW_STABLE = TRUE.
* ----- fcode handled inside
        CX_HANDLE = TRUE.
      ENDIF.

    WHEN 'STATES'.
* ---- call toolbox: State-Information PopUp
       CALL FUNCTION 'CFC_INFO_STATES_POPUP'
            EXPORTING
                 I_APPLOBJ = I_APPL_OBJ.

   ENDCASE.

ENDFUNCTION.
