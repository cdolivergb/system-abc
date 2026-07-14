FUNCTION fkk_get_dunning_history_buffer.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  EXPORTING
*"     REFERENCE(E_MAKO_BUFFER) TYPE REF TO  FKKMAKO_T
*"----------------------------------------------------------------------

  e_mako_buffer =  REF #( t_mako_buff ).
ENDFUNCTION.
