*----------------------------------------------------------------------*
***INCLUDE LFKKDUTLF01 .
*----------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Form  set_cfc_control
*&---------------------------------------------------------------------*
*       Status can not be set directly because it is a subscreen
*----------------------------------------------------------------------*
FORM set_cfc_control.

  DATA: l_cfc_control        TYPE cfc_control.

* Determine control information
  CALL FUNCTION 'CFC_CONTROL_INFO_GET'
    IMPORTING
      e_control = l_cfc_control.

  IF item_can_be_changed = yes.
    l_cfc_control-pf_key_detailscreen     = '3000'. " Status für Dynpro
  ELSE.
    l_cfc_control-pf_key_detailscreen     = '3000_NO_CHANGE'.
  ENDIF.
  l_cfc_control-pf_key_prg_detailscreen = 'SAPLFKKDUTL'.

* Set control information
  CALL FUNCTION 'CFC_CONTROL_INFO_SET'
    EXPORTING
      i_control = l_cfc_control.

ENDFORM.                    " set_cfc_control

*&---------------------------------------------------------------------*
*&      Form  get_data_from_cfc
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM get_data_from_cfc.

  DATA ls_cfc_control TYPE cfc_control.

* Determine item
  CALL FUNCTION 'CFC_INFO_POPUP_ITEM_GET'
    IMPORTING
      e_appl_item = fkkdutl_displ.

* Get data for dynpro from dunning history tables
  SELECT SINGLE * FROM fkkmako WHERE laufi = fkkdutl_displ-laufi
                               AND   laufd = fkkdutl_displ-laufd
                               AND   gpart = fkkdutl_displ-gpart
                               AND   vkont = fkkdutl_displ-vkont
                               AND   mazae = fkkdutl_displ-mazae.
  SELECT SINGLE * FROM fkkmakt WHERE laufi = fkkdutl_displ-laufi
                               AND   laufd = fkkdutl_displ-laufd
                               AND   gpart = fkkdutl_displ-gpart
                               AND   vkont = fkkdutl_displ-vkont
                               AND   mazae = fkkdutl_displ-mazae
                               AND   akzae = fkkdutl_displ-akzae.
* Item can be edited if status is not 'done'
  IF fkkdutl_displ-state <> con_state_done_transf AND
    fkkdutl_displ-state <> con_state_done.
    item_can_be_changed = yes.
  ELSE.
    item_can_be_changed = no.
  ENDIF.

* -- get control information
  CALL FUNCTION 'CFC_CONTROL_INFO_GET'
    IMPORTING
      e_control = ls_cfc_control.
* -- item not editable if called without clarify function code
  IF ls_cfc_control-x_detail_no_clarify = true.
    item_can_be_changed = no.
  ENDIF.



ENDFORM.                    " get_data_from_cfc

*&---------------------------------------------------------------------*
*&      Form  SAVE_CF_AT_LOCAL_MEM_AND_DB
*&---------------------------------------------------------------------*
*       save clearing item
*----------------------------------------------------------------------*
FORM save_cf_at_local_mem_and_db
                  TABLES c_t_dfkk STRUCTURE dfkkcfduntel
                  USING  u_f_dfkk LIKE      dfkkcfduntel.

  APPEND u_f_dfkk TO c_t_dfkk.

* check if perform DB update on commit is called
  IF g_perform_on_commit_called = false.
* --- call DB update form
    PERFORM update_clarify_lot_on_db ON COMMIT.
* --- mark perform DB update on commit is called
    g_perform_on_commit_called = true.
  ENDIF.

ENDFORM.                    " SAVE_CF_AT_LOCAL_MEM_AND_DB

*&---------------------------------------------------------------------*
*&      Form  UPDATE_CLARIFY_LOT_ON_DB
*&---------------------------------------------------------------------*
*       update on database
*----------------------------------------------------------------------*
FORM update_clarify_lot_on_db.

  MODIFY dfkkcfduntel FROM TABLE g_t_dfkkcfduntel.

* refresh local memory for next storing
  REFRESH g_t_dfkkcfduntel.
  g_perform_on_commit_called = false.

ENDFORM.                    " UPDATE_CLARIFY_LOT_ON_DB

*&---------------------------------------------------------------------*
*&      Form  event_9011_text
*&---------------------------------------------------------------------*
FORM event_9011_text.

  DATA l_applk TYPE fkkko-applk.
  DATA t_fbstab LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
  DATA l_string TYPE string.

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
* Where-used for event
  SET EXTENDED CHECK OFF.
  IF 0 = 1. CALL FUNCTION 'FKK_SAMPLE_9011'. ENDIF.
  SET EXTENDED CHECK ON.
* Call the event function module
  LOOP AT t_fbstab.
    CALL FUNCTION t_fbstab-funcc
      EXPORTING
        i_get_text  = 'X'
      IMPORTING
        e_menu_text = l_string.
  ENDLOOP.
* Set the Text into the global variable for menu and button
  MOVE l_string TO  cust_button.

ENDFORM.                    " event_9011_text

*&---------------------------------------------------------------------*
*&      Form  activate_object_link
*&---------------------------------------------------------------------*
FORM activate_object_link.

  IF fkkdutl_displ-cotyp IS INITIAL.
*   Only for open item dunning
    g_objkey(8)    = fkkdutl_displ-laufd.
    g_objkey+8(6)  = fkkdutl_displ-laufi.
    g_objkey+14(10) = fkkdutl_displ-gpart.
    g_objkey+24(12) = fkkdutl_displ-vkont.
    g_objkey+36(6)  = fkkdutl_displ-mazae.
*   Provide button for generic object link
    CALL FUNCTION 'SWU_OBJECT_PUBLISH'
      EXPORTING
        objtype = 'CA_DUNNING'
        objkey  = g_objkey.
  ENDIF.

ENDFORM.                    " activate_object_link

*&---------------------------------------------------------------------*
*&      Form  delete_object_link
*&---------------------------------------------------------------------*
FORM delete_object_link.

  IF fkkdutl_displ-cotyp IS INITIAL.
*   Only for open item dunning
*   Delete button for generic object link to the present dunning
    CALL FUNCTION 'SWU_OBJECT_RESTORE'
      EXPORTING
        objtype = 'CA_DUNNING'
        objkey  = g_objkey.
  ENDIF.

ENDFORM.                    " delete_object_link

*&---------------------------------------------------------------------*
*&      Form  get_descriptions
*&---------------------------------------------------------------------*
*       Fill the dynpro fields
*&---------------------------------------------------------------------*
FORM get_descriptions.

  DATA l_fkkvk TYPE fkkvk.

* Text for contract account
  IF NOT fkkdutl_displ-vkont IS INITIAL.
    CALL FUNCTION 'FKK_FKKVK_READ'
      EXPORTING
        i_vkont = fkkdutl_displ-vkont
      IMPORTING
        e_fkkvk = l_fkkvk
      EXCEPTIONS
        OTHERS  = 0.
    g_vkbez = l_fkkvk-vkbez.
  ELSE.
    CLEAR g_vkbez.
  ENDIF.
* Text for telephone partner
  IF NOT fkkdutl_displ-telgpart IS INITIAL.
    CALL FUNCTION 'FKK_PARTNER_HEADER_DISPLAY'
      EXPORTING
        x_partner = fkkdutl_displ-telgpart
      IMPORTING
        y_text1   = g_telgpart_descr
      EXCEPTIONS
        OTHERS    = 0.
  ELSE.
    CLEAR g_telgpart_descr.
  ENDIF.
* Text for underlying business partner
  IF NOT fkkdutl_displ-gpart IS INITIAL.
    CALL FUNCTION 'FKK_PARTNER_HEADER_DISPLAY'
      EXPORTING
        x_partner = fkkdutl_displ-gpart
      IMPORTING
        y_text1   = g_gpart_descr
      EXCEPTIONS
        OTHERS    = 0.
  ELSE.
    CLEAR g_gpart_descr.
  ENDIF.
* Text for contact -> call event 0201
  DATA l_applk TYPE fkkko-applk.
  DATA lt_fbstab LIKE tfkfbc  OCCURS 1 WITH HEADER LINE.
  IF NOT fkkdutl_displ-vtref IS INITIAL.
    CALL FUNCTION 'FKK_GET_APPLICATION'
      IMPORTING
        e_applk = l_applk.
    CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
      EXPORTING
        i_applk  = l_applk
        i_fbeve  = '0201'
      TABLES
        t_fbstab = lt_fbstab.
    READ TABLE lt_fbstab INDEX 1.
    CALL FUNCTION lt_fbstab-funcc
      EXPORTING
        i_vtref = fkkdutl_displ-vtref
      IMPORTING
        e_vbez  = g_vtref_descr
      EXCEPTIONS
        OTHERS  = 0.
  ELSE.
    CLEAR g_vtref_descr.
  ENDIF.
* Description for correspondence type
  DATA l_tfk070at TYPE tfk070at.
  IF NOT fkkdutl_displ-cotyp IS INITIAL.
    CALL FUNCTION 'FKK_GET_CORR_CUSTOMIZING'
      EXPORTING
        i_cotyp    = fkkdutl_displ-cotyp
      IMPORTING
        e_tfk070at = l_tfk070at.
    g_cotyp_descr = l_tfk070at-cotxt.
  ELSE.
    CLEAR g_cotyp_descr.
  ENDIF.
  CLEAR: tfk047at, tfk047bt.                       "Note 1993867
* Text for dunning procedure
  IF fkkdutl_displ-mahnv IS NOT INITIAL.                    "Note 2360544
    SELECT SINGLE * FROM tfk047at WHERE spras = sy-langu AND
                                        mahnv = fkkdutl_displ-mahnv.
*   Text for dunning level
  SELECT SINGLE * FROM tfk047bt WHERE spras = sy-langu AND
                                      mahnv = fkkdutl_displ-mahnv AND
                                      mahns = fkkdutl_displ-mahns.
  ENDIF.
* Text for collection strategy and collection step          ">>Note 2360544
  CLEAR: tfk047xt, tfk047ut.
  IF fkkdutl_displ-strat IS NOT INITIAL.
*   Text for collection strategy
    SELECT SINGLE * FROM tfk047xt WHERE spras = sy-langu AND
                                        strat = fkkdutl_displ-strat.
  ENDIF.
  IF fkkdutl_displ-step IS NOT INITIAL.
*   Text for collection step
    SELECT SINGLE * FROM tfk047ut WHERE spras = sy-langu AND
                                        step  = fkkdutl_displ-step.
  ENDIF.                                                    "<<Note 2360544

ENDFORM.                    " get_descriptions
*&---------------------------------------------------------------------*
*&      Form  set_data_in_cfc
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM set_data_in_cfc .

  CALL FUNCTION 'CFC_INFO_POPUP_ITEM_SET'
    EXPORTING
      i_appl_item = fkkdutl_displ.

ENDFORM.                    " set_data_in_cfc
