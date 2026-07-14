FUNCTION FKKDUTL_EVENT_LIST_OUT.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_APPL_OBJ) LIKE  CFC_APPLOBJ STRUCTURE  CFC_APPLOBJ
*"  TABLES
*"      T_APPL_ITEM_ITAB STRUCTURE  FKKDUTL_DISPL
*"      IT_ALV_EVENTS TYPE  CFC_ALV_EVENT_NAMES
*"  CHANGING
*"     VALUE(I_INTERFACE_CHECK) DEFAULT SPACE
*"     VALUE(IS_LAYOUT) TYPE  SLIS_LAYOUT_ALV
*"     VALUE(IT_FIELDCAT) TYPE  SLIS_T_FIELDCAT_ALV
*"     VALUE(IT_EXCLUDING) TYPE  SLIS_T_EXTAB
*"     VALUE(IT_SPECIAL_GROUPS) TYPE  SLIS_T_SP_GROUP_ALV
*"     VALUE(IT_SORT) TYPE  SLIS_T_SORTINFO_ALV
*"     VALUE(IT_FILTER) TYPE  SLIS_T_FILTER_ALV
*"     VALUE(IS_SEL_HIDE) TYPE  SLIS_SEL_HIDE_ALV
*"     VALUE(I_DEFAULT) DEFAULT 'X'
*"     VALUE(I_SAVE) DEFAULT SPACE
*"     VALUE(IS_VARIANT) LIKE  DISVARIANT STRUCTURE  DISVARIANT DEFAULT
*"       SPACE
*"     VALUE(IT_EVENT_EXIT) TYPE  SLIS_T_EVENT_EXIT
*"     VALUE(IS_PRINT) TYPE  SLIS_PRINT_ALV
*"----------------------------------------------------------------------

  DATA: l_f_fieldcat TYPE slis_fieldcat_alv,
        l_control    TYPE cfc_control.


* get the control data from CFC
  CALL FUNCTION 'CFC_CONTROL_INFO_GET'
       IMPORTING
            e_control = l_control.

  REFRESH it_fieldcat.

* Set fieldcatinformation for field icon
  CLEAR l_f_fieldcat.
  l_f_fieldcat-fieldname = gc_icon_field.
  l_f_fieldcat-tabname   = con_struc_DISPL.
  l_f_fieldcat-icon      = true.
  l_f_fieldcat-fix_column = true.
  APPEND l_f_fieldcat TO it_fieldcat.

* Set fieldcatinformation for field icon
  CLEAR l_f_fieldcat.
  l_f_fieldcat-fieldname = gc_workicon_field.
  l_f_fieldcat-tabname   = con_struc_DISPL.
  l_f_fieldcat-icon      = true.
  l_f_fieldcat-fix_column = true.
  APPEND l_f_fieldcat TO it_fieldcat.

  CLEAR l_f_fieldcat.
*  Set fiedcatinformation for field icon
  l_f_fieldcat-fieldname = gc_mark_field.
  l_f_fieldcat-tabname   = con_struc_DISPL.
  l_f_fieldcat-tech     = true.
  APPEND l_f_fieldcat TO it_fieldcat.

  CLEAR l_f_fieldcat.
  l_f_fieldcat-fieldname = gc_linecolor_field.
  l_f_fieldcat-tabname   = con_struc_DISPL.
  l_f_fieldcat-tech     = true.
  APPEND l_f_fieldcat TO it_fieldcat.

  CLEAR l_f_fieldcat.
  l_f_fieldcat-fieldname = gc_hl_fname_field.
  l_f_fieldcat-tabname   = con_struc_DISPL.
  l_f_fieldcat-tech     = true.
  APPEND l_f_fieldcat TO it_fieldcat.

* set several unnecessary fields to invisible:
  CLEAR l_f_fieldcat.
* workflow counter
  l_f_fieldcat-fieldname = gc_wf_count_field.
  l_f_fieldcat-tabname   = con_struc_DISPL.
  l_f_fieldcat-no_out    = 'X'.
  APPEND l_f_fieldcat TO it_fieldcat.

  CLEAR l_f_fieldcat.
* technical field for state
  l_f_fieldcat-fieldname = gc_state_field.
  l_f_fieldcat-tabname   = con_struc_DISPL.
  l_f_fieldcat-no_out    = 'X'.
  APPEND l_f_fieldcat TO it_fieldcat.

  CLEAR l_f_fieldcat.
* technical field for workstate
  l_f_fieldcat-fieldname = gc_workstate_field.
  l_f_fieldcat-tabname   = con_struc_DISPL.
  l_f_fieldcat-no_out    = 'X'.
  APPEND l_f_fieldcat TO it_fieldcat.

  CLEAR l_f_fieldcat.                                      ">> Note 2412446
* set FIORI fields to invisible
  l_f_fieldcat-fieldname = gc_act_txt_field.
  l_f_fieldcat-tabname   = con_struc_DISPL.
  l_f_fieldcat-no_out    = 'X'.
  APPEND l_f_fieldcat TO it_fieldcat.

  CLEAR l_f_fieldcat.
  l_f_fieldcat-fieldname = gc_title_txt_field.
  l_f_fieldcat-tabname   = con_struc_DISPL.
  l_f_fieldcat-no_out    = 'X'.
  APPEND l_f_fieldcat TO it_fieldcat.

  CLEAR l_f_fieldcat.
  l_f_fieldcat-fieldname = gc_user_txt_field.
  l_f_fieldcat-tabname   = con_struc_DISPL.
  l_f_fieldcat-no_out    = 'X'.
  APPEND l_f_fieldcat TO it_fieldcat.                      ">> Note 2412446

* change a view layout settings
  is_layout-zebra = true.
* Markfield-name
  is_layout-box_fieldname = gc_mark_field.

*  F2/Double-click
  is_layout-f2code = gc_f2_fcode.

*  default display-variants
  i_default = true.

*  Set Icon corresponding to state of items
  CALL FUNCTION 'CFC_SET_ICON_FOR_DISPLAY'
       EXPORTING
            i_applobj  = i_appl_obj
       TABLES
            t_appl_tab = t_appl_item_itab.

ENDFUNCTION.
