FUNCTION fkk_sample_0314.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(IT_FKKMAVS) TYPE  FKKMAVS_T
*"  EXPORTING
*"     REFERENCE(E_STEP_PREVIOUS) TYPE  STEP_CM_KK
*"     REFERENCE(E_ITEMGRP_PREVIOUS) TYPE  ITEMGRP_CM_KK
*"     REFERENCE(E_GRPFIELD_PREVIOUS) TYPE  GRPFIELD_CM_KK
*"     REFERENCE(E_NEXDT_PREVIOUS) TYPE  NEXDT_CM_KK
*"  CHANGING
*"     REFERENCE(CT_FKKMAKO_PREVIOUS) TYPE  FKKMAKO_T
*"     REFERENCE(CT_FKKMAZE_PREVIOUS) TYPE  FKKMAZE_T
*"----------------------------------------------------------------------
  DATA: wa_fkkmako TYPE fkkmako,
        wa_fkkmaze TYPE fkkmaze.

*    >>note  1554276
    DATA: wa_fkkmavs          LIKE LINE OF it_fkkmavs,
          lt_fkkmako_previous LIKE ct_fkkmako_previous,
          lt_fkkmaze_previous LIKE ct_fkkmaze_previous,
          l_lines             TYPE i,
          l_last_grp          TYPE fkkmavs-grpfield_last,
          l_flag              TYPE c.

* Coding was moved from form fill_step_last by the note 1915553
  DESCRIBE TABLE ct_fkkmako_previous LINES l_lines.
  IF l_lines IS INITIAL.
*   Items not yet dunned
    EXIT.
  ELSE.
    READ TABLE ct_fkkmako_previous INTO wa_fkkmako INDEX 1.
    IF l_lines EQ 1 AND wa_fkkmako-xmsto IS INITIAL. "All items in the last dunning notice
      MOVE: wa_fkkmako-step     TO e_step_previous,
            wa_fkkmako-itemgrp  TO e_itemgrp_previous,
            wa_fkkmako-grpfield TO e_grpfield_previous,
            wa_fkkmako-nexdt    TO e_nexdt_previous.
      EXIT.
    ENDIF.
  ENDIF.

    READ TABLE it_fkkmavs INDEX 1 INTO wa_fkkmavs.
    l_last_grp = wa_fkkmavs-grpfield_last.
    LOOP AT it_fkkmavs INTO wa_fkkmavs WHERE grpfield <> l_last_grp.
      l_flag = 'X'.
      EXIT.
    ENDLOOP.
*    if there is no group change we can get the latest step by dunning date
    IF l_flag IS INITIAL.
      SORT ct_fkkmako_previous BY ausdt DESCENDING.
      LOOP AT ct_fkkmako_previous INTO wa_fkkmako WHERE xinfo EQ space
                                       AND xmsto IS INITIAL.   "Note 1935390
        MOVE: wa_fkkmako-step     TO e_step_previous,
              wa_fkkmako-itemgrp  TO e_itemgrp_previous,
              wa_fkkmako-grpfield TO e_grpfield_previous,
              wa_fkkmako-nexdt    TO e_nexdt_previous.
        EXIT.
      ENDLOOP.
    ELSE.
*      if there is any change and there is just one row we can try to find
*      the latest change for the current document
      l_lines = lines( it_fkkmavs ).
      IF l_lines = 1.

*      note>>1569162
        LOOP AT ct_fkkmaze_previous INTO wa_fkkmaze WHERE opbel = wa_fkkmavs-opbel.
          READ TABLE ct_fkkmako_previous
              WITH KEY laufd = wa_fkkmaze-laufd
                       laufi = wa_fkkmaze-laufi
                       gpart = wa_fkkmaze-gpart
                       mazae = wa_fkkmaze-mazae
              INTO wa_fkkmako.

           APPEND wa_fkkmako TO lt_fkkmako_previous.
        ENDLOOP.
*      note>>1569162

        SORT lt_fkkmako_previous BY ausdt DESCENDING.
        LOOP AT lt_fkkmako_previous INTO wa_fkkmako WHERE xinfo EQ space
                                     AND xmsto IS INITIAL.   "Note 1935390
          MOVE: wa_fkkmako-step     TO e_step_previous,
                wa_fkkmako-itemgrp  TO e_itemgrp_previous,
                wa_fkkmako-grpfield TO e_grpfield_previous,
                wa_fkkmako-nexdt    TO e_nexdt_previous.
          EXIT.
        ENDLOOP.

        ct_fkkmako_previous = lt_fkkmako_previous.  "note-1569162
      ELSE.
*        if there are more documents in it we just get the latest change
*        becauese we can not decide which one is the right one
        SORT ct_fkkmako_previous BY ausdt DESCENDING.
        LOOP AT ct_fkkmako_previous INTO wa_fkkmako WHERE xinfo EQ space
                                      AND xmsto IS INITIAL.   "Note 1935390
          MOVE: wa_fkkmako-step     TO e_step_previous,
                wa_fkkmako-itemgrp  TO e_itemgrp_previous,
                wa_fkkmako-grpfield TO e_grpfield_previous,
                wa_fkkmako-nexdt    TO e_nexdt_previous.
          EXIT.
        ENDLOOP.
      ENDIF.
    ENDIF.
*    >>note  1554276

*   >>note 1569162
    DELETE ct_fkkmako_previous FROM 2.

    SORT ct_fkkmaze_previous BY laufd laufi gpart mazae.
    READ TABLE ct_fkkmaze_previous
              WITH KEY laufd = wa_fkkmako-laufd
                       laufi = wa_fkkmako-laufi
                       gpart = wa_fkkmako-gpart
                       mazae = wa_fkkmako-mazae
              TRANSPORTING NO FIELDS.
    l_lines = sy-tabix.
    LOOP AT ct_fkkmaze_previous INTO wa_fkkmaze
      FROM l_lines
      WHERE laufd = wa_fkkmako-laufd AND
            laufi = wa_fkkmako-laufi AND
            gpart = wa_fkkmako-gpart AND
            mazae = wa_fkkmako-mazae.
      APPEND wa_fkkmaze TO lt_fkkmaze_previous.
    ENDLOOP.
    ct_fkkmaze_previous = lt_fkkmaze_previous.
*   >>note 1569162

ENDFUNCTION.
