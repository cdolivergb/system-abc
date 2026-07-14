FUNCTION fkk_assign_dispute_case.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  TABLES
*"      C_FKKMAVS STRUCTURE  FKKMAVS
*"      C_FKKMAGRP STRUCTURE  FKKMAGRP
*"      C_DISPUTES STRUCTURE  FKK_DM_DATA
*"      C_FKKMARED STRUCTURE  FKKMARED
*"----------------------------------------------------------------------

  DATA: wa_disputes  LIKE fkk_dm_data.

  DATA: l_mgrpx          TYPE mgrpx_kk,
        l_fkkmared_betrh TYPE betrh_kk,
        l_fkkmared_betrw TYPE betrw_kk.
  DATA: l_betrh_sum TYPE betrh8_kk,        "Note  2106184
        l_betrw_sum TYPE betrw8_kk.        "Note  2106184
  DATA: l_betrw     TYPE betrw_kk,
        l_betrh     TYPE betrh_kk,
        l_waers     TYPE waers_kk,
        l_dummy_bukrs TYPE bukrs.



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
    CLEAR: l_betrh_sum, l_betrw_sum.
    LOOP AT c_fkkmavs WHERE mgrpx EQ l_mgrpx AND
                            pdunn EQ 'X'.
      ADD c_fkkmavs-betrh TO l_betrh_sum.
    ENDLOOP.
    LOOP AT c_fkkmared WHERE mgrpx EQ l_mgrpx.
      l_betrh_sum = l_betrh_sum - c_fkkmared-betrh.
    ENDLOOP.
*   Balance of dunning group already zero?
    IF l_betrh_sum LE 0.
      DELETE c_fkkmagrp WHERE mgrpx EQ l_mgrpx.
      DELETE c_fkkmavs  WHERE mgrpx EQ l_mgrpx.
      CONTINUE.
    ENDIF.


    LOOP AT c_disputes INTO wa_disputes.
*     Dispute amounts in transaction currency and local currency
*     Residual amount or new dispute case?
      IF l_betrw IS INITIAL.    "New dispute case
        l_betrw = wa_disputes-fica_disputed_am - wa_disputes-fica_totalcor_am.
      ENDIF.

      IF l_betrw LE 0.
        CLEAR: l_betrw, l_betrh.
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
      IF l_betrh_sum GE l_betrh.
*       Dispute case completely assigned
        MOVE l_betrh TO l_fkkmared_betrh.
        MOVE l_betrw TO l_fkkmared_betrw.
        l_betrh_sum = l_betrh_sum - l_betrh.
        CLEAR: l_betrh, l_betrw.
        DELETE c_disputes.
      ELSE.
*       Dunning group completely reduced
        MOVE l_betrh_sum TO l_fkkmared_betrh.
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

      IF l_betrh_sum LE 0.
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
