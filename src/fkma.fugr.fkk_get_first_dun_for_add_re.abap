FUNCTION fkk_get_first_dun_for_add_re.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FKKOP) LIKE  FKKOP STRUCTURE  FKKOP
*"  EXPORTING
*"     REFERENCE(E_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"  EXCEPTIONS
*"      NO_SETDL_ITEM
*"      DUNNING_NOTICE_NOT_FOUND
*"----------------------------------------------------------------------
  DATA: l_setdl TYPE setdl_kk.
  DATA: ls_fkkvkp TYPE fkkvkp.

  CALL FUNCTION 'FKK_ACCOUNT_READ'
    EXPORTING
      I_VKONT                             = i_fkkop-vkont
      I_GPART                             = i_fkkop-gpart
    IMPORTING
      E_FKKVKP                            = ls_fkkvkp
    EXCEPTIONS
      NOT_FOUND                           = 1
      FOREIGN_LOCK                        = 2
      NOT_VALID                           = 3
      OTHERS                              = 4.
  IF SY-SUBRC <> 0.
* Implement suitable error handling here
  ENDIF.

  CALL FUNCTION 'FKK_GET_ADD_REC_PROPERTIES'
    EXPORTING
      i_applk                  = i_fkkop-applk
      i_opbuk                  = ls_fkkvkp-opbuk
      i_hvorg                  = i_fkkop-hvorg
      i_tvorg                  = i_fkkop-tvorg
    IMPORTING
      e_setdl                  = l_setdl
    EXCEPTIONS
      transaction_not_found    = 1
      add_rec_rule_not_defined = 2
      OTHERS                   = 3.

  IF NOT ( sy-subrc IS INITIAL AND NOT l_setdl IS INITIAL ).
    RAISE no_setdl_item.
  ELSE.
    READ TABLE gt_fkkmako WITH KEY mg1bl = i_fkkop-opbel.
    IF NOT sy-subrc IS INITIAL.
      READ TABLE gt_fkkmako WITH KEY mibel = i_fkkop-opbel.
      IF NOT sy-subrc IS INITIAL.
        READ TABLE gt_fkkmako WITH KEY mg2bl = i_fkkop-opbel.
        IF NOT sy-subrc IS INITIAL.
          READ TABLE gt_fkkmako WITH KEY mg3bl = i_fkkop-opbel.
        ENDIF.
      ENDIF.
    ENDIF.

    IF sy-subrc IS INITIAL.
      MOVE gt_fkkmako TO e_fkkmako.
    ELSE.
      RAISE dunning_notice_not_found.
    ENDIF.
  ENDIF.


ENDFUNCTION.
