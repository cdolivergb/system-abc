FUNCTION fkk_check_ceilingamount.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_DDL_KEY) TYPE  FKKDDL_KEY
*"     REFERENCE(I_FKKMAVS) TYPE  FKKMAVS
*"  EXPORTING
*"     VALUE(E_BETRW_DUNNABLE) TYPE  BETRW_KK
*"     VALUE(E_BETRH_DUNNABLE) TYPE  BETRH_KK
*"----------------------------------------------------------------------
  STATICS: s_ddl_key     TYPE fkkddl_key,
           s_fkkddl_data TYPE fkkddl_md,
           s_collectable TYPE betrw_kk.

  DATA:   l_already_coll TYPE rwbtr_cs,
          l_collectable  TYPE betrw_kk.


  IF i_ddl_key NE s_ddl_key.
    CLEAR: s_ddl_key, s_fkkddl_data, s_collectable.
    MOVE i_ddl_key TO s_ddl_key.

    CALL FUNCTION 'FKK_DIRDEBLIMIT_READ_PAYMENTS'
      EXPORTING
        i_ddl_key           = s_ddl_key
      IMPORTING
        e_ddl_data          = s_fkkddl_data
        e_already_collected = l_already_coll
      EXCEPTIONS
        inconsistent_data   = 1
        OTHERS              = 2.

    IF sy-subrc <> 0 OR s_fkkddl_data-ddlam IS INITIAL.
      CLEAR: e_betrw_dunnable, e_betrh_dunnable.
      EXIT.
    ELSE.
      s_collectable = s_fkkddl_data-ddlam - l_already_coll.
    ENDIF.
  ENDIF.

  IF s_fkkddl_data-ddlam IS INITIAL.
    CLEAR: e_betrw_dunnable, e_betrh_dunnable.
    EXIT.
  ENDIF.

  IF i_fkkmavs-waers NE s_fkkddl_data-ddlcu.
    CALL FUNCTION 'CONVERT_TO_FOREIGN_CURRENCY'
      EXPORTING
        date             = sy-datlo
        foreign_currency = i_fkkmavs-waers
        local_amount     = s_collectable
        local_currency   = s_fkkddl_data-ddlcu
      IMPORTING
        foreign_amount   = l_collectable.
  ELSE.
    MOVE s_collectable TO l_collectable.
  ENDIF.

  IF l_collectable > 0.
    l_collectable = l_collectable - i_fkkmavs-betrw.
    IF l_collectable < 0.
      e_betrw_dunnable = ( -1 ) * l_collectable.
    ELSE.
      CLEAR e_betrw_dunnable.
    ENDIF.
  ELSE.
    e_betrw_dunnable = i_fkkmavs-betrw.
  ENDIF.

  CALL FUNCTION 'CONVERT_TO_FOREIGN_CURRENCY'
    EXPORTING
      date             = sy-datlo
      foreign_currency = i_fkkmavs-hwaer
      local_amount     = e_betrw_dunnable
      local_currency   = i_fkkmavs-waers
    IMPORTING
      foreign_amount   = e_betrh_dunnable.

  IF i_fkkmavs-waers NE s_fkkddl_data-ddlcu.
    CALL FUNCTION 'CONVERT_TO_FOREIGN_CURRENCY'
      EXPORTING
        date             = sy-datlo
        foreign_currency = s_fkkddl_data-ddlcu
        local_amount     = l_collectable
        local_currency   = i_fkkmavs-waers
      IMPORTING
        foreign_amount   = s_collectable.
  ELSE.
    MOVE l_collectable TO s_collectable.
  ENDIF.

ENDFUNCTION.
