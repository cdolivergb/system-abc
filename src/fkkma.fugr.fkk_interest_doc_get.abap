FUNCTION fkk_interest_doc_get.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  EXPORTING
*"     REFERENCE(ET_DUNNING_INT) TYPE  FKK_DUNNING_INTEREST_T
*"----------------------------------------------------------------------

  APPEND LINES OF i_dunning_int TO et_dunning_int.

ENDFUNCTION.
