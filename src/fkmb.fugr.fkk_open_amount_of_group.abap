FUNCTION fkk_open_amount_of_group.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(IT_DFKKOP) TYPE  FKK_T_DFKKOP
*"     REFERENCE(IV_WAERS) TYPE  WAERS
*"  EXPORTING
*"     REFERENCE(AMOUNT_OPEN) TYPE  BETRH_KK
*"     REFERENCE(AMOUNT_TOTAL) TYPE  BETRH_KK
*"----------------------------------------------------------------------
  DATA: ls_dfkkop      TYPE dfkkop,
        lv_sum_open    TYPE betrh_kk,
        lv_sum_cleared TYPE betrh_kk,
        lv_betrh       TYPE betrh_kk.


  LOOP AT it_dfkkop INTO ls_dfkkop.
    CLEAR lv_betrh.

    IF ls_dfkkop-waers EQ iv_waers.
      MOVE ls_dfkkop-betrw TO lv_betrh.
    ELSE.
      CALL FUNCTION 'CONVERT_TO_FOREIGN_CURRENCY'
        EXPORTING
          date             = sy-datlo
          foreign_currency = iv_waers
          local_amount     = ls_dfkkop-betrw
          local_currency   = ls_dfkkop-waers
        IMPORTING
          foreign_amount   = lv_betrh.
    ENDIF.

    IF ls_dfkkop-augst = '9'.
      ADD lv_betrh TO lv_sum_cleared.
    ELSE.
      ADD lv_betrh TO lv_sum_open.
*     with open payments present: simulate clearing...
      IF lv_betrh < 0.
        SUBTRACT lv_betrh FROM lv_sum_cleared.
      ENDIF.
    ENDIF.
  ENDLOOP.

* Fill amounts
  MOVE lv_sum_open TO amount_open.
  COMPUTE amount_total = lv_sum_open + lv_sum_cleared.

ENDFUNCTION.
