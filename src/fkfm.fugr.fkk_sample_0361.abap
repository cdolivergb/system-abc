FUNCTION fkk_sample_0361.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"    REFERENCE(I_XNETT)     TYPE BOOLE-BOOLE DEFAULT SPACE
*"    REFERENCE(I_ONLY_CALC) TYPE XFELD       DEFAULT SPACE
*"  TABLES
*"    T_FKKMAZE STRUCTURE FKKMAZE
*"    T_FKKMAKT STRUCTURE FKKMAKT
*"    T_FKKOP   STRUCTURE FKKOP
*"    T_FKKOPK  STRUCTURE FKKOPK
*"    T_FIMSG   STRUCTURE FIMSG
*"    T_FKKOPL  STRUCTURE FKKOPL OPTIONAL
*"  CHANGING
*"    REFERENCE(C_FKKMAKO) LIKE FKKMAKO STRUCTURE FKKMAKO
*"    REFERENCE(C_FKKKO)   LIKE FKKKO   STRUCTURE FKKKO
*"----------------------------------------------------------------------

* Bonität wird im Event 0360 in den Mahnkopf gesetzt

* create lines
  READ TABLE gt_fkkchg INDEX 2.
  IF sy-subrc = 0.
*   Second charge: amount and charge type
    c_fkkmako-mge2m = gt_fkkchg-betrg.
    c_fkkmako-mg2ty = gt_fkkchg-chgty.
*   c_fkkmako-post2 = ?       Verbuchungskennzeichen soll sich aus
*                             Haupt- und Teilvorgang ergeben!
    IF i_only_calc = space.
      PERFORM create_lines
        TABLES   t_fimsg
                 t_fkkop
                 t_fkkopk
        USING    c_fkkmako
                 gt_fkkchg
                 g_vkont
                 g_vtref
                 g_subap
                 g_spart
                 i_xnett
        CHANGING c_fkkko.
*--fill form bundle number for dunning charge
      FIELD-SYMBOLS : <fbnum_1> TYPE any,
                      <fbnum_2> TYPE any.
      DATA : flg_active TYPE flag.
      CALL FUNCTION 'FKK_CHECK_SWITCH_ACTIVE'
        EXPORTING
          i_switch = 'PSCD_TRM_CC_1'
        IMPORTING
          e_active = flg_active.
      IF flg_active EQ abap_true.
        READ TABLE t_fkkmaze INDEX 1.
        ASSIGN COMPONENT 'FBNUM' OF STRUCTURE t_fkkmaze TO <fbnum_1>.
        IF sy-subrc IS INITIAL
          AND <fbnum_1> IS NOT INITIAL.
          LOOP AT t_fkkop.
            ASSIGN COMPONENT 'FBNUM' OF STRUCTURE t_fkkop TO <fbnum_2>.
            IF sy-subrc IS INITIAL.
              <fbnum_2> = <fbnum_1>.
              MODIFY t_fkkop.
            ENDIF.
          ENDLOOP.
        ENDIF.
      ENDIF.
*     Message for protocol
      DATA: l_betrw TYPE sy-msgv2.
*     External display of currency amount
      WRITE: gt_fkkchg-betrg TO l_betrw CURRENCY gt_fkkchg-waers LEFT-JUSTIFIED.

      CALL FUNCTION 'FKK_DUNNING_MESSAGE_APPEND'
        EXPORTING
          msgid   = '>3'
          msgno   = '265'
          msgv1   = '2'
          msgv2   = l_betrw
          msgv3   = gt_fkkchg-waers
          msgpr   = '4'
        TABLES
          t_fimsg = t_fimsg.
      SET EXTENDED CHECK OFF.
      IF 1 = 2.  MESSAGE s265(>3). ENDIF.
      SET EXTENDED CHECK ON.
    ENDIF.
  ELSE.
    CLEAR c_fkkmako-mge2m.
  ENDIF.

ENDFUNCTION.
