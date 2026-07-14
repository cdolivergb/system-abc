FUNCTION FKK_SAMPLE_0302.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(PARA_0300) LIKE  FKKMA_0300 STRUCTURE  FKKMA_0300
*"  EXPORTING
*"     VALUE(E_FLAG) LIKE  BOOLE-BOOLE
*"  TABLES
*"      C_FKKMAVS STRUCTURE  FKKMAVS
*"      C_FKKMAGRP STRUCTURE  FKKMAGRP
*"      C_FKKMARED STRUCTURE  FKKMARED OPTIONAL
*"      E_FIMSG STRUCTURE  FIMSG
*"      T_FKKMAZE STRUCTURE  FKKMAZE OPTIONAL
*"----------------------------------------------------------------------

* Mahndatum merken
  AKT_MAHND = PARA_0300-AUSDT.
  GL_PARA_0300 = PARA_0300.
  REFRESH T_FIMSG.
* Päckchenweise werden die mahnbaren Posten ermittelt und
* in der Tabelle MV_FKKMAVS abgelegt.
  PERFORM POSTEN_VERARBEITEN TABLES C_FKKMAVS
                                    C_FKKMAGRP
                                    C_FKKMARED
                                    MV_FKKMAVS.

  C_FKKMAVS[] = MV_FKKMAVS[].
  E_FIMSG[] = T_FIMSG[].

ENDFUNCTION.
