*&---------------------------------------------------------------------*
*& Report  RFKKMAEX                                                   *
*&---------------------------------------------------------------------*
*& Display of the Dunning Exceptions
*&---------------------------------------------------------------------*

REPORT  rfkkmaex.

TABLES: fkkmaex, tfkpkdun.    " Needed for definition of select-options

*****************Global data declaration********************************
INCLUDE rfkkmaextop.
DATA: xdisplay(1) TYPE c,
      h_applk     LIKE fkkko-applk,
      wa_outtab   LIKE LINE OF gt_outtab,
      last_gpart  TYPE fkkmako_plus-gpart,
      last_text   TYPE fkkmako_plus-txt1gp,
      ls_tfk000c  TYPE tfk000c,
      t_fbstab    LIKE tfkfbc OCCURS 1 WITH HEADER LINE.

CONSTANTS: c_limit_sel_warning LIKE sy-dbcnt VALUE 2000,
           c_limit_plus_1      LIKE sy-dbcnt VALUE 2001.

*****************Selectionscreen***************************************
SELECTION-SCREEN BEGIN OF BLOCK rahmen1 WITH FRAME TITLE TEXT-001.
  SELECTION-SCREEN BEGIN OF BLOCK rahmen2 WITH FRAME TITLE TEXT-002.
    SELECT-OPTIONS:
           gpart FOR fkkmaex-gpart,
           vkont FOR fkkmaex-vkont,
           vtref FOR fkkmaex-vtref,
           bukrs FOR fkkmaex-bukrs,
           laufd FOR fkkmaex-laufd,
           laufi FOR fkkmaex-laufi,
           ausdt FOR fkkmaex-ausdt NO-DISPLAY.
  SELECTION-SCREEN END OF BLOCK rahmen2.
  SELECTION-SCREEN SKIP 1.
  PARAMETERS: p_vari LIKE disvariant-variant.
  PARAMETERS: max_sel TYPE tbmaxsel.
SELECTION-SCREEN END OF BLOCK rahmen1.

*--- Authority Check -------------------------------------------------
AUTHORITY-CHECK OBJECT 'F_KKDU'
     ID 'FBTCH' FIELD '03'
     ID 'BEGRU' DUMMY.
IF sy-subrc NE 0.
  MESSAGE e082(>w).
  SET SCREEN 0.
  LEAVE SCREEN.
ENDIF.

*****************Main Programm******************************************
INITIALIZATION.
***************

  CALL FUNCTION 'FKK_DB_TFK000C_SINGLE'
    IMPORTING
      e_tfk000c = ls_tfk000c.

  IF ls_tfk000c-xmaex IS INITIAL.
    MESSAGE e083(>w).
    SET SCREEN 0.
    LEAVE SCREEN.
  ENDIF.

  PERFORM initialize.

  CALL FUNCTION 'REUSE_ALV_VARIANT_DEFAULT_GET'
    EXPORTING
      i_save     = g_save
    CHANGING
      cs_variant = gx_variant
    EXCEPTIONS
      not_found  = 2.
  IF sy-subrc = 0.
    p_vari = gx_variant-variant.
  ENDIF.

  CALL FUNCTION 'FKK_GET_APPLICATION'
    IMPORTING
      e_applk = h_applk
    EXCEPTIONS
      OTHERS  = 0.

  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_applk  = h_applk
      i_fbeve  = '4700'
    TABLES
      t_fbstab = t_fbstab.

* Process on value request
AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_vari.
  PERFORM f4_for_variant.

*PAI
AT SELECTION-SCREEN.
  PERFORM pai_of_selection_screen.

* Data selection
START-OF-SELECTION.
*******************

  PERFORM select_data.       " Fills the table gt_outtab.

* Display list
END-OF-SELECTION.
*****************

  DESCRIBE TABLE gt_outtab.
  IF sy-tfill = 0.
    MESSAGE s526(>3).
    EXIT.
  ENDIF.

  PERFORM set_display_options.

  LOOP AT gt_outtab INTO wa_outtab.
* fill business partner text
    IF last_gpart = wa_outtab-gpart.
      wa_outtab-txt1gp = last_text.
    ELSE.
      CALL FUNCTION 'FKK_PARTNER_HEADER_DISPLAY'
        EXPORTING
          x_partner = wa_outtab-gpart
        IMPORTING
          y_ltext1  = wa_outtab-txt1gp
        EXCEPTIONS
          OTHERS    = 1.
      IF sy-subrc <> 0.
        CLEAR wa_outtab-txt1gp.
      ENDIF.
      IF NOT wa_outtab-txt1gp IS INITIAL.
        LOOP AT t_fbstab.
          CALL FUNCTION t_fbstab-funcc
            EXPORTING
              i_text1gp = wa_outtab-txt1gp
              i_gpart   = wa_outtab-gpart
              i_vkont   = wa_outtab-vkont
              i_vtref   = wa_outtab-vtref
              i_subap   = wa_outtab-subap
            IMPORTING
              e_textchg = wa_outtab-txt1gp.
        ENDLOOP.
      ENDIF.
      last_gpart = wa_outtab-gpart.
      last_text  = wa_outtab-txt1gp.
    ENDIF.
* fill error level and poken text
    IF NOT wa_outtab-poken IS INITIAL.
      SELECT SINGLE poket FROM tfkpkdunt INTO wa_outtab-poket
        WHERE poken = wa_outtab-poken AND
              spras = sy-langu.
      SELECT SINGLE errorlevel FROM tfkpkdun INTO wa_outtab-errorlevel
        WHERE poken = wa_outtab-poken.
    ENDIF.
    MODIFY gt_outtab FROM wa_outtab.
  ENDLOOP.

* Feldkatalog fuer Kopf to hide GSBER
  DATA:   lt_fieldcat TYPE slis_t_fieldcat_alv.
  PERFORM fieldcat_init USING lt_fieldcat[].

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program       = g_repid
      i_callback_user_command  = g_user_command
      i_callback_pf_status_set = g_status_set
      i_structure_name         = 'FKKMAEX_PLUS'
      i_save                   = g_save
      is_variant               = g_variant
      is_layout                = g_layout
      it_fieldcat              = lt_fieldcat[]
      it_sort                  = g_sort[]
    TABLES
      t_outtab                 = gt_outtab.


*-----------------------------------------------------------------------
*    FORMS
*-----------------------------------------------------------------------
*---------------------------------------------------------------------*
*       FORM SELECT_DATA                                              *
*---------------------------------------------------------------------*
*       Fills global table GT_OUTTAB
*---------------------------------------------------------------------*
FORM select_data.

  DATA counter LIKE sy-index.
  DATA l_count LIKE sy-dbcnt.
  DATA l_answer TYPE c.

  DATA: lt_fkkmaex TYPE fkkmaex OCCURS 0.

  IF max_sel IS INITIAL.
*   Selection without upper limit of selected dunning exceptions
*   First look how many items will be selected
    SELECT COUNT( * ) FROM fkkmaex
         UP TO c_limit_plus_1 ROWS
         INTO l_count
         WHERE   gpart IN gpart
         AND     vkont IN vkont
         AND     vtref IN vtref
         AND     bukrs IN bukrs
         AND     laufd IN laufd
         AND     laufi IN laufi
         AND     ausdt IN ausdt.
    IF l_count > c_limit_sel_warning AND sy-batch IS INITIAL.
*     Possibility for the user to prevent long selection
      CALL FUNCTION 'POPUP_TO_CONFIRM_STEP'               "#EC FB_OLDED
        EXPORTING
          defaultoption  = 'N'
          textline1      = TEXT-010
          textline2      = TEXT-011
          titel          = TEXT-020
          cancel_display = ' '
        IMPORTING
          answer         = l_answer.
      IF l_answer = 'N'.
*       Go back to the start of the program
        SUBMIT rfkkmaex WITH gpart IN gpart
                        WITH vkont IN vkont
                        WITH vtref IN vtref
                        WITH bukrs IN bukrs
                        WITH laufd IN laufd
                        WITH laufi IN laufi
                        WITH ausdt IN ausdt VIA SELECTION-SCREEN.
      ENDIF.
    ENDIF.
    CALL FUNCTION 'SAPGUI_PROGRESS_INDICATOR'
      EXPORTING
        text = TEXT-005.
    SELECT * FROM  fkkmaex INTO TABLE gt_outtab
         WHERE   gpart IN gpart
         AND     vkont IN vkont
         AND     vtref IN vtref
         AND     bukrs IN bukrs
         AND     laufd IN laufd
         AND     laufi IN laufi
         AND     ausdt IN ausdt.
  ELSE.
*   Selection with upper limit of selected dunning notices
    CALL FUNCTION 'SAPGUI_PROGRESS_INDICATOR'
      EXPORTING
        text = TEXT-005.
    REFRESH gt_outtab.
    counter = 0.
    SELECT * FROM  fkkmaex INTO TABLE gt_outtab
         UP TO max_sel ROWS
         WHERE   gpart IN gpart
         AND     vkont IN vkont
         AND     vtref IN vtref
         AND     bukrs IN bukrs
         AND     laufd IN laufd
         AND     laufi IN laufi
         AND     ausdt IN ausdt.
  ENDIF.

  CALL FUNCTION 'FKK_DUNNING_EXC_AUTH_CHECK'
    EXPORTING
      i_applk    = h_applk
    TABLES
      ct_fkkmaex = gt_outtab.

ENDFORM.                    "select_data

*---------------------------------------------------------------------*
*       FORM USER_COMMAND                                             *
*---------------------------------------------------------------------*
*       Called dynamically (see constant g_user_command)
*&---------------------------------------------------------------------*
FORM user_command USING r_ucomm       LIKE   sy-ucomm
                        rs_selfield   TYPE   slis_selfield. "#EC CALLED

**********************Navigate to Business Partner**********************
* trigered by doubleclick or menue or button
  IF r_ucomm = '&IC1' AND rs_selfield-sel_tab_field CS 'GPART'
                      OR r_ucomm = 'GPART'.

    IF rs_selfield-tabindex NE 0.
      READ TABLE gt_outtab INDEX rs_selfield-tabindex.
*     Business partner display via function module
      CALL FUNCTION 'FKK_BUPA_DISPLAY'
        EXPORTING
          i_partner        = gt_outtab-gpart
        EXCEPTIONS
          wrong_parameters = 1
          OTHERS           = 2.
      IF sy-subrc <> 0.
        MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                 WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
      ENDIF.
    ELSEIF rs_selfield-tabindex = '0'.
*     Ungültige Zeile !
      MESSAGE e315(f4).
    ENDIF.

**********************Navigate to Contract Account************************
* trigered by doubleclick or menue or button
  ELSEIF r_ucomm = '&IC1' AND rs_selfield-sel_tab_field CS 'VKONT'
                          OR r_ucomm = 'VKONT'.
    IF rs_selfield-tabindex NE 0.
      READ TABLE gt_outtab INDEX rs_selfield-tabindex.
      IF NOT gt_outtab-vkont IS INITIAL.
        CALL FUNCTION 'FKK_ACCOUNT_CHANGE'
          EXPORTING
            i_vkont       = gt_outtab-vkont
            i_gpart       = gt_outtab-gpart
            i_ch_mode     = '1'
            i_no_other    = 'X'
            i_no_change   = 'X'
          EXCEPTIONS
            error_message = 1.
        IF sy-subrc = 1.
          MESSAGE ID sy-msgid TYPE 'S'      NUMBER sy-msgno
                  WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
        ENDIF.
      ELSE.
        MESSAGE e315(f4).   " Bitte Curor positionieren
      ENDIF.
    ELSEIF rs_selfield-tabindex = '0'.
*     Ungültige Zeile!
      MESSAGE e315(f4).   " Bitte Curor positionieren
    ENDIF.

**********************Navigate to Contract*********************************
* trigered by doubleclick or menue or button
  ELSEIF r_ucomm = '&IC1' AND rs_selfield-sel_tab_field CS 'VTREF'
                          OR r_ucomm  = 'VTREF'.
    IF rs_selfield-tabindex NE 0.
      READ TABLE gt_outtab INDEX rs_selfield-tabindex.
      IF NOT gt_outtab-vtref IS INITIAL.

        "call event 1201 -> jump to contract object
        "This implementation is an enhancement of RFKKMA02 (FPM3)!
        PERFORM call_event_1201 USING h_applk gt_outtab-vtref
                                      gt_outtab-gpart gt_outtab-subap.

      ENDIF.
    ENDIF.

**********************Navigate to Document*********************************
* trigered by doubleclick or menue or button

  ELSEIF r_ucomm = '&IC1' AND rs_selfield-sel_tab_field CS 'OPBEL'
                          OR r_ucomm = 'BELE'.

    IF rs_selfield-tabindex NE 0.
      READ TABLE gt_outtab INDEX rs_selfield-tabindex.
      IF NOT gt_outtab-opbel IS INITIAL.
        PERFORM document_display USING gt_outtab-opbel.
      ELSE.
        MESSAGE e315(f4).   " Bitte Curor positionieren
      ENDIF.
    ELSE.
      MESSAGE e315(f4).   " Bitte Curor positionieren
    ENDIF.

*******************Popup for Business Partner Text*************************
* trigered by doubleclick or menue or button
  ELSEIF r_ucomm = '&IC1' AND rs_selfield-sel_tab_field CS 'TXT1GP'.

    READ TABLE gt_outtab INDEX rs_selfield-tabindex.
    CALL FUNCTION 'FKK_POPUP_TO_DISPLAY_TEXT'
      EXPORTING
        titel     = TEXT-100
        textline1 = gt_outtab-txt1gp.

  ENDIF.

ENDFORM.                    "user_command

*&---------------------------------------------------------------------*
*&      Form  INITIALIZE
*&---------------------------------------------------------------------*
FORM initialize.

  g_repid = sy-repid.
  g_save = 'A'.

* initialize variant
  CLEAR g_variant.
  g_variant-report = g_repid.
  g_variant-handle = '0001'.

* Get default variant Kopf
  gx_variant = g_variant.

ENDFORM.                               " INITIALIZE

*&---------------------------------------------------------------------*
*&      Form  status_set
*&---------------------------------------------------------------------*
*       Called dynamically (see constant g_status_set)
*&---------------------------------------------------------------------*
FORM status_set USING rt_extab TYPE slis_t_extab.           "#EC CALLED

  SET TITLEBAR 'TITLE'.
  SET PF-STATUS 'STATUS' EXCLUDING rt_extab. " for insurance

ENDFORM.                               " G_USER_STATUS


*&---------------------------------------------------------------------*
*&      Form  F4_FOR_VARIANT
*&---------------------------------------------------------------------*
FORM f4_for_variant.
  CALL FUNCTION 'REUSE_ALV_VARIANT_F4'
    EXPORTING
      is_variant = g_variant
      i_save     = g_save
*     it_default_fieldcat =
    IMPORTING
      e_exit     = g_exit
      es_variant = gx_variant
    EXCEPTIONS
      not_found  = 2.
  IF sy-subrc = 2.
    MESSAGE ID sy-msgid TYPE 'S'      NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.
    IF g_exit = space.
      p_vari = gx_variant-variant.
    ENDIF.
  ENDIF.

ENDFORM.                               " F4_FOR_VARIANT

*&---------------------------------------------------------------------*
*&      Form  PAI_OF_SELECTION_SCREEN
*&---------------------------------------------------------------------*
FORM pai_of_selection_screen.

  IF NOT p_vari IS INITIAL.
    MOVE g_variant TO gx_variant.
    MOVE p_vari TO gx_variant-variant.
    CALL FUNCTION 'REUSE_ALV_VARIANT_EXISTENCE'
      EXPORTING
        i_save     = g_save
      CHANGING
        cs_variant = gx_variant.
    g_variant = gx_variant.
  ELSE.
    PERFORM initialize.
  ENDIF.

ENDFORM.                               " PAI_OF_SELECTION_SCREEN

*&---------------------------------------------------------------------*
*&      Form  DOCUMENT_DISPLAY
*&---------------------------------------------------------------------*
FORM  document_display USING p_opbel TYPE opbel_kk.

  CALL FUNCTION 'FKK_FPE0_INIT'.
  CALL FUNCTION 'FKK_FPE0_START_TRANSACTION'
    EXPORTING
      tcode  = 'FPE3'
      opbel  = p_opbel
    EXCEPTIONS
      OTHERS = 1.
  IF sy-subrc = 1.
    MESSAGE e036(>4) WITH p_opbel.
  ENDIF.

ENDFORM.                               " DOCUMENT_DISPLAY

*&---------------------------------------------------------------------*
*&      Form  call_event_1201
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PV_APPLK   text
*      -->PV_VTREF   text
*----------------------------------------------------------------------*
FORM call_event_1201 USING pv_applk TYPE applk_kk
                           pv_vtref TYPE vtref_kk
                           pv_gpart TYPE gpart_kk
                           pv_subap TYPE subap_kk.

*-declaration
  DATA: t_fbstab LIKE tfkfbc  OCCURS 1  WITH HEADER LINE.

*-get function
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve  = '1201'
      i_applk  = pv_applk
    TABLES
      t_fbstab = t_fbstab.

*-execute function
  LOOP AT t_fbstab.
    CALL FUNCTION t_fbstab-funcc
      EXPORTING
        i_vtref       = pv_vtref
        i_gpart       = pv_gpart
        i_subap       = pv_subap
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc NE 0.
      MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno  WITH
        sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.
  ENDLOOP.

  SET EXTENDED CHECK OFF.
  IF 1 = 2. CALL FUNCTION 'FKK_SAMPLE_1201'.  ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                    "call_event_1201
*&---------------------------------------------------------------------*
*& Form SET_DISPLAY_OPTIONS
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM set_display_options .

  g_layout-zebra             = 'X'.
  g_layout-cell_merge        = 'N'.
  g_layout-colwidth_optimize = 'X'.

  g_sort-spos = '1'.
  g_sort-fieldname = 'WAERS'.
  g_sort-up = 'X'.
  g_sort-subtot = 'X'.
  APPEND g_sort.
  CLEAR g_sort.
  g_sort-spos = '2'.
  g_sort-fieldname = 'OPBEL'.
  g_sort-up = 'X'.
  APPEND g_sort.
  CLEAR g_sort.
  g_sort-spos = '3'.
  g_sort-fieldname = 'AUSDT'.
  g_sort-down = 'X'.
  APPEND g_sort.

ENDFORM.             "SET_DISPLAY_OPTIONS

INCLUDE fkc_ut_rfkkmaex IF FOUND.
*&---------------------------------------------------------------------*
*& Form fieldcat_init
*&---------------------------------------------------------------------*
FORM fieldcat_init USING rt_fieldcat TYPE slis_t_fieldcat_alv.

* Initialization fieldcatalog (Halbautomatisch)
  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_program_name         = g_repid
      i_internal_tabname     = g_tabname
      i_structure_name       = 'FKKMAEX_PLUS'
      i_client_never_display = 'X'
    CHANGING
      ct_fieldcat            = rt_fieldcat
    EXCEPTIONS
      OTHERS                 = 0.

* " Delete GSBER in cloud case
  IF cl_fica_features=>is_business_area_active( ) = space.
* IF cl_fkk_switch_check=>is_cloud( ) EQ 'X'.
    LOOP AT rt_fieldcat ASSIGNING FIELD-SYMBOL(<ls_fieldcat>)
      WHERE fieldname = 'GSBER'.
      <ls_fieldcat>-tech = 'X'.
      EXIT.
    ENDLOOP.
  ENDIF.

ENDFORM.
