FUNCTION FKK_DROP_GROUP_BY_DL_0300.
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


* Ausführungsvariante 'Mahnstufe'
  CHECK NOT para_0300-ausfv IS INITIAL.

  LOOP AT i_fkkmagrp WHERE mahnn NE para_0300-ausfv.
    DELETE i_fkkmavs WHERE mgrpx EQ i_fkkmagrp-mgrpx.
    DELETE i_fkkmagrp.
  ENDLOOP.


ENDFUNCTION.
