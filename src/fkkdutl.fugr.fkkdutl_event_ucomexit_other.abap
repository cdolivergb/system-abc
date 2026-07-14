FUNCTION fkkdutl_event_ucomexit_other.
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

  DATA: l_f_appl_item      LIKE fkkdutl_displ,
        l_cfc_control      TYPE cfc_control.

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

    WHEN 'CONT'.
      SUBMIT rectma01
              WITH pa_tage = 100
              WITH so_part = l_f_appl_item-gpart SIGN 'I'
              WITH ck_datu = 'X'
              WITH ck_bear = 'X'
              WITH ck_klas = 'X'
              WITH ck_acti = 'X'
              VIA SELECTION-SCREEN
              AND RETURN.

    WHEN OTHERS.
*     Call the "normal" user command event function module
      CALL FUNCTION 'FKKDUTL_EVENT_UCOMEXIT'
        EXPORTING
          i_appl_obj       = i_appl_obj
        TABLES
          t_appl_item_itab = t_appl_item_itab
        CHANGING
          cx_handle        = cx_handle
          r_ucomm          = r_ucomm
          rs_selfield      = rs_selfield.

  ENDCASE.

ENDFUNCTION.
