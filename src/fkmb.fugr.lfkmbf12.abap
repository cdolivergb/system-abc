*&---------------------------------------------------------------------*
*& Include          LFKMBF12
*&---------------------------------------------------------------------*
*--------------------------------------------------------------------*
*  For Situation Handling,
*  CALL FUNCTION 'FKK_AKTIV2_EMMA_LOG_MSG' only in OP system
*--------------------------------------------------------------------*
FORM log_300 TABLES t_fimsg STRUCTURE fimsg.

  DATA: l_probclass TYPE balprobcl,
        lv_300_probclass TYPE balprobcl.

  FIELD-SYMBOLS: <lv_probclass> TYPE balprobcl.

  IF cl_fica_features=>is_sapj_active( ) IS INITIAL OR t_fimsg[] IS NOT INITIAL.
* IF cl_fkk_switch_check=>is_cloud( ) IS INITIAL OR t_fimsg[] IS NOT INITIAL.

    ASSIGN ('PARA_0300-PROBCLASS') TO <lv_probclass>.
    IF sy-subrc EQ 0.
      lv_300_probclass = <lv_probclass>.
    ENDIF.

    LOOP AT t_fimsg.

      IF t_fimsg-msgpr NA '1234'.
        t_fimsg-msgpr = '4'.
      ENDIF.

      MOVE: t_fimsg-msgpr TO l_probclass.
      CALL FUNCTION 'FKK_AKTIV2_EMMA_LOG_MSG'
        EXPORTING
          i_msgty                  = t_fimsg-msgty
          i_msgid                  = t_fimsg-msgid
          i_msgno                  = t_fimsg-msgno
          i_msgv1                  = t_fimsg-msgv1
          i_msgv2                  = t_fimsg-msgv2
          i_msgv3                  = t_fimsg-msgv3
          i_msgv4                  = t_fimsg-msgv4
          i_probclass_this_message = l_probclass
          i_ma_desired_probclass   = lv_300_probclass
          i_emma_priority          = '1'.

    ENDLOOP.
    CLEAR t_fimsg.
    REFRESH t_fimsg[].
  ENDIF.

ENDFORM.                                                    " LOG_300
*--------------------------------------------------------------------*
*  For Situation Handling,
*  CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG' for cloud
*--------------------------------------------------------------------*
FORM log_cloud TABLES t_fimsg STRUCTURE fimsg.

  DATA: l_probclass TYPE balprobcl.

  IF cl_fica_features=>is_sapj_active( ) IS NOT INITIAL.
* IF cl_fkk_switch_check=>is_cloud( ) IS NOT INITIAL.
    LOOP AT t_fimsg.

      IF t_fimsg-msgpr NA '1234'.
        t_fimsg-msgpr = '4'.
      ENDIF.

      MOVE: t_fimsg-msgpr TO l_probclass.
      CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
        EXPORTING
          i_msgty                  = t_fimsg-msgty
          i_msgid                  = t_fimsg-msgid
          i_msgno                  = t_fimsg-msgno
          i_msgv1                  = t_fimsg-msgv1
          i_msgv2                  = t_fimsg-msgv2
          i_msgv3                  = t_fimsg-msgv3
          i_msgv4                  = t_fimsg-msgv4
          i_probclass_this_message = l_probclass.
    ENDLOOP.
    CLEAR t_fimsg.
    REFRESH t_fimsg[].
  ENDIF.

ENDFORM.
