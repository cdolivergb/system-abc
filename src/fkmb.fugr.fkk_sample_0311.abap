FUNCTION fkk_sample_0311.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(PARA_0300) TYPE  FKKMA_0300
*"     VALUE(I_FAEDN_LOW) TYPE  FAEDN_KK OPTIONAL
*"     VALUE(I_FAEDN_HIGH) TYPE  FAEDN_KK OPTIONAL
*"  EXPORTING
*"     VALUE(E_FLAG) LIKE  BOOLE-BOOLE
*"  TABLES
*"      T_FKKOP STRUCTURE  FKKOP
*"      T_FKKVKP STRUCTURE  FKKVKP
*"      T_FIMSG STRUCTURE  FIMSG
*"  EXCEPTIONS
*"      INTERNAL_ERROR
*"----------------------------------------------------------------------

  IF 1 = 2.
    RAISE internal_error.
  ENDIF.

ENDFUNCTION.
