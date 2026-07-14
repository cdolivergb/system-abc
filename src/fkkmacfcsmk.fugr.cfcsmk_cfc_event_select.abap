FUNCTION CFCSMK_CFC_EVENT_SELECT.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       IMPORTING
*"             VALUE(I_APPL_OBJ) LIKE  CFC_APPLOBJ
*"                             STRUCTURE  CFC_APPLOBJ
*"             VALUE(IX_ADMIN_CALLING) LIKE  BOOLE-BOOLE
*"                             DEFAULT SPACE
*"             VALUE(IX_USE_ITEMTABLE) LIKE  BOOLE-BOOLE
*"                             DEFAULT SPACE
*"       TABLES
*"              T_APPL_ITEM_ITAB STRUCTURE  FKKMACFCSMK_DISPL
*"----------------------------------------------------------------------

*break voigtp.

DATA L_DELETED_ITEMS LIKE FKKMACFCSMK_DISPL OCCURS 10 WITH HEADER LINE.

*-wird nur prozessiert, wenn Aufrufer <> Administrator
   CHECK IX_ADMIN_CALLING = FALSE.

*-show all the items locked by other users
  IF IX_USE_ITEMTABLE = FALSE.
*-Delete all the item at T_SELTAB who are locked by other users
   CALL FUNCTION 'CFC_STATE_CHECK_DELETE_LOCKED'
        EXPORTING
             I_APPLOBJ        = I_APPL_OBJ
             IX_ADMIN_CALLING = GX_ADMIN_CALLING
        TABLES
             T_APPL_TAB     = T_APPL_ITEM_ITAB
             E_DELETED_ITEMS = L_DELETED_ITEMS.

*-Check locks and lock-limits and update DB
   CALL FUNCTION 'CFC_STATE_LOCK_LIMITS_CHECK'
        EXPORTING
             I_APPLOBJ              = I_APPL_OBJ
             IX_IGNORE_FOREIGN_LOCK = TRUE
        TABLES
             T_LOCKED_ITEMS         = L_DELETED_ITEMS.

*-the items are left in L_DELETED_ITEMS are not locked at DB and
*-should be inserted in display table
   APPEND LINES OF L_DELETED_ITEMS TO T_APPL_ITEM_ITAB.

  ENDIF.

*-Now deleted all items whos state is 'Done'
   LOOP AT T_APPL_ITEM_ITAB WHERE STATE = GC_STATE_CLEARED.
     DELETE T_APPL_ITEM_ITAB.
   ENDLOOP.

ENDFUNCTION.
