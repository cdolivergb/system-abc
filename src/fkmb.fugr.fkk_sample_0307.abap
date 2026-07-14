FUNCTION FKK_SAMPLE_0307.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_PARA_0300) LIKE  FKKMA_0300 STRUCTURE  FKKMA_0300
*"       OPTIONAL
*"     REFERENCE(I_FKKMAGRP) TYPE  FKKMAGRP OPTIONAL
*"  EXPORTING
*"     REFERENCE(E_MAHNV) TYPE  MAHNV_KK
*"  TABLES
*"      IT_FKKMAVS STRUCTURE  FKKMAVS
*"      IT_MAHNST_TAB STRUCTURE  FKK_MAHNST OPTIONAL
*"----------------------------------------------------------------------

  read table it_fkkmavs index 1.
  e_mahnv = it_fkkmavs-mahnv.


ENDFUNCTION.
