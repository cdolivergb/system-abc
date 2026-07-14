*-------------------------------------------------------------------
***INCLUDE FKMA2FD0 .
*-------------------------------------------------------------------
*&---------------------------------------------------------------------*
*&      Form  DISPATCH
*&---------------------------------------------------------------------*
*       text                                                           *
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM DISPATCH.
* determin object and variant for parallel processes
*  data: xdebug like boole-boole value ' '.
  CALL FUNCTION 'FKK_DI_INTERVAL_OBJECT_GET'
       EXPORTING
            I_VARIG   = FKKMA_PARA-VARIG
            I_VARIV   = FKKMA_PARA-VARIV
       IMPORTING
            E_OBJECT  = H_OBJECT
            E_VARIANT = H_VARIANT
       TABLES
            T_GPART   = T_GPART
            T_VKONT   = T_VKONT.
  CONCATENATE FKKMAHNV-LAUFD FKKMAHNV-LAUFI INTO H_PROGID.
  IF  PARUPDAT = SPACE.
    CONCATENATE 'VKK_FPM1_DUPRINT_T ' H_PROGID INTO H_JOBNAME.
    AKT-JTYPE = 'D3'.
  ELSE.
    CONCATENATE 'VKK_FPM1_DUPRINT_ ' H_PROGID INTO H_JOBNAME.
    AKT-JTYPE = 'D4'.
  ENDIF.
* start dispatcher
  CALL FUNCTION 'FKK_DI_RUN_DISPATCHER'
       EXPORTING
            I_OBJECT          = H_OBJECT
            I_VARIANT         = H_VARIANT
            I_PROGID          = H_PROGID
            I_JOBNAME         = H_JOBNAME
            I_PROGN           = C_PROGN            "RFKKMA03
            I_JTYPE           = AKT-JTYPE
            I_FUNCT           = C_FUNCT    "FKK_FPM1_EXECUTE_DUNNING_PRI
            I_XDEBUG          = PARDEBUG
       TABLES
            T_JOBN            = T_JOBN
       EXCEPTIONS
            CANT_CLOSE_JOB    = 1
            CANT_COPY_TABLE   = 2
            CANT_CREATE_JOB   = 3
            CANT_RELEASE_JOB  = 4
            INVALID_INPUT     = 5
            JOB_STEP_ERROR    = 6
            VARIANT_NOT_FOUND = 7
            OTHERS            = 8.
  CASE SY-SUBRC.
    WHEN 2.
      MESSAGE ID SY-MSGID TYPE 'S' NUMBER SY-MSGNO
              WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
    WHEN 4.
      MESSAGE S339(F0).
      STOP.
    WHEN 6.
      MESSAGE ID SY-MSGID TYPE 'S' NUMBER SY-MSGNO
              WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
      MESSAGE S308(F4) WITH SY-REPID 'FKK_DI_RUN_DISPATCHER'.
      STOP.
  ENDCASE.

ENDFORM.                               " DISPATCH
