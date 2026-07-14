FUNCTION fkk_write_dunning_exclusion.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"----------------------------------------------------------------------

  IF gt_fkkmaex[] IS NOT INITIAL.
    INSERT fkkmaex FROM TABLE gt_fkkmaex.
    CLEAR gt_fkkmaex[].
  ENDIF.

ENDFUNCTION.
