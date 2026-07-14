FUNCTION CFCSMK_CFC_EVENT_INIT.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       IMPORTING
*"             VALUE(I_APPL_OBJ) LIKE  CFC_APPLOBJ
*"                             STRUCTURE  CFC_APPLOBJ
*"             VALUE(IX_ADMIN_CALLING) LIKE  BOOLE-BOOLE OPTIONAL
*"             VALUE(IX_USE_ITEMTABLE) LIKE  BOOLE-BOOLE OPTIONAL
*"       CHANGING
*"             VALUE(C_STRUCT_NAME) LIKE  DD02L-TABNAME
*"----------------------------------------------------------------------


*-Neuer Structurname setzen
*-= DB table DFKKMACFCSMK + Mark&Icon-fields
   C_STRUCT_NAME = GC_FKKCFZST_DISPL.

*-Flag fuer Administrator Modus setzen
   GX_ADMIN_CALLING = IX_ADMIN_CALLING.
*-set flag IX_USE_ITEMTABLE: true = called with itab of items
*-for clarification
   GX_USE_ITEMTABLE = IX_USE_ITEMTABLE.

ENDFUNCTION.
