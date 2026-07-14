FUNCTION FKK_DUNNING_RUN_START.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  FKKMAS-LAUFD
*"     VALUE(I_LAUFI) LIKE  FKKMAS-LAUFI
*"     VALUE(I_XCOPY) LIKE  BOOLE-BOOLE DEFAULT 'X'
*"     VALUE(I_COPYD) LIKE  FKKMAS-COPYD OPTIONAL
*"     VALUE(I_COPYI) LIKE  FKKMAS-COPYI OPTIONAL
*"     VALUE(I_STRDT) LIKE  FKKMAS-STRDT OPTIONAL
*"     VALUE(I_STRZT) LIKE  FKKMAS-STRZT OPTIONAL
*"     VALUE(I_XSTRF) LIKE  FKKMAS-XSTRF DEFAULT 'X'
*"     VALUE(I_XPRINT) LIKE  BOOLE-BOOLE OPTIONAL
*"     VALUE(I_ITCPO) LIKE  ITCPO STRUCTURE  ITCPO OPTIONAL
*"     VALUE(I_XDIALOG) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"     VALUE(I_XFKJOGREETS) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"  EXPORTING
*"     VALUE(E_PROGN) LIKE  FKKDIJOB-PROGN
*"     VALUE(E_PROGID) LIKE  FKKDIJOB-PROGID
*"  EXCEPTIONS
*"      INVALID_INPUT
*"      FOREIGN_LOCK
*"      SCHEDULE_FAILURE
*"      COPY_FAILURE
*"      TEMPLATE_NOT_FOUND
*"      PARAMETERS_NOT_FOUND
*"      PARAMETERS_ALREADY_EXIST
*"      NOT_AUTHORIZED
*"----------------------------------------------------------------------
*** Corrections
*** V1.2 AOP002 08041999 SIG  PK3K000755
************************************************************************
* 191099 DMR
* Anpassung an externe Jobsteuerung: Schnittstelle, Dispatcher-Aufruf
*-----------------------------------------------------------------------
** required entries made?
*  IF ( I_LAUFD IS INITIAL OR I_LAUFI IS INITIAL )
*  OR ( NOT I_XCOPY IS INITIAL AND
*     ( I_COPYD IS INITIAL OR I_COPYI IS INITIAL ) ).
*    MESSAGE E055(00) RAISING INVALID_INPUT.
*  ENDIF.
*
** import parameters
*  IF I_XCOPY IS INITIAL.
*    CALL FUNCTION 'FKK_FPM1_PARAMETERS_IMPORT'
*         EXPORTING
*              I_LAUFD   = I_LAUFD
*              I_LAUFI   = I_LAUFI
*              I_XDIALOG = ' '
*         EXCEPTIONS
*              NOT_FOUND = 1
*              OTHERS    = 4.
*  ELSE.
*    CALL FUNCTION 'FKK_FPM1_PARAMETERS_IMPORT'
*         EXPORTING
*              I_LAUFD   = I_COPYD
*              I_LAUFI   = I_COPYI
*              I_XDIALOG = ' '
*         EXCEPTIONS
*              NOT_FOUND = 2
*              OTHERS    = 4.
*  ENDIF.
*  CASE SY-SUBRC.
*    WHEN 1.
*      MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*              WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4
*              RAISING PARAMETERS_NOT_FOUND.
*    WHEN 2.
*      MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*              WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4
*              RAISING TEMPLATE_NOT_FOUND.
*    WHEN 3.
*      MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*              WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4
*              RAISING NOT_AUTHORIZED.
*    WHEN 4.
*      MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*              WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4
*              RAISING SCHEDULE_FAILURE.
*  ENDCASE.
*
** get authority group and company code range
*  CALL FUNCTION 'FKK_FPM1_PARAMETERS_GET'
*       IMPORTING
*            E_FKKMAHNV = FKKMAHNV
*            E_ITCPO    = ITCPO
*            E_UPDATE   = P_UPDATE
*       TABLES
*            E_BUKRS    = T_BUKRS.
*
**>>> V1.2 AOP002 08041999 SIG          " PK3K000755
*  IF ITCPO-TDDEST IS INITIAL.          " replace by import-parameters
*    ITCPO = I_ITCPO.                   " PK3K000755
*  ENDIF.                               " PK3K000755
*  P_XPRINT = I_XPRINT.                 " PK3K000755
*  FKKMAS-XPRIN = I_XPRINT.             " PK3K000755
**<<<  V1.2 AOP002 08041999 SIG         " PK3K000755
*
** authority check
*  IF NOT I_XCOPY IS INITIAL.
*    CALL FUNCTION 'FKK_DUNNING_RUN_AUTHORITY'
*         EXPORTING
*              I_BEGRU        = FKKMAHNV-BEGRU
*              I_FBTCH        = '01'
*         EXCEPTIONS
*              NOT_AUTHORIZED = 1.
*    IF SY-SUBRC NE 0.
*      MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*              WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4
*              RAISING NOT_AUTHORIZED.
*    ENDIF.
*  ENDIF.
*  CALL FUNCTION 'FKK_DUNNING_RUN_AUTHORITY'
*       EXPORTING
*            I_BEGRU        = FKKMAHNV-BEGRU
*            I_FBTCH        = '21'
*       TABLES
*            T_IBUKRS       = T_BUKRS
*       EXCEPTIONS
*            NOT_AUTHORIZED = 1.
*  IF SY-SUBRC NE 0.
*    MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*            WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4
*            RAISING NOT_AUTHORIZED.
*  ENDIF.
*
** enqueue parameters
*  CALL FUNCTION 'ENQUEUE_EFKKMAHNV'
*       EXPORTING
*            LAUFD  = I_LAUFD
*            LAUFI  = I_LAUFI
*       EXCEPTIONS
*            OTHERS = 1.
*  IF SY-SUBRC NE 0.
*    MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*            WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4
*            RAISING FOREIGN_LOCK.
*  ENDIF.
*
*  IF NOT I_XCOPY IS INITIAL.
*
**   copy and save parameters
*    CALL FUNCTION 'FKK_FPM1_PARAMETERS_COPY'
*         EXPORTING
*              I_LAUFD        = I_LAUFD
*              I_LAUFI        = I_LAUFI
*              I_COPYD        = I_COPYD
*              I_COPYI        = I_COPYI
*              I_XDATE        = 'X'
*              I_XDIALOG      = SPACE
*         EXCEPTIONS
*              ALREADY_EXISTS = 1
*              OTHERS         = 2.
*    CASE SY-SUBRC.
*      WHEN 1.
*        MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*                WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4
*                RAISING PARAMETERS_ALREADY_EXIST.
*      WHEN 2.
*        MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*                WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4
*                RAISING COPY_FAILURE.
*    ENDCASE.
*
*    P_XPRINT = I_XPRINT.         "why only in case of I_XCOPY = 'X'?
*    FKKMAS-XPRIN = I_XPRINT.     "SIG AOP002 08041999
*
*    CALL FUNCTION 'FKK_FPM1_PARAMETERS_EXPORT'
*         EXCEPTIONS
*              OTHERS = 1.
*    IF SY-SUBRC NE 0.
*      MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*              WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4
*              RAISING COPY_FAILURE.
*    ENDIF.
**>>>>> 10.06.99 StGr
*    IF NOT I_ITCPO-TDDEST IS INITIAL.
*      CALL FUNCTION 'FKK_FPM1_PARAMETERS_EXPORT_PRN'
*           EXPORTING
*                I_LAUFD        = I_LAUFD
*                I_LAUFI        = I_LAUFI
*                I_ITCPO        = I_ITCPO
*                I_XPRINT       = I_XPRINT
*                I_UPDATE       = 'X'
*           EXCEPTIONS
*                UPDATE_FAILURE = 1
*                OTHERS         = 2.
*      IF SY-SUBRC <> 0.
*        MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*                WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
*      ENDIF.
*    ENDIF.
**<<<<< 10.06.99 StGr
*
*    COMMIT WORK.
*
*    CALL FUNCTION 'DEQUEUE_ALL'.       "FI-keys are locked and have to
*    CALL FUNCTION 'ENQUEUE_EFKKMAHNV'  "be released for the delete in
*         EXPORTING                     "the dispatcher SAPFKPM1
*              LAUFD  = I_LAUFD
*              LAUFI  = I_LAUFI
*         EXCEPTIONS
*              OTHERS = 1.
*    IF SY-SUBRC NE 0.
*      MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*              WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4
*              RAISING FOREIGN_LOCK.
*    ENDIF.
*
*  ENDIF.
*
** start dispatcher
*  CALL FUNCTION 'FKK_FPM1_START_DISPATCHER'
*       EXPORTING
*            I_STRDT        = I_STRDT
*            I_STRZT        = I_STRZT
*            I_XSTRF        = I_XSTRF
*            I_XDIALOG      = SPACE
*            I_XFKJOGREETS  = I_XFKJOGREETS
*       EXCEPTIONS
*            OTHERS    = 1.
*  IF SY-SUBRC NE 0.
*    MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*            WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4
*            RAISING SCHEDULE_FAILURE.
*  ELSE.
*    IMPORT E_PROGN FROM MEMORY ID '%FKJOSCHED_PROGN'.
*    IMPORT E_PROGID FROM MEMORY ID '%FKJOSCHED_PROGID'.
*  ENDIF.
*
** dequeue parameters
*  CALL FUNCTION 'DEQUEUE_ALL'.
ENDFUNCTION.
