*----------------------------------------------------------------------*
***INCLUDE LFKCAF01 .
*----------------------------------------------------------------------*
FORM check_xextm.
  IF v_tfk047b-xextm EQ '2'.
    MESSAGE w910(>3).
  ENDIF.
ENDFORM.                    "check_xextm

*-----------------------------------------------------------------------
*      Form  BEFORE_SAVE_V_TFK047S.
*-----------------------------------------------------------------------
FORM before_save_v_tfk047s.
  DATA: BEGIN OF ls_tfk047s_total.
      INCLUDE STRUCTURE v_tfk047s.
      INCLUDE STRUCTURE vimflagtab.
  DATA: END OF ls_tfk047s_total.

  LOOP AT total.
    MOVE total TO ls_tfk047s_total.
    "ignore deleted or empty entries
    CHECK ls_tfk047s_total-action NA 'LDYXZ'.
    CHECK ls_tfk047s_total-begru IS NOT INITIAL.
    "check authorization group
    CALL FUNCTION 'FKK_BEGRU_CHECK'
      EXPORTING
        i_bgobj       = 'CA_LOCK'
        i_begru       = ls_tfk047s_total-begru
      EXCEPTIONS
        error_message = 1.
    IF sy-subrc NE 0.
      MESSAGE ID sy-msgid TYPE 'I' NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
      vim_abort_saving = abap_true.
      EXIT.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "BEFORE_SAVE_V_TFK047S
