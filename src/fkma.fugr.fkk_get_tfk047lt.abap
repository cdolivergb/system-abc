FUNCTION fkk_get_tfk047lt.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_ACKEY) LIKE  TFK047L-ACKEY
*"     REFERENCE(I_LANGU) LIKE  SY-LANGU DEFAULT SY-LANGU
*"  EXPORTING
*"     REFERENCE(E_TFK047LT) LIKE  TFK047LT STRUCTURE  TFK047LT
*"  EXCEPTIONS
*"      NOT_FOUND
*"----------------------------------------------------------------------

  READ TABLE _t_tfk047lt INDEX 1.
  IF sy-subrc <> 0.
    SELECT * FROM tfk047lt INTO TABLE _t_tfk047lt.
  ENDIF.

  READ TABLE _t_tfk047lt WITH KEY spras = i_langu ackey = i_ackey.
  IF sy-subrc <> 0.
    MESSAGE e331(>3) WITH i_ackey i_langu RAISING not_found.
  ENDIF.
  e_tfk047lt = _t_tfk047lt.

ENDFUNCTION.
