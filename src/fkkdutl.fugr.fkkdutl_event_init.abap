FUNCTION FKKDUTL_EVENT_INIT.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_APPL_OBJ) LIKE  CFC_APPLOBJ STRUCTURE  CFC_APPLOBJ
*"     VALUE(IX_ADMIN_CALLING) LIKE  BOOLE-BOOLE OPTIONAL
*"     VALUE(IX_USE_ITEMTABLE) LIKE  BOOLE-BOOLE OPTIONAL
*"  CHANGING
*"     REFERENCE(C_STRUCT_NAME) LIKE  DD02L-TABNAME
*"----------------------------------------------------------------------

*  Set different name for display table-struct
*  = DB table Mark&Icon-fields + grid fields
  c_struct_name = 'FKKDUTL_DISPL'.

* set flag IX_ADMIN_CALLING: true = admin mode
  gx_admin_calling = ix_admin_calling.

* set flag IX_USE_ITEMTABLE: true = called with itab of items
* for clarification
  gx_use_itemtable = ix_use_itemtable.


ENDFUNCTION.
