FUNCTION fkk_split_dunning_lines_modify.
*"----------------------------------------------------------------------
*"*"Verbuchungsfunktionsbaustein:
*"
*"*"Lokale Schnittstelle:
*"  TABLES
*"      IT_FKKMAZE STRUCTURE  FKKMAZE
*"----------------------------------------------------------------------

  MODIFY fkkmaze FROM TABLE it_fkkmaze.

ENDFUNCTION.
