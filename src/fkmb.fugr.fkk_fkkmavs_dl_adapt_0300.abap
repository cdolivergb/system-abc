FUNCTION FKK_FKKMAVS_DL_ADAPT_0300 .
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(PARA_0300) LIKE  FKKMA_0300 STRUCTURE  FKKMA_0300
*"  EXPORTING
*"     VALUE(E_FLAG) LIKE  BOOLE-BOOLE
*"  TABLES
*"      I_FKKMAGRP STRUCTURE  FKKMAGRP
*"      I_FKKMAVS STRUCTURE  FKKMAVS
*"      E_FIMSG STRUCTURE  FIMSG
*"----------------------------------------------------------------------

  LOOP AT i_fkkmagrp.
    LOOP AT i_fkkmavs WHERE mgrpx = i_fkkmagrp-mgrpx.
      MOVE: i_fkkmagrp-mahnn TO i_fkkmavs-mahnn,
            i_fkkmagrp-mstnn TO i_fkkmavs-mstnn.

      MODIFY i_fkkmavs.
    ENDLOOP.
  ENDLOOP.

ENDFUNCTION.
