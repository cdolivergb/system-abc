*-------------------------------------------------------------------
***INCLUDE LFKFMF01 .
*-------------------------------------------------------------------
*&---------------------------------------------------------------------*
*&      Form  LOG_SYMSG
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_T_FIMSG  text                                              *
*----------------------------------------------------------------------*
form log_symsg using    i_level like fimsg-msgty
               changing c_fimsg like fimsg.
  clear c_fimsg.
  c_fimsg-msgid = sy-msgid.
  c_fimsg-msgty = sy-msgty.
  c_fimsg-msgno = sy-msgno.
  c_fimsg-msgv1 = sy-msgv1.
  c_fimsg-msgv2 = sy-msgv2.
  c_fimsg-msgv3 = sy-msgv3.
  c_fimsg-msgv4 = sy-msgv4.
  c_fimsg-msgpr = i_level.
endform.                    " LOG_SYMSG

*&---------------------------------------------------------------------*
*&      Form  MESSAGE_APPEND
*&---------------------------------------------------------------------*
form message_append using msgid like sy-msgid
                          msgty like sy-msgty
                          msgno like sy-msgno
                          msgrp like fimsg-msgpr
                          msgv1
                          msgv2
                          msgv3
                          msgv4
                          msort type c
                    changing c_fimsg like fimsg.

  c_fimsg-msort = msort.
  c_fimsg-msgid = msgid.
  c_fimsg-msgty = msgty.
  c_fimsg-msgno = msgno.
  c_fimsg-msgpr = msgrp.
  write msgv1 to c_fimsg-msgv1 left-justified.
  write msgv2 to c_fimsg-msgv2 left-justified.
  write msgv3 to c_fimsg-msgv3 left-justified.
  write msgv4 to c_fimsg-msgv4 left-justified.

endform.                               " MESSAGE_APPEND

*&---------------------------------------------------------------------*
*&      Form  APPEND_FKKZR
*&---------------------------------------------------------------------*
form append_fkkzr tables   t_fkkzr structure fkkzr_item
                  using    fkkmako structure fkkmako
                           opbel like fkkzr_item-opbel.

  if not opbel is initial.
    t_fkkzr-opbel = opbel.
    t_fkkzr-opupk = 1.
    t_fkkzr-opupw = 0.
    t_fkkzr-gpart = fkkmako-gpart.
* take contract account out of the global memory of the function group
* It is written in event 360
*     t_fkkzr-vkont = g_vkont.
*     Die letzete Codingzeile ist unsauber, da vorausgesetzt wird, dass
*     der Standard-0360 verwednet wird. Mit der folgenden Version sollte
*     es gehen. Man kann nur nicht gleichzeitig vertragskonto-ueber-
*     greifend mahnen und einen eigenen 0360er haben, der den Sample
*     nicht aufruft
    if fkkmako-vkont is initial.
      t_fkkzr-vkont = g_vkont.
    else.
      t_fkkzr-vkont = fkkmako-vkont.
    endif.
    append t_fkkzr.
  endif.

endform.                    " APPEND_FKKZR
