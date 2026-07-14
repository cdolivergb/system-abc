*----------------------------------------------------------------------*
***INCLUDE LFKKMAF05 .
*----------------------------------------------------------------------*
FORM determine_hwaer.

  CALL FUNCTION 'FKK_DUNN_DETERMINE_HWAER'
    CHANGING
      ct_fkkmagrp = t_fkkmagrp[]
      ct_fkkmavs  = t_fkkmavs[].

ENDFORM.                    " determine_hwaer
