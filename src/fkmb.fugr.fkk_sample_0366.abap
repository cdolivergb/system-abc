FUNCTION FKK_SAMPLE_0366.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_BASICS) TYPE  FKK_MAD_BASICS OPTIONAL
*"     REFERENCE(I_ADDONS_MAHN) TYPE  FKK_MAD_MAHN OPTIONAL
*"  EXPORTING
*"     REFERENCE(E_IGNORE_PAYORDER_ITEMS) TYPE  XFELD
*"     REFERENCE(E_SEL_PRENOTIFICATIONS) TYPE  XFELD
*"----------------------------------------------------------------------

* Standard logic: Dunning proposal run should not include
* items which are included in a payment order
  e_ignore_payorder_items = 'X'.

* Standard logic: Dunning proposal run should not include
* prenotification items
  CLEAR e_sel_prenotifications.                           "Note 1928924

ENDFUNCTION.
