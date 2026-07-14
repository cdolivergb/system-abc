FUNCTION FKKDUTL_EVENT_PFSTATUS.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       IMPORTING
*"             VALUE(I_APPL_OBJ) LIKE  CFC_APPLOBJ
*"                             STRUCTURE  CFC_APPLOBJ
*"             VALUE(I_NEW_DESIGN) TYPE  BOOLEAN OPTIONAL
*"       CHANGING
*"             VALUE(RT_EXTAB) TYPE  SLIS_T_EXTAB
*"             REFERENCE(CT_GRID_BUTTONS) TYPE  TTB_BUTTON OPTIONAL
*"----------------------------------------------------------------------
  DATA: l_title       LIKE sy-title,
        l_f_extab     TYPE slis_extab,
        l_cfc_control TYPE cfc_control,
        ls_toolbar    TYPE stb_button.


*  First get the current control information from the CFC
  CALL FUNCTION 'CFC_CONTROL_INFO_GET'
       IMPORTING
            e_control = l_cfc_control.

*  Check if the user called CFC as administrator
*  if not so exlude the Admin function
  IF l_cfc_control-x_adminmode = false.
    l_f_extab-fcode = gc_admin_fcode.
    APPEND l_f_extab TO rt_extab.
    l_f_extab-fcode = gc_wfcount_fcode.
    APPEND l_f_extab TO rt_extab.
  ENDIF.

*  if caller calls with table of items: Don't allow FCODE:
*  'Refresh from DB':
  IF gx_use_itemtable = true.
    l_f_extab-fcode = gc_refreshdb_fcode.
    APPEND l_f_extab TO rt_extab.
  ENDIF.

* Set pf-status
  SET PF-STATUS con_pf_status EXCLUDING rt_extab.
* Event 9011 defines the customer function in the detail screen:
  perform event_9011_text.

*  Get title information
  CALL FUNCTION 'CFC_FIELDSTAB_FOR_OBJAP'
       EXPORTING
            i_appl_obj       = i_appl_obj
       IMPORTING
            alv_screen_title = l_title.

  SET TITLEBAR l_title.

ENDFUNCTION.
