FUNCTION fkk_dunning_stat_entry_get.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  EXPORTING
*"     REFERENCE(ET_MAHN_STAT) TYPE  FKK_MAHN_STAT_T
*"----------------------------------------------------------------------
  DATA: l_mahn_stat LIKE LINE OF mahn_stat.
  DATA: l_mahn_stat_e TYPE fkk_mahn_stat.

  LOOP AT mahn_stat INTO l_mahn_stat.
    MOVE-CORRESPONDING l_mahn_stat TO l_mahn_stat_e.
    APPEND l_mahn_stat_e TO et_mahn_stat.
  ENDLOOP.
ENDFUNCTION.
