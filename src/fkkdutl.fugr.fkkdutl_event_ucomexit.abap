FUNCTION fkkdutl_event_ucomexit.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_APPL_OBJ) LIKE  CFC_APPLOBJ STRUCTURE  CFC_APPLOBJ
*"  TABLES
*"      T_APPL_ITEM_ITAB
*"  CHANGING
*"     VALUE(CX_HANDLE) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"     VALUE(R_UCOMM) LIKE  SY-UCOMM
*"     VALUE(RS_SELFIELD) TYPE  SLIS_SELFIELD
*"----------------------------------------------------------------------

  DATA: l_t_alv_req_fields LIKE STANDARD TABLE OF salv_req_fields
                           WITH HEADER LINE,
        l_f_appl_item      LIKE fkkdutl_displ,
        l_cfc_control      TYPE cfc_control,
        l_flg_cancelled    LIKE boole-boole,
        l_state            LIKE cfc_state_tabincl-state,
        l_workstate        LIKE cfc_it_workstate-workstate,
        l_forbidden_state  LIKE cfc_state_tabincl-state,
        l_marked_index TYPE i,
        l_too_much_items,
        l_flg_leave_screen LIKE boole-boole.
  DATA l_bpcontact TYPE bcont-bpcontact.
  data l_bukrs type bukrs.

* default: fcode is not handled inside
  cx_handle = false.

* read control information
  CALL FUNCTION 'CFC_CONTROL_INFO_GET'
    IMPORTING
      e_control = l_cfc_control.

* read the current item
  READ TABLE t_appl_item_itab INDEX l_cfc_control-tabindex_detailscreen
       INTO  l_f_appl_item.

* Handle application-specific user commands
  CASE r_ucomm.

    WHEN 'SEL'.
** --  double click
*      PERFORM double_click TABLES   t_appl_item_itab
*                           USING    l_f_appl_item
*                           CHANGING rs_selfield.
*      cx_handle = true.

    WHEN 'FPM3'.
      IF l_f_appl_item-cotyp IS INITIAL.
*       First case: normal dunning history
        SUBMIT rfkkma02 WITH gpart = l_f_appl_item-gpart
                  WITH vkont = l_f_appl_item-vkont
                  WITH laufd = l_f_appl_item-laufd
                  WITH mazae = l_f_appl_item-mazae
                  WITH laufi = l_f_appl_item-laufi
                  WITH p_storn = 'X'
                  AND RETURN.
      ELSE.
*       Other case: correspondence dunning
        SUBMIT rfkkco06 WITH r_laufd = l_f_appl_item-laufd
                        WITH r_laufi = l_f_appl_item-laufi
                        WITH r_cotyp = l_f_appl_item-cotyp
                        WITH r_gpart = l_f_appl_item-gpart
                        WITH r_vkont = l_f_appl_item-vkont
                        WITH r_vtref = l_f_appl_item-vtref
                        WITH p_storn = 'X'
                        AND RETURN.
      ENDIF.

    WHEN 'EDIT'.
*     User wants to change the content of some fields on the screen
*     Check authority
      if l_f_appl_item-stdbk is initial.
        l_bukrs = l_f_appl_item-opbuk.
      else.
        l_bukrs = l_f_appl_item-stdbk.
      endif.
      AUTHORITY-CHECK OBJECT 'F_KKDUTL'
                          ID 'ACTVT' FIELD '02'
                          ID 'BUKRS' FIELD l_bukrs.
      IF sy-subrc <> 0.
        CLEAR r_ucomm.
        MESSAGE e059(>3) WITH text-ato text-act '02'.
      ENDIF.
*     Switch to edit mode
      in_edit_mode = yes.

    WHEN 'FPL9'.
* --  display account balance
      CALL FUNCTION 'AUTHORITY_CHECK_TCODE'
        EXPORTING
          tcode  = 'FPL9'
        EXCEPTIONS
          ok     = 0
          OTHERS = 3.
      IF sy-subrc <> 0.
*      Keine Berechtigung für Transaktion &
        MESSAGE e172(00) WITH 'FPL9'.
      ELSE.
        SET PARAMETER ID 'BPA' FIELD l_f_appl_item-gpart.
        SET PARAMETER ID 'KTO' FIELD l_f_appl_item-vkont.
        SET PARAMETER ID '8EC' FIELD l_f_appl_item-vtref.
        CALL TRANSACTION 'FPL9'.
      ENDIF.

    WHEN 'CONT'.
      SUBMIT rectma01
              WITH pa_tage = 100
              WITH so_part = l_f_appl_item-gpart SIGN 'I'
              WITH ck_datu = 'X'
              WITH ck_bear = 'X'
              WITH ck_klas = 'X'
              WITH ck_acti = 'X'
              AND RETURN.

    WHEN 'CRCT'.    " Create customer contact
      CALL FUNCTION 'AUTHORITY_CHECK_TCODE'
        EXPORTING
          tcode  = 'BCT0'
        EXCEPTIONS
          ok     = 0
          not_ok = 2
          OTHERS = 3.
      IF sy-subrc <> 0.
        MESSAGE e172(00) WITH 'BCT0'.
*       Keine Berechtigung für Transaktion &
      ELSE.
*       DATA l_exit_type LIKE bcontgen-exit_type.
        CLEAR l_bpcontact.
        IF l_f_appl_item-cotyp IS INITIAL.
*         Normal dunning
          CALL FUNCTION 'BCONTACT_CREATE'
            EXPORTING
              x_upd_online    = 'X'
              x_prgcontext    = 'SAPLFKKDUTL'
              x_subcontext    = 'MANU'
              x_partner       = l_f_appl_item-gpart
              x_altpartner    = l_f_appl_item-telgpart
            IMPORTING
              y_new_bpcontact = l_bpcontact
            EXCEPTIONS
              OTHERS          = 0.
*       Take new contact number as indicator for successful creation:
*       (Any error during creation will have been shown interactively)
          IF NOT l_bpcontact IS INITIAL.
*         Add object link to dunning notice
            PERFORM create_object_link USING l_f_appl_item l_bpcontact.
          ENDIF.
        ELSE.
*         Correspondence dunning case
          CALL FUNCTION 'BCONTACT_CREATE'
            EXPORTING
              x_upd_online    = 'X'
              x_prgcontext    = 'SAPLFKKDUTL'
              x_subcontext    = 'MANC'
              x_partner       = l_f_appl_item-gpart
              x_altpartner    = l_f_appl_item-telgpart
            IMPORTING
              y_new_bpcontact = l_bpcontact
            EXCEPTIONS
              OTHERS          = 0.
        ENDIF.
      ENDIF.
*    WHEN 'RESUBMIT'.
** --  standard fcode for resubmission on list
** --  check that at least one item is marked
*      PERFORM check_items_marked TABLES t_appl_item_itab.
*
** ----call resubmit function (sending a popup)
*      CALL FUNCTION 'CFC_RESUBMIT_DATE_SET'
*        EXPORTING
*          i_applobj              = i_appl_obj
*          ix_admin_calling       = l_cfc_control-x_adminmode
*          ix_only_marked_entries = true
*          i_max_resubmit_days    = 10
*          i_forbidden_state      = con_state_done
*        TABLES
*          t_appl_tab             = t_appl_item_itab.
*
*      cx_handle = true.

    WHEN 'CUST'.
*     Call the customer function via event 9011
      PERFORM event_9011 USING l_f_appl_item.

    WHEN 'DONE'.
      DATA l_is_done TYPE xfeld.
*     Check that state of document isn't already done
      IF l_f_appl_item-state <> con_state_done  AND
         l_f_appl_item-state <> con_state_done_transf.
*       Change status
        PERFORM set_item_done TABLES   t_appl_item_itab
                                USING    i_appl_obj
                                         l_f_appl_item
                                CHANGING l_cfc_control
                                         l_is_done.
        IF l_is_done = 'X'.
          cx_handle = true.
*         Create a customer contact automatically
          CLEAR l_bpcontact.
          IF l_f_appl_item-cotyp IS INITIAL.
*           Normal open item dunning case
            CALL FUNCTION 'BCONTACT_CREATE'
              EXPORTING
                x_upd_online    = 'X'
                x_no_dialog     = 'X'
                x_prgcontext    = 'SAPLFKKDUTL'
                x_subcontext    = 'AUTO'
                x_partner       = l_f_appl_item-gpart
                x_altpartner    = l_f_appl_item-telgpart
              IMPORTING
                y_new_bpcontact = l_bpcontact
              EXCEPTIONS
                OTHERS          = 0.
          ELSE.
*           Correspondence dunning case (different sub-context)
            CALL FUNCTION 'BCONTACT_CREATE'
              EXPORTING
                x_upd_online    = 'X'
                x_no_dialog     = 'X'
                x_prgcontext    = 'SAPLFKKDUTL'
                x_subcontext    = 'AUTC'
                x_partner       = l_f_appl_item-gpart
                x_altpartner    = l_f_appl_item-telgpart
              IMPORTING
                y_new_bpcontact = l_bpcontact
              EXCEPTIONS
                OTHERS          = 0.
          ENDIF.
*         Take new contact number as indicator for successful creation:
          IF l_bpcontact IS INITIAL.
*           Es wurde kein Kundenkontakt erzeugt
            MESSAGE s040(r2).
          ELSE.
*            Kundenkontakt yxz wurde angelegt
            MESSAGE s004(r2) WITH text-001 l_bpcontact.
            IF l_f_appl_item-cotyp IS INITIAL.
*             Normal open item dunning case
*             Additionally create the object link to the dunning notice:
             PERFORM create_object_link USING l_f_appl_item l_bpcontact.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.

    WHEN 'DOITEM' OR 'F2_CODE'.
*     Item has been selected via doubleclick or mark + clarif
*     Do not start in edit mode
*     (Editable fields should be grey.)
      in_edit_mode = no.

      PERFORM get_first_marked_item TABLES t_appl_item_itab USING 0
          CHANGING l_marked_index
                   l_too_much_items.
      IF l_marked_index IS INITIAL AND
               NOT rs_selfield-tabindex IS INITIAL.
        READ TABLE t_appl_item_itab INDEX rs_selfield-tabindex.
        l_marked_index = rs_selfield-tabindex.
      ELSEIF l_marked_index IS NOT INITIAL
         AND l_too_much_items IS INITIAL
         AND rs_selfield-tabindex IS INITIAL.
*        --- note 3077602 ---
*        this is a special case, when you select the item with "Select all"
         rs_selfield-tabindex = l_marked_index.
      ENDIF.
      IF NOT l_marked_index IS INITIAL AND
             l_too_much_items IS INITIAL.
        CALL FUNCTION 'CFCB_EVENT_UCOMEXIT_ALL_STNDRD'
          EXPORTING
            i_appl_obj       = i_appl_obj
          TABLES
            t_appl_item_itab = t_appl_item_itab
          CHANGING
            cx_handle        = cx_handle
            r_ucomm          = r_ucomm
            rs_selfield      = rs_selfield.
*       Unlock phone dunning entry
        CALL FUNCTION 'CFC_DEQUEUE_ITEM'
          EXPORTING
            I_APPLOBJ         =  i_appl_obj
            I_APPL_ITEM       =  t_appl_item_itab.
      ENDIF.

    WHEN OTHERS.
*     call standard function modules to handle these fcodes

      CALL FUNCTION 'CFCB_EVENT_UCOMEXIT_ALL_STNDRD'
        EXPORTING
          i_appl_obj       = i_appl_obj
        TABLES
          t_appl_item_itab = t_appl_item_itab
        CHANGING
          cx_handle        = cx_handle
          r_ucomm          = r_ucomm
          rs_selfield      = rs_selfield.

  ENDCASE.

* Refresh-command for ALV and col_stable ROW_STABLE
  rs_selfield-refresh = true.
  rs_selfield-col_stable = true.
  rs_selfield-row_stable = true.

ENDFUNCTION.

*&---------------------------------------------------------------------*
*&      Form  set_item_done
*&---------------------------------------------------------------------*
*       no resubmission of entry, set state to done
*----------------------------------------------------------------------*
FORM set_item_done TABLES   t_appl_item_itab STRUCTURE fkkdutl_displ
                     USING    u_appl_obj       LIKE  cfc_applobj
                              u_fmcadlot_displ LIKE  fkkdutl_displ
                     CHANGING c_cfc_control    TYPE  cfc_control
                              c_is_done        TYPE  xfeld.

  DATA: l_answer TYPE c.

* Call savety popup to confirm the change of the state
* to 'done'
  CALL FUNCTION 'POPUP_TO_CONFIRM_STEP'
    EXPORTING
      textline1      = text-002
      textline2      = text-003
      titel          = text-004
      cancel_display = ' '
    IMPORTING
      answer         = l_answer.
  IF l_answer = 'J' OR l_answer = 'Y'.
*   Set state of entry to done
    CALL FUNCTION 'CFC_STATE_SET'
         EXPORTING
              i_applobj         = u_appl_obj
              i_state           = con_state_done
              i_workstate       = space
              ix_save_initial_workstate = 'X'   " Forget workstate!
              i_tabindex        = c_cfc_control-tabindex_detailscreen
              i_forbidden_state = con_state_done
         TABLES
              t_appl_tab        = t_appl_item_itab.
*   Request leaving the detail screen
    c_cfc_control-user_exit_detailscreen = true.
    CALL FUNCTION 'CFC_CONTROL_INFO_SET'
      EXPORTING
        i_control = c_cfc_control.
    c_is_done = 'X'.
  ELSE.
    c_is_done = space.
  ENDIF.

ENDFORM.                    " set_item_done


*&---------------------------------------------------------------------*
*&      Form  create_object_link
*&---------------------------------------------------------------------*
*       The business partner contact should be connected to the dunning
*       notice
*----------------------------------------------------------------------*
FORM create_object_link USING p_appl_item  TYPE fkkdutl_displ
                              p_bpcontact  TYPE bcont-bpcontact.

  DATA lt_bcont_obj LIKE bcont_obj OCCURS 1 WITH HEADER LINE.

* Initialize
  CLEAR lt_bcont_obj.
  REFRESH lt_bcont_obj.
* Bild object link table with 1 entry
  lt_bcont_obj-bpcontact = p_bpcontact.
  lt_bcont_obj-objrole   = 'DEFAULT'.
  lt_bcont_obj-objtype   = 'CA_DUNNING'.
  lt_bcont_obj-objkey(8)    = p_appl_item-laufd.
  lt_bcont_obj-objkey+8(6)  = p_appl_item-laufi.
  lt_bcont_obj-objkey+14(10) = p_appl_item-gpart.
  lt_bcont_obj-objkey+24(12) = p_appl_item-vkont.
  lt_bcont_obj-objkey+36(6)  = p_appl_item-mazae.
  APPEND lt_bcont_obj.
* Create the object link
  CALL FUNCTION 'BCONTACT_CREATE_RELATIONS'
    TABLES
      tx_bconto = lt_bcont_obj
    EXCEPTIONS
      OTHERS    = 0. " do not care if it does not work
* Verbuchung des Objektlinks. Sonst kommt er nicht auf die Datenbank.
  COMMIT WORK.

ENDFORM.           " CREATE_OBJECT_LINK


*&---------------------------------------------------------------------*
*&      Form  event_9011
*&---------------------------------------------------------------------*
FORM event_9011 USING p_appl_item TYPE fkkdutl_displ.

  DATA l_dfkkcfduntel TYPE dfkkcfduntel.
  DATA l_applk TYPE fkkko-applk.
  DATA t_fbstab LIKE tfkfbc OCCURS 1 WITH HEADER LINE.

* Determine the active function module for current application
  CALL FUNCTION 'FKK_GET_APPLICATION'
    IMPORTING
      e_applk = l_applk.
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve  = '9011'
      i_applk  = l_applk
    TABLES
      t_fbstab = t_fbstab.
  MOVE-CORRESPONDING p_appl_item TO l_dfkkcfduntel.         "#EC ENHOK
* Call the event function module
  LOOP AT t_fbstab.
    CALL FUNCTION t_fbstab-funcc
      EXPORTING
        i_dfkkcfduntel = l_dfkkcfduntel.
  ENDLOOP.
* Where-used for event
  SET EXTENDED CHECK OFF.
  IF 0 = 1. CALL FUNCTION 'FKK_SAMPLE_9011'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                                                    "event_9011

*&---------------------------------------------------------------------*
*&      Form  check_items_marked
*&---------------------------------------------------------------------*
*       check if at least one item is marked
*----------------------------------------------------------------------*
FORM check_items_marked
                 TABLES t_appl_item_itab STRUCTURE fkkdutl_displ.

  FIELD-SYMBOLS: <mark>  LIKE cfc_mark_icon-mark.
  DATA: l_marked_index  LIKE sy-tabix VALUE 0.


  LOOP AT t_appl_item_itab.

* -- Bind attribute MARK at field-symbol
    ASSIGN COMPONENT gc_mark_field OF STRUCTURE t_appl_item_itab
                     TO <mark>.

    IF <mark> = true.
* ---- current item marked
      l_marked_index = sy-tabix.
      EXIT.
    ENDIF.

  ENDLOOP.

  IF l_marked_index <= 0.
* -- no item is marked
    CALL FUNCTION 'CFC_MESSAGE_STORE'
      EXPORTING
        i_msgid = gc_msgid_cfc
        i_msgty = gc_msg_error
        i_msgno = '081'.
    IF 1 = 2. MESSAGE e081(>cfc). ENDIF.
  ENDIF.

ENDFORM.                    " check_items_marked



*&--------------------------------------------------------------------*
*&      Form  get_first_marked_item
*&--------------------------------------------------------------------*
* check if only one item is marked and return marked index
*  - if more then one is marked an error is raised
*  - if none is marked l_cursor_index is returned
*---------------------------------------------------------------------*
FORM get_first_marked_item TABLES t_appl_item_itab
                            USING  l_cursor_index LIKE sy-tabix
                         CHANGING e_marked_index LIKE sy-tabix
                                  e_too_much_items.

  FIELD-SYMBOLS: <mark>  LIKE cfc_mark_icon-mark.

  CLEAR e_marked_index.
  e_too_much_items = false.

  LOOP AT t_appl_item_itab.

* -- Bind attribute MARK at field-symbol
    ASSIGN COMPONENT gc_mark_field OF STRUCTURE t_appl_item_itab
                     TO <mark>.

    IF <mark> = true.
      IF NOT e_marked_index IS INITIAL.
* ------- more than one item marked -> exit.
        CLEAR: e_marked_index.
        CALL FUNCTION 'CFC_MESSAGE_STORE'
          EXPORTING
            i_msgid = gc_msgid_cfc
            i_msgty = gc_msg_error
            i_msgno = '082'.
        IF 1 = 2. MESSAGE e082(>cfc). ENDIF.
* ------- set flag: to much items
        e_too_much_items = true.
        EXIT.
      ELSE.
* ---- current item marked
        e_marked_index = sy-tabix.
      ENDIF.
    ENDIF.
  ENDLOOP.

  IF e_marked_index IS INITIAL AND e_too_much_items = false.
* -- none is marked -> result is cursor position
    e_marked_index = l_cursor_index.
  ENDIF.

ENDFORM.                    " GET_FIRST_MARKED_ITEM
