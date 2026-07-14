FUNCTION fkk_dunn_reduction_reason_text.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_OBJ1T) TYPE  OBJ1T_KK DEFAULT 'DC'
*"     REFERENCE(I_REASON) TYPE  CHAR04
*"  EXPORTING
*"     REFERENCE(E_REASON_TEXT) TYPE  VAL_TEXT
*"  EXCEPTIONS
*"      NOT_FOUND
*"----------------------------------------------------------------------

  DATA: l_domvalue TYPE domvalue_l.


  CASE i_obj1t.

    WHEN 'DC'.
      MOVE i_reason TO l_domvalue.
      CALL FUNCTION 'DOMAIN_VALUE_GET'
        EXPORTING
          i_domname  = 'FKKDM_INT_REASON'
          i_domvalue = l_domvalue
        IMPORTING
          e_ddtext   = e_reason_text
        EXCEPTIONS
          OTHERS     = 1.

    WHEN OTHERS.

  ENDCASE.

  IF NOT sy-subrc IS INITIAL.
    CLEAR e_reason_text.
    RAISE not_found.
  ENDIF.



ENDFUNCTION.
