FUNCTION fkk_sample_0363.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FKKMAKO) TYPE  FKKMAKO
*"     REFERENCE(I_SEGMENT_REQUIRED) TYPE  BOOLE-BOOLE OPTIONAL
*"  EXPORTING
*"     REFERENCE(E_VKONT) TYPE  FKKMAKO-VKONT
*"     REFERENCE(E_VTREF) TYPE  FKKMAKO-VTREF
*"     REFERENCE(E_SUBAP) TYPE  FKKMAKO-SUBAP
*"     REFERENCE(E_SPART) TYPE  FKKMAKO-SPART
*"     REFERENCE(E_SEGMENT) TYPE  FKKMAZE-SEGMENT
*"     REFERENCE(E_PRCTR) TYPE  FKKMAZE-PRCTR
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"  EXCEPTIONS
*"      INVALID_DATA
*"----------------------------------------------------------------------

  DATA: lt_fkkmaze LIKE fkkmaze OCCURS 10 WITH HEADER LINE.
  TYPES: BEGIN OF segment_mbeth,
           segment LIKE fkkmaze-segment,
           mbeth   LIKE fkkmaze-mbeth,
         END OF  segment_mbeth.
  DATA:  wa_segment_mbeth TYPE segment_mbeth,
         lt_segment_mbeth TYPE TABLE OF segment_mbeth.

  TYPES: BEGIN OF prctr_mbeth,
           prctr   LIKE fkkmaze-prctr,
           mbeth   LIKE fkkmaze-mbeth,
         END OF  prctr_mbeth.
  DATA:  wa_prctr_mbeth   TYPE prctr_mbeth,
         lt_prctr_mbeth   TYPE TABLE OF prctr_mbeth.

  STATICS:
         lv_tfk001b       TYPE tfk001b.


  lt_fkkmaze[] = t_fkkmaze[].

  IF i_fkkmako-vkont IS INITIAL OR i_fkkmako-vtref IS INITIAL.
* copy to a local table because NOTHING should be changed at table
* t_fkkmaze in this function module.
    SORT lt_fkkmaze BY vkont subap vtref.
    READ TABLE lt_fkkmaze INDEX 1.
    IF sy-subrc <> 0.
      MESSAGE e033(>3) RAISING invalid_data.
    ENDIF.
    IF NOT lt_fkkmaze-gpart IS INITIAL.
*   Do not return a Value for GPART
*   e_gpart = lt_fkkmaze-gpart.
    ELSE.
      MESSAGE e033(>3) RAISING invalid_data.
    ENDIF.
    e_vkont = lt_fkkmaze-vkont.
    e_vtref = lt_fkkmaze-vtref.
    e_subap = lt_fkkmaze-subap.
    e_spart = lt_fkkmaze-spart.
  ELSE.
    e_vkont = i_fkkmako-vkont.
    e_vtref = i_fkkmako-vtref.
    e_subap = i_fkkmako-subap.
    e_spart = i_fkkmako-spart.
  ENDIF.

  CHECK NOT i_segment_required IS INITIAL.

*  SORT lt_fkkmaze BY mbeth DESCENDING.
*
*  LOOP AT lt_fkkmaze WHERE NOT segment IS INITIAL.
*    CALL FUNCTION 'FKK_SEGMENT_CHECK'
*      EXPORTING
*        i_bukrs   = i_fkkmako-stdbk
*        i_segment = lt_fkkmaze-segment
*      EXCEPTIONS
*        not_valid = 1
*        OTHERS    = 2.
*    IF sy-subrc EQ 0.
*      MOVE lt_fkkmaze-segment TO e_segment.
*      EXIT.
*    ENDIF.
*  ENDLOOP.

  LOOP AT lt_fkkmaze WHERE NOT segment IS INITIAL.
    wa_segment_mbeth-segment = lt_fkkmaze-segment.
    wa_segment_mbeth-mbeth = lt_fkkmaze-mbeth.
    COLLECT wa_segment_mbeth INTO lt_segment_mbeth.
  ENDLOOP.

  DESCRIBE TABLE lt_segment_mbeth LINES sy-tfill.
  IF sy-tfill > 0.
    SORT lt_segment_mbeth BY mbeth DESCENDING.
    READ TABLE lt_segment_mbeth INDEX 1 INTO wa_segment_mbeth.

    e_segment = wa_segment_mbeth-segment.
  ENDIF.

*------- determine profit center if foreseen in company code
  IF lv_tfk001b-bukrs NE i_fkkmako-stdbk.
    CLEAR lv_tfk001b.
    CALL FUNCTION 'FKK_COMP_CODE_DATA'
      EXPORTING
        i_bukrs         = i_fkkmako-stdbk
      IMPORTING
        e_tfk001b       = lv_tfk001b
      EXCEPTIONS
        others          = 0.
  ENDIF.
  IF lv_tfk001b-pctop NE space.
    LOOP AT lt_fkkmaze..
      wa_prctr_mbeth-prctr = lt_fkkmaze-prctr.
      wa_prctr_mbeth-mbeth = lt_fkkmaze-mbeth.
      COLLECT wa_prctr_mbeth INTO lt_prctr_mbeth.
    ENDLOOP.
    SORT lt_prctr_mbeth BY mbeth DESCENDING.
    READ TABLE lt_prctr_mbeth INDEX 1 INTO wa_prctr_mbeth.

    e_prctr = wa_prctr_mbeth-prctr.
  ENDIF.
ENDFUNCTION.
