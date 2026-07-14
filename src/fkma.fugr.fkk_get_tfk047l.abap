FUNCTION fkk_get_tfk047l.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_ACKEY) LIKE  TFK047L-ACKEY
*"  EXPORTING
*"     REFERENCE(E_TFK047L) LIKE  TFK047L STRUCTURE  TFK047L
*"     REFERENCE(E_ATEXT) TYPE  ATEXT_KK
*"  EXCEPTIONS
*"      NOT_FOUND
*"      NO_FB
*"----------------------------------------------------------------------
  DATA: h_active LIKE rs38l-global.


  IF e_atext IS REQUESTED.
    READ TABLE _t_tfk047lt INDEX 1.
    IF sy-subrc <> 0.
      SELECT * FROM tfk047lt INTO TABLE _t_tfk047lt.
    ENDIF.

    READ TABLE _t_tfk047lt WITH KEY spras = sy-langu
                                    ackey = i_ackey.
    IF sy-subrc = 0.
      MOVE _t_tfk047lt-atext TO e_atext.
    ELSE.
      READ TABLE _t_tfk047lt WITH KEY spras = 'E'
                                      ackey = i_ackey.
      IF sy-subrc = 0.
        MOVE _t_tfk047lt-atext TO e_atext.
      ELSE.
        READ TABLE _t_tfk047lt WITH KEY ackey = i_ackey.
        IF sy-subrc = 0.
          MOVE _t_tfk047lt-atext TO e_atext.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.


  CHECK e_tfk047l IS REQUESTED.

  READ TABLE _t_tfk047l INDEX 1.
  IF sy-subrc <> 0.
    SELECT * FROM tfk047l INTO TABLE _t_tfk047l.
  ENDIF.

  READ TABLE _t_tfk047l WITH KEY ackey = i_ackey.
  IF sy-subrc <> 0.
    MESSAGE e236 WITH i_ackey RAISING not_found.
  ENDIF.

  IF _t_tfk047l-actfb IS INITIAL.
    MESSAGE e299 WITH i_ackey RAISING no_fb.
* 16.02.99 StGr >>>>
  ELSE.
    CALL FUNCTION 'RS_FUNCTION_ACTIVE_CHECK'
      EXPORTING
        funcname  = _t_tfk047l-actfb
      IMPORTING
        active    = h_active
      EXCEPTIONS
        not_found = 1
        OTHERS    = 2.
    IF sy-subrc <> 0 OR
       h_active NE 'X'.
      MESSAGE e297 WITH _t_tfk047l-actfb i_ackey RAISING no_fb.
    ENDIF.
* 16.02.99 StGr <<<<
  ENDIF.

  e_tfk047l = _t_tfk047l.


ENDFUNCTION.
