FUNCTION FKK_SAMPLE_9010.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_RFCDEST) TYPE  RFCDEST OPTIONAL
*"     REFERENCE(I_CODU) TYPE  XFELD OPTIONAL
*"  TABLES
*"      RT_DFKKCFDUNTEL STRUCTURE  DFKKCFDUNTEL
*"  EXCEPTIONS
*"      TRANSFER_FAILED
*"----------------------------------------------------------------------

* IF ...
*   MESSAGE ... RAISING TRANSFER_FAILED.
* ENDIF.

* Simulate transfer: Do nothing
  clear sy-subrc.

ENDFUNCTION.
