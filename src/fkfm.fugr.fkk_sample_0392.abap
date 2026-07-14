FUNCTION fkk_sample_0392.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  TABLES
*"      GT_OUTTAB STRUCTURE  FKKMAZE_STRUC
*"----------------------------------------------------------------------

  DATA: wa_outtab like line of gt_outtab.

*  LOOP AT gt_outtab INTO wa_outtab.
**fill additional customer fields here!
*
**final modify operation
*    MODIFY gt_outtab FROM wa_outtab.
*  ENDLOOP.


ENDFUNCTION.
