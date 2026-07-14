FUNCTION fkk_sample_0391.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  TABLES
*"      GT_OUTTAB STRUCTURE  FKKMAKO_PLUS
*"      GT_FIELDCAT TYPE  SLIS_T_FIELDCAT_ALV
*"----------------------------------------------------------------------


  data: wa_outtab       like line of gt_outtab,
        last_gpart      type fkkmako_plus-gpart,
        last_text       type fkkmako_plus-txt1gp,
        lf_tfk047u      type tfk047u.


  loop at gt_outtab into wa_outtab.

*fill business partner text --------------------------------------------
    call function 'FKK_DUNNING_GPART_TEXT'
      exporting
        i_fkkmako_plus = wa_outtab
      importing
        e_txt1gp       = wa_outtab-txt1gp.

    if not wa_outtab-step is initial.
      call function 'FKK_GET_TFK047U'
        exporting
          i_step          = wa_outtab-step
        importing
          e_tfk047u       = lf_tfk047u
        exceptions
          not_found       = 1
          parameter_error = 2
          others          = 3.
      if sy-subrc <> 0.
*        MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
*                WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
      else.
        move lf_tfk047u-steplevel to wa_outtab-steplevel.
        move lf_tfk047u-steptype  to wa_outtab-steptype.
      endif.
    endif.
*--------------------------------------------------------------------

* fill additional customer fields here!

* final modify opteration
    modify gt_outtab from wa_outtab.
  endloop.

ENDFUNCTION.
