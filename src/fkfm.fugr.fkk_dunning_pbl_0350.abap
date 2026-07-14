FUNCTION fkk_dunning_pbl_0350.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(I_TFK047L) TYPE  TFK047L
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"      T_FKKMAKT STRUCTURE  FKKMAKT
*"      T_FKKOP STRUCTURE  FKKOP
*"      T_FIMSG STRUCTURE  FIMSG
*"  CHANGING
*"     REFERENCE(C_FKKMAKO) TYPE  FKKMAKO
*"----------------------------------------------------------------------
  DATA:
    lt_msg   TYPE bal_t_msg,
    lt_fimsg TYPE fb_t_fimsg.

  CALL FUNCTION 'FKK_DUNNING_PF_NO_DET_0350'
    EXPORTING
      i_tfk047l = i_tfk047l
    TABLES
      t_fkkmaze = t_fkkmaze
      t_fkkmakt = t_fkkmakt
      t_fkkop   = t_fkkop
      t_fimsg   = t_fimsg
    CHANGING
      c_fkkmako = c_fkkmako.

  " create and collect the payment forms
  DATA(lo_pbl_dunning) = cl_fkk_pbl_dunning=>get_instance( ).
  IF lo_pbl_dunning->is_active( iv_bukrs = c_fkkmako-stdbk ) = 'X'.
    lo_pbl_dunning->collect_paytform_header(
    EXPORTING
      is_fkkmako     = c_fkkmako
    IMPORTING
         et_msg     = lt_msg ).
    lt_fimsg =
    CORRESPONDING #(
          lt_msg
            MAPPING msgid = msgid
                    msgty = msgty
                    msgno = msgno
                    msgv1 = msgv1
                    msgv2 = msgv2
                    msgv3 = msgv3
                    msgv4 = msgv4
      ).
    APPEND LINES OF lt_fimsg TO t_fimsg.
  ENDIF.

ENDFUNCTION.
