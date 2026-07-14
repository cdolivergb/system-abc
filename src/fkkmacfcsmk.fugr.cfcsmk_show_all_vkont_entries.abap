FUNCTION CFCSMK_SHOW_ALL_VKONT_ENTRIES.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       IMPORTING
*"             VALUE(I_KEYZ1) LIKE  DFKKZP-KEYZ1
*"----------------------------------------------------------------------

*break voigtp.

DATA: LT_ITEMS LIKE FKKCFZST_DISPL OCCURS 0 WITH HEADER LINE,
      LT_DFKKZP LIKE DFKKZP OCCURS 0 WITH HEADER LINE,
      L_TABLE_WORK_AREA LIKE DFKKCFZST.

*  Show all entries for one Payment Lot in CFC
   SELECT * FROM DFKKZP INTO TABLE LT_DFKKZP
            WHERE KEYZ1 = I_KEYZ1.

*  loop at all fields and get all items are in clarification table
*  for all others: store in output table with state: 'Clarified'
   LOOP AT LT_DFKKZP.

* --- search item in Clarification table
      SELECT SINGLE * FROM DFKKCFZST INTO CORRESPONDING FIELDS OF
             LT_ITEMS WHERE KEYZ1 = I_KEYZ1 AND
                            POSZA = LT_DFKKZP-POSZA.

      IF SY-SUBRC <> 0.
* ------ not found in clarification table -> move data in display table
* ------ and set state: 'Clarified'
         MOVE-CORRESPONDING LT_DFKKZP TO LT_ITEMS.
         LT_ITEMS-STATE = GC_STATE_CLEARED.
     ENDIF.

* -- append to display table
     APPEND LT_ITEMS.

   ENDLOOP.

*  start CFC with table of items in data-format of display table
   CALL FUNCTION 'CFC_START_CLARIFICATION'
        EXPORTING
             I_OBJAP              = GC_PAYLOT_OBJAP
             I_CLARIFY_TAB_WA     = L_TABLE_WORK_AREA
*            IX_ADMIN_CALLING     = ' '
*            IX_COLLECT_MESSAGES  = ' '
        TABLES
             I_APPL_TAB           = LT_ITEMS.
*            E_COLLECTED_MESSAGES =


ENDFUNCTION.
