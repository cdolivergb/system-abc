FUNCTION CFCSMK_CFC_EVENT_CF_FILL.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       IMPORTING
*"             VALUE(I_APPL_OBJ) LIKE  CFC_APPLOBJ-OBJAP
*"             VALUE(I_APPLICATION_ITEM) LIKE  DFKKZP
*"                             STRUCTURE  DFKKZP
*"----------------------------------------------------------------------

*break voigtp.

DATA L_DFFKKMACFCSMK LIKE DFKKMACFCSMK OCCURS 1 WITH HEADER LINE.

*  move item for clarify-table into correct format
   MOVE-CORRESPONDING I_APPLICATION_ITEM TO L_DFFKKMACFCSMK.

*  Fill the state information
   L_DFFKKMACFCSMK-STATE      = GC_STATE_FREE.
   L_DFFKKMACFCSMK-LOCK_USER  = SY-UNAME.
*  Set lock limit at sy-datum, to store date of creation
   L_DFFKKMACFCSMK-LOCK_LIMIT = SY-DATUM.

   PERFORM SAVE_CF_AT_LOCAL_MEM_AND_DB TABLES GT_DFKKMACFCSMK_ITEMS
                                              L_DFFKKMACFCSMK
                                       USING  TRUE.

ENDFUNCTION.
