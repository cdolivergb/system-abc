FUNCTION FKK_SAMPLE_9011 .
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       IMPORTING
*"             REFERENCE(I_GET_TEXT) TYPE  XFELD DEFAULT ' '
*"             REFERENCE(I_DFKKCFDUNTEL) TYPE  DFKKCFDUNTEL OPTIONAL
*"       EXPORTING
*"             REFERENCE(E_MENU_TEXT) TYPE  STRING
*"----------------------------------------------------------------------

* Declaration
  DATA l_applk TYPE fkkko-applk.

* Distinguish different calls of the event
  IF i_get_text = 'X'.
*   Return the menu text
    e_menu_text = text-100.   " <leer>
  ELSE.
*   Do nothing. Give message:
    CALL FUNCTION 'FKK_GET_APPLICATION'
         IMPORTING
              e_applk = l_applk.
    MESSAGE s397(>3). " WITH l_applk '9011'.
  ENDIF.


ENDFUNCTION.
