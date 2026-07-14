FUNCTION fkk_assign_dispute_cleared.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  TABLES
*"      C_FKKMAVS STRUCTURE  FKKMAVS
*"      C_FKKMAGRP STRUCTURE  FKKMAGRP
*"      C_DISPUTES STRUCTURE  FKK_DM_DATA
*"      I_DOCUMENTS STRUCTURE  FKK_DM_DOCS
*"      C_FKKMARED STRUCTURE  FKKMARED
*"----------------------------------------------------------------------

  DATA: wa_disputes  LIKE fkk_dm_data,
        wa_documents LIKE fkk_dm_docs.

  DATA: l_mgrpx          TYPE mgrpx_kk,
        l_fkkmared_betrh TYPE betrh_kk,
        l_fkkmared_betrw TYPE betrw_kk.
  DATA: l_betrh_sum      TYPE betrh8_kk,   "Note  2106184
        l_betrw_sum      TYPE betrw8_kk.   "Note  2106184
  DATA: l_betrw          TYPE betrw_kk,
        l_betrw_disp     TYPE betrw_kk,
        l_betrh          TYPE betrh_kk,
        l_waers          TYPE waers_kk,
        l_dummy_bukrs    TYPE bukrs,
        l_waers_save     TYPE waers_kk,
        l_waers_not_unique   TYPE boole-boole.

  DATA: lt_opbel LIKE TABLE OF fkkr_opbel.
  DATA: wa_opbel LIKE fkkr_opbel.
  DATA: lt_fkkop LIKE TABLE OF fkkop.
  DATA: wa_fkkop LIKE fkkop.


  DO.
*   Process dunning group with oldest invoice.
    SORT c_fkkmavs BY faedn ASCENDING betrh DESCENDING.
    LOOP AT c_fkkmavs WHERE betrh > 0.
      l_mgrpx = c_fkkmavs-mgrpx.
      EXIT.
    ENDLOOP.
*   No more dunning groups
    IF NOT sy-subrc IS INITIAL.
      EXIT.
    ENDIF.

*   Balance of dunning group
    CLEAR: l_betrh_sum,
           l_betrw_sum,
           l_waers_save,
           l_waers_not_unique.

    LOOP AT c_fkkmavs WHERE mgrpx EQ l_mgrpx AND
                            pdunn EQ 'X'.
      ADD c_fkkmavs-betrh TO l_betrh_sum.
      ADD c_fkkmavs-betrw TO l_betrw_sum.
*     Currency unique?
      IF l_waers_save IS INITIAL.
        MOVE c_fkkmavs-waers TO l_waers_save.
      ELSE.
        IF l_waers_save <> c_fkkmavs-waers.
          MOVE 'X' TO l_waers_not_unique.
        ENDIF.
      ENDIF.
    ENDLOOP.
    LOOP AT c_fkkmared WHERE mgrpx EQ l_mgrpx.
      l_betrh_sum = l_betrh_sum - c_fkkmared-betrh.
      l_betrw_sum = l_betrw_sum - c_fkkmared-betrw.
*     Currency unique?
      IF l_waers_save IS INITIAL.
        MOVE c_fkkmared-waers TO l_waers_save.
      ELSE.
        IF l_waers_save <> c_fkkmared-waers.
          MOVE 'X' TO l_waers_not_unique.
        ENDIF.
      ENDIF.
    ENDLOOP.

*   Balance of dunning group already zero?
    IF l_betrh_sum LE 0.
      DELETE c_fkkmagrp WHERE mgrpx EQ l_mgrpx.
      DELETE c_fkkmavs  WHERE mgrpx EQ l_mgrpx.
      CONTINUE.
    ENDIF.

*   Transaction currency is unique if also all cases have this currency
    IF l_waers_not_unique IS INITIAL.
      LOOP AT c_disputes.
        IF l_waers_save <> c_disputes-fin_dispute_curr.
          MOVE 'X' TO l_waers_not_unique.
          CLEAR l_betrw_sum.
          EXIT.
        ENDIF.
      ENDLOOP.
    ENDIF.


    LOOP AT c_disputes INTO wa_disputes.
*     Dispute amounts in transaction currency and local currency
*     Residual amount or new dispute case?
      IF l_betrw IS INITIAL.    "New dispute case
        CLEAR: lt_opbel, lt_fkkop, wa_opbel, wa_fkkop.

        LOOP AT i_documents WHERE guid EQ wa_disputes-case_guid.
          MOVE: i_documents-opbel TO wa_opbel-low,
                'I'               TO wa_opbel-sign,
                'EQ'              TO wa_opbel-option.
          APPEND wa_opbel TO lt_opbel.
        ENDLOOP.
        CALL FUNCTION 'FKK_CLEARED_ITEMS_SELECT'
          TABLES
            t_fkkop_ag = lt_fkkop
            t_opbel    = lt_opbel.
*       BETRW = sum of all cleared (sub-)items
        LOOP AT lt_fkkop INTO wa_fkkop.
          ADD wa_fkkop-betrw TO l_betrw.
        ENDLOOP.
        IF l_betrw IS INITIAL.
*         No cleared amounts -> next dispute case
          DELETE c_disputes.
          CONTINUE.
        ENDIF.
      ENDIF.

*     Calculate disputed amount
      l_betrw_disp = wa_disputes-fica_disputed_am - wa_disputes-fica_totalcor_am.
*     Subtract already calculated dunning reductions
      LOOP AT c_fkkmared WHERE obj1r EQ wa_disputes-case_guid.
        l_betrw_disp = l_betrw_disp - c_fkkmared-betrw.
      ENDLOOP.
*     Maximum reduction amount is l_betrw_disp
      IF l_betrw_disp < l_betrw.
        MOVE l_betrw_disp TO l_betrw.
      ENDIF.
      IF l_betrw LE 0.
*       Dispute case completely reduced -> next dispute case
        CLEAR: l_betrh, l_betrw.
        DELETE c_disputes.
        CONTINUE.
      ENDIF.


      READ TABLE c_fkkmagrp INDEX l_mgrpx.

      IF NOT c_fkkmagrp-hwaer IS INITIAL.
        MOVE c_fkkmagrp-hwaer TO l_waers.
      ELSE.
        MOVE c_fkkmavs-hwaer TO l_waers.
      ENDIF.
      IF l_waers NE wa_disputes-fin_dispute_curr.
        CALL FUNCTION 'CONVERT_TO_FOREIGN_CURRENCY'
          EXPORTING
            date             = sy-datlo
            foreign_currency = l_waers
            local_amount     = l_betrw
            local_currency   = wa_disputes-fin_dispute_curr
          IMPORTING
            foreign_amount   = l_betrh.
      ELSE.
        l_betrh = l_betrw.
      ENDIF.


*     Reduction amount
      IF (       l_waers_not_unique IS INITIAL   AND l_betrw_sum GE l_betrw ) OR
         ( ( NOT l_waers_not_unique IS INITIAL ) AND l_betrh_sum GE l_betrh ).
*       Dispute case completely assigned
        MOVE l_betrh TO l_fkkmared_betrh.
        MOVE l_betrw TO l_fkkmared_betrw.
        l_betrh_sum = l_betrh_sum - l_betrh.
        IF l_waers_not_unique IS INITIAL.
          l_betrw_sum = l_betrw_sum - l_betrw.
        ENDIF.
        CLEAR: l_betrh, l_betrw.
        DELETE c_disputes.
      ELSE.
*       Dunning group completely reduced
        MOVE l_betrh_sum TO l_fkkmared_betrh.
        IF NOT l_waers_not_unique IS INITIAL.
*         Calculate l_betrw_sum
          IF l_waers NE wa_disputes-fin_dispute_curr.
            CALL FUNCTION 'CONVERT_TO_FOREIGN_CURRENCY'
              EXPORTING
                date             = sy-datlo
                foreign_currency = wa_disputes-fin_dispute_curr
                local_amount     = l_betrh_sum
                local_currency   = l_waers
              IMPORTING
                foreign_amount   = l_betrw_sum.
          ELSE.
            l_betrw_sum = l_betrh_sum.
          ENDIF.
        ENDIF.
        MOVE l_betrw_sum TO l_fkkmared_betrw.
        l_betrh = l_betrh - l_betrh_sum.
        l_betrw = l_betrw - l_betrw_sum.
        CLEAR l_betrh_sum.
        CLEAR l_betrw_sum.
      ENDIF.

      PERFORM fill_dunning_reductions TABLES c_fkkmared
                                      USING  wa_disputes
                                             l_fkkmared_betrh
                                             l_fkkmared_betrw
                                             l_waers
                                             wa_disputes-fin_dispute_curr
                                             l_mgrpx.

      IF ( l_betrw_sum LE 0 AND     l_waers_not_unique IS INITIAL ) OR
         ( l_betrh_sum LE 0 AND NOT l_waers_not_unique IS INITIAL ).
        DELETE c_fkkmagrp WHERE mgrpx EQ l_mgrpx.
        DELETE c_fkkmavs  WHERE mgrpx EQ l_mgrpx.
*       Continue with DO ... ENDDO if group balance is zero
        EXIT.
      ENDIF.
    ENDLOOP.

    IF c_disputes[] IS INITIAL.
      EXIT.
    ENDIF.
  ENDDO.



ENDFUNCTION.
