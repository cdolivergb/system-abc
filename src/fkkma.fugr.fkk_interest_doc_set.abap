FUNCTION fkk_interest_doc_set.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(IT_DUNNING_INT) TYPE  FKK_DUNNING_INTEREST_T
*"----------------------------------------------------------------------

  REFRESH i_dunning_int.
  APPEND LINES OF it_dunning_int TO i_dunning_int.

ENDFUNCTION.
