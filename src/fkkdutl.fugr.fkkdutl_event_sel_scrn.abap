FUNCTION FKKDUTL_EVENT_SEL_SCRN.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_APPL_OBJ) LIKE  CFC_APPLOBJ STRUCTURE  CFC_APPLOBJ
*"     VALUE(IX_ADMIN_CALLING) LIKE  BOOLE-BOOLE OPTIONAL
*"  TABLES
*"      TABLES_TAB STRUCTURE  RSDSTABS
*"      FIELDS_TAB STRUCTURE  RSDSFIELDS
*"      FIELD_DESC STRUCTURE  FLDCONVERT
*"      FIELD_TEXTS STRUCTURE  RSDSTEXTS
*"      EVENTS STRUCTURE  RSDSEVENTS
*"      EVENT_FIELDS STRUCTURE  RSDSEVFLDS
*"      FIELDS_NOT_SELECTED STRUCTURE  RSDSFIELDS
*"  CHANGING
*"     VALUE(EXPRESSIONS) TYPE  RSDS_TEXPR
*"     VALUE(SEL_SCREEN_TITLE) LIKE  SY-TITLE
*"     VALUE(SEL_SCREEN_FRAME_TEXT) LIKE  SY-TITLE
*"     VALUE(I_RESTRICTION) TYPE  SSCR_RESTRICT_DS
*"     VALUE(CURR_QUAN_PROG) LIKE  SY-REPID OPTIONAL
*"     VALUE(C_CFC_CONTROL) TYPE  CFC_CONTROL OPTIONAL
*"     REFERENCE(KIND)
*"----------------------------------------------------------------------

* The present function module is based on a copy of the
* function module FMCA_DLOT_EVENT_SEL_SCRN

*  DATA: l_state_not_clarf_expr TYPE rsds_expr_tab WITH HEADER LINE,
*        l_expressions          TYPE rsds_texpr WITH HEADER LINE.
   data  l_cfc_v_applobj        LIKE cfc_v_applobj.
*
*
*  get the control data to check if workflow and Alertlist active
  CALL FUNCTION 'CFC_APPLOBJ_GET'
       EXPORTING
            i_appl_obj      = i_appl_obj-objap
       IMPORTING
            e_appl_obj_data = l_cfc_v_applobj.
*
**  subcribe an Selection-screen-Event 'S' to fill the currency field
**  WAERS for a correct ammount display and processing of field
**  BETRW
*  events-event = 'S'.
*  events-prog = sy-repid.
*  events-form = 'AT_SEL_SCREEN_ON_WAERS'.
*  APPEND events.
**  subscribe this event for the field WAERS
*  event_fields-tablename = 'DFMCADLOT'.
*  event_fields-fieldname = 'WAERS'.
*  event_fields-at_on     = true.
*  APPEND event_fields.
*
**  set the programm at which the selection screen can get the
**  currency field value for ammount field
*  curr_quan_prog = sy-repid.
*
*  set the functions at the selection screen
  c_cfc_control-x_selscreen_fcode_admin = true.
  c_cfc_control-x_selscreen_fcode_resubmit = true.
*  check if BOR object defined and active
  IF l_cfc_v_applobj-xboract = true.
    c_cfc_control-x_selscreen_fcode_workflow = true.
  ELSE.
    c_cfc_control-x_selscreen_fcode_workflow = false.
  ENDIF.
*  check if alterlist is active
  IF l_cfc_v_applobj-xalert_roleact = true.
    c_cfc_control-x_selscreen_fcode_alert    = true.
  ELSE.
    c_cfc_control-x_selscreen_fcode_alert    = false.
  ENDIF.

ENDFUNCTION.
