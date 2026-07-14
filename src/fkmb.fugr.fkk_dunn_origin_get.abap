FUNCTION FKK_DUNN_ORIGIN_GET .
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(I_BORIDENT) TYPE  BORIDENT
*"  EXPORTING
*"     REFERENCE(E_ORIGIN_TAB) TYPE  SLCM_T_ORIGIN
*"----------------------------------------------------------------------

  DATA: ls_origin  TYPE slcm_s_object_identifier,
        lv_gpart   TYPE FKKMAKO-GPART,
        lv_vkont   TYPE FKKMAKO-VKONT,
        lv_laufd   TYPE FKKMAKO-LAUFD,
        lv_laufi   TYPE FKKMAKO-LAUFI,
        lv_mazae    TYPE FKKMAKO-MAZAE,
        lv_ausdt   TYPE FKKMAKO-AUSDT,

        lt_sel_str TYPE rsds_frange_t,
        ls_sel_str LIKE LINE OF lt_sel_str,
        lt_selopt  TYPE rsds_selopt_t,
        ls_selopt  LIKE LINE OF lt_selopt.

  DATA: BEGIN OF ls_result,
          archivekey TYPE arkey,
          archiveofs TYPE admi_offst,
          opbel      LIKE fkkko-opbel,
        END OF ls_result,
        lt_result LIKE STANDARD TABLE OF ls_result.

  DATA: ls_origin_tab type slcm_s_origin.

* set default origin: NF - not found
  ls_origin_tab-origin = 'NF'.

* only for FI-CA dunning history
  IF i_borident-objtype NE 'CA_DUNNING'.
    APPEND ls_origin_tab TO e_origin_tab.
    RETURN.
  ENDIF.

* Parse the object key into individual fields.
* The following fields are from archiving object "FI_MKKDUNN"
* (tcode 'sara' - Archive Retrieval Configurator)
  DATA:
        lv_field_index TYPE I VALUE 0, lv_field_length TYPE I.

  DESCRIBE FIELD FKKMAKO-laufd LENGTH lv_field_length IN CHARACTER MODE.
  lv_laufd = substring( val = i_borident-objkey off = lv_field_index len  = lv_field_length  ). " Date ID

  lv_field_index = lv_field_index + lv_field_length.
  DESCRIBE FIELD FKKMAKO-laufi LENGTH lv_field_length IN CHARACTER MODE.
  lv_laufi = substring( val = i_borident-objkey off = lv_field_index len  = lv_field_length  ). " Identification

  lv_field_index = lv_field_index + lv_field_length.
  DESCRIBE FIELD FKKMAKO-gpart LENGTH lv_field_length IN CHARACTER MODE.
  lv_gpart = substring( val = i_borident-objkey off = lv_field_index len  = lv_field_length  ). " Business partner

  lv_field_index = lv_field_index + lv_field_length.
  DESCRIBE FIELD FKKMAKO-vkont LENGTH lv_field_length IN CHARACTER MODE.
  lv_vkont = substring( val = i_borident-objkey off = lv_field_index len  = lv_field_length  ). " Contract Acct

  lv_field_index = lv_field_index + lv_field_length.
  DESCRIBE FIELD FKKMAKO-mazae LENGTH lv_field_length IN CHARACTER MODE.
  lv_mazae = substring( val = i_borident-objkey off = lv_field_index len  = lv_field_length  ). " Dunning counter

*   check if the dunning history is in table FKKMAKO
    SELECT COUNT(*) UP TO 1 ROWS FROM FKKMAKO
      WHERE LAUFD = lv_laufd AND LAUFI = lv_laufi AND GPART = lv_gpart AND VKONT = lv_vkont AND MAZAE = lv_mazae.

    IF sy-subrc = 0.
      ls_origin_tab-origin = 'DB'. " found in database
      APPEND ls_origin_tab TO e_origin_tab.
    ELSE.
      " search further in archives
      ls_selopt-sign = 'I'.                " same 'sign' and 'option' for all search parameters, only different 'fieldnames' and 'low values.
      ls_selopt-option = 'EQ'.

      ls_sel_str-fieldname = 'LAUFD'.       " Date ID
      ls_selopt-low = lv_laufd.
      CLEAR lt_selopt.
      APPEND ls_selopt TO lt_selopt.
      ls_sel_str-selopt_t = lt_selopt.
      APPEND ls_sel_str TO lt_sel_str.

      ls_sel_str-fieldname = 'LAUFI'.      " Identification
      ls_selopt-low = lv_laufi.
      CLEAR lt_selopt.
      APPEND ls_selopt TO lt_selopt.
      ls_sel_str-selopt_t = lt_selopt.
      APPEND ls_sel_str TO lt_sel_str.

      ls_sel_str-fieldname = 'GPART'.      " Business partner
      ls_selopt-low = lv_gpart.
      CLEAR lt_selopt.
      APPEND ls_selopt TO lt_selopt.
      ls_sel_str-selopt_t = lt_selopt.
      APPEND ls_sel_str TO lt_sel_str.

      ls_sel_str-fieldname = 'VKONT'.      " Contract Acct
      ls_selopt-low = lv_vkont.
      CLEAR lt_selopt.
      APPEND ls_selopt TO lt_selopt.
      ls_sel_str-selopt_t = lt_selopt.
      APPEND ls_sel_str TO lt_sel_str.

      ls_sel_str-fieldname = 'MAZAE'.      " Dunning counter
      ls_selopt-low = lv_mazae.
      CLEAR lt_selopt.
      APPEND ls_selopt TO lt_selopt.
      ls_sel_str-selopt_t = lt_selopt.
      APPEND ls_sel_str TO lt_sel_str.

      CALL FUNCTION 'AS_API_READ'
        EXPORTING
          i_fieldcat   = 'SAP_FICA_DUNN01' " from value table AIND_STR1
          i_selections = lt_sel_str
        IMPORTING
          e_result     = lt_result
        EXCEPTIONS
          OTHERS       = 1.

      LOOP AT lt_result INTO ls_result.
        ls_origin_tab-origin         = 'AR'.
        ls_origin_tab-archive_key    = ls_result-archivekey.
        ls_origin_tab-archive_offset = ls_result-archiveofs.
        APPEND ls_origin_tab TO e_origin_tab.
      ENDLOOP.
  ENDIF.

ENDFUNCTION.
