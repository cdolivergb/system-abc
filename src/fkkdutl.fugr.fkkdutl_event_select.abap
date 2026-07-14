FUNCTION FKKDUTL_EVENT_SELECT.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_APPL_OBJ) LIKE  CFC_APPLOBJ STRUCTURE  CFC_APPLOBJ
*"     VALUE(IX_ADMIN_CALLING) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"     VALUE(IX_USE_ITEMTABLE) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"  TABLES
*"      T_APPL_ITEM_ITAB STRUCTURE  FKKDUTL_DISPL
*"----------------------------------------------------------------------

 data: l_t_deleted_items like fkkdutl_displ occurs 10 with header line,
       l_cfc_control     type cfc_control.
 field-symbols: <item_tab> like line of l_t_deleted_items.            "Note 2412446


* get the control information from the main control
  call function 'CFC_CONTROL_INFO_GET'
       importing
            e_control = l_cfc_control.

* Text for underlying business partner
  LOOP AT t_appl_item_itab ASSIGNING <item_tab>                       "Note 2412446
     WHERE gpart IS NOT INITIAL.
    CALL FUNCTION 'FKK_PARTNER_HEADER_DISPLAY'
      EXPORTING
        x_partner = <item_tab>-gpart
      IMPORTING
        y_text1   = <item_tab>-gpart_txt
      EXCEPTIONS
        OTHERS    = 0.
  ENDLOOP.                                                            "Note 2412446

* set the admin-mode flag
  gx_adminmode = l_cfc_control-x_adminmode.

* process further only if caller is not the administrator
  check gx_adminmode = false.

* delete those entries which are locked by other users
* probably this is already done in a standard function module
  if ix_use_itemtable = false and
     l_cfc_control-selscreen_ucomm <> gc_workflow_fcode.
*   locked items are deleted in t_appl_item_itab and inserted into
*   l_t_deleted_items
    call function 'CFC_STATE_CHECK_DELETE_LOCKED'
         exporting
              i_applobj        = i_appl_obj
              ix_admin_calling = gx_adminmode
         tables
              t_appl_tab       = t_appl_item_itab
              e_deleted_items  = l_t_deleted_items.

*  Check locks and lock-limits and update DB
    call function 'CFC_STATE_LOCK_LIMITS_CHECK'
         exporting
              i_applobj              = i_appl_obj
              ix_ignore_foreign_lock = true
         tables
              t_locked_items         = l_t_deleted_items.

*  the items are left in L_DELETED_ITEMS are not locked at DB and
*  should be inserted in display table
    append lines of l_t_deleted_items to t_appl_item_itab.

  endif.

*  Now delete all items whos state is 'Done'
  loop at t_appl_item_itab where state = con_state_done.
    delete t_appl_item_itab.
  endloop.


ENDFUNCTION.
