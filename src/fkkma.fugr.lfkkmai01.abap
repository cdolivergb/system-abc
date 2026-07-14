*----------------------------------------------------------------------*
***INCLUDE LVKKMAI01 .
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Module  OK_CODE_1000  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE ok_code_1000 INPUT.
  PERFORM ok_code_1000.
ENDMODULE.                             " OK_CODE_1000  INPUT
*&---------------------------------------------------------------------*
*&      Module  EXPORT_DATA_1260  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE export_data_1260 INPUT.
  g_addons-r_mahnv[] = gt_mahnv[].
  MOVE fkkma_dynp_1260-ausfv TO g_addons-ausfv.
  EXPORT addons FROM g_addons TO MEMORY ID 'FKKMADADDONS'.

ENDMODULE.                             " EXPORT_DATA_1270  INPUT

*&---------------------------------------------------------------------*
*&      Module  EXPORT_DATA_1270  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE export_data_1270 INPUT.

  g_addons-xprin = fkkma_dynp_1270-xprin.
  EXPORT addons FROM g_addons TO MEMORY ID 'FKKMADADDONS'.

ENDMODULE.                             " EXPORT_DATA_1270  INPUT

*&---------------------------------------------------------------------*
*&      Module  EXPORT_DATA_1280  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE export_data_1280 INPUT.

  DATA: h_applk LIKE fkkko-applk.
  DATA: h_aktyp_mahn TYPE aktyp_kk,
        h_aktyp_makt TYPE aktyp_kk.
  DATA: runkey TYPE fkk_mad_runkey.

  CALL FUNCTION 'FKK_GET_APPLICATION'
    IMPORTING
      e_applk = h_applk.

  IF h_applk = 'V' AND sy-tcode = 'VPVB'.
    h_aktyp_mahn = 'VMAH'.
    h_aktyp_makt = 'VMAK'.
  ELSE.
    h_aktyp_mahn = g_aktyp_dun_proposal_fica.
    h_aktyp_makt = g_aktyp_dun_activity_fica.
  ENDIF.

* Keine Prüfung, wenn noch keine Parameter vorhanden sind.
  IF NOT fkkma_dynp_1280-laufd IS INITIAL AND
     NOT fkkma_dynp_1280-laufi IS INITIAL.

*-gibts den Mahnvorschlagslauf dazu und ist dieser fertig
    CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
      EXPORTING
        i_aktyp  = h_aktyp_mahn
        i_laufd  = fkkma_dynp_1280-laufd
        i_laufi  = fkkma_dynp_1280-laufi
      IMPORTING
        e_runkey = runkey.

    SELECT SINGLE * FROM rfdt WHERE relid = 'KK'
                                AND srtfd = runkey.
    IF sy-subrc <> 0.
      MESSAGE i359(>3) WITH fkkma_dynp_1280-laufd fkkma_dynp_1280-laufi.
    ELSE.
*-Mahnvorschlagslauf fertig?
      DATA: status TYPE xfeld.
      CLEAR status.
      CALL FUNCTION 'FKK_AKTIV2_RUN_STATUS_READ'
        EXPORTING
          i_aktyp  = h_aktyp_mahn
          i_laufd  = fkkma_dynp_1280-laufd
          i_laufi  = fkkma_dynp_1280-laufi
        IMPORTING
          e_status = status.

      IF status = 'E'.
        MESSAGE e360(>3) WITH fkkma_dynp_1280-laufd fkkma_dynp_1280-laufi.
      ELSE.
        IF status = 'X' OR status = 'D'.
*-läuft der Vorschlag noch?
          CALL FUNCTION 'FKK_AKTIV2_RUN_STILL_RUNNING'
            EXPORTING
              i_aktyp = h_aktyp_mahn
              i_laufd = fkkma_dynp_1280-laufd
              i_laufi = fkkma_dynp_1280-laufi
            EXCEPTIONS
              no      = 1
              OTHERS  = 2.

          IF sy-subrc = 0.
            MESSAGE e361(>3) WITH fkkma_dynp_1280-laufd fkkma_dynp_1280-laufi.
          ENDIF.
        ENDIF.

*-gibts ueberhaupt Mahnergebnisse?
        SELECT SINGLE * FROM fkkmako
             WHERE laufd = fkkma_dynp_1280-laufd
               AND laufi = fkkma_dynp_1280-laufi.

        IF sy-subrc <> 0.
          MESSAGE i362(>3) WITH fkkma_dynp_1280-laufd fkkma_dynp_1280-laufi.
*-Führt zu Sperrfehler !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
*-nimmt irgendein Mahnaktivitätenlauf schon Bezug auf den
*-Vorschlagslauf?
*            CALL FUNCTION 'FKK_AKTIV2_RUN_ENQUEUE'
*                 EXPORTING
*                      I_AKTYP      = g_aktyp_dun_proposal_fica
*                      I_LAUFD      = FKKMA_DYNP_1280-LAUFD
*                      I_LAUFI      = FKKMA_DYNP_1280-LAUFI
*                 EXCEPTIONS
*                      FOREIGN_LOCK = 1
*                      OTHERS       = 2.
*
*            IF SY-SUBRC <> 0.
*              MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*               WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.

        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.

* Keep the screen values even if the dunning proposal is not valid!
  g_addons-laufd = fkkma_dynp_1280-laufd.
  g_addons-laufi = fkkma_dynp_1280-laufi.
  g_addons-xrelea = fkkma_dynp_1280-xrelea.
  EXPORT addons FROM g_addons TO MEMORY ID 'FKKMADADDONS'.


*  DATA: H_APPLK LIKE FKKKO-APPLK.
*  CALL FUNCTION 'FKK_GET_APPLICATION'
*       IMPORTING
*            E_APPLK = H_APPLK.
*
*  IF H_APPLK <> 'V'.
*
**-gibts den Mahnvorschlagslauf dazu und ist dieser fertig
*    DATA: RUNKEY TYPE FKK_MAD_RUNKEY.
*    CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
*         EXPORTING
*              I_AKTYP  = g_aktyp_dun_activity_fica
*              I_LAUFD  = FKKMA_DYNP_1280-LAUFD
*              I_LAUFI  = FKKMA_DYNP_1280-LAUFI
*         IMPORTING
*              E_RUNKEY = RUNKEY.
*
*    SELECT SINGLE * FROM RFDT WHERE RELID = 'KK'
*                                AND SRTFD = RUNKEY.
*    IF SY-SUBRC <> 0.
*     MESSAGE I359(>3) WITH FKKMA_DYNP_1280-LAUFD FKKMA_DYNP_1280-LAUFI.
*    ELSE.
**-Mahnvorschlagslauf fertig?
*      DATA: STATUS TYPE XFELD.
*      CLEAR STATUS.
*      CALL FUNCTION 'FKK_AKTIV2_RUN_STATUS_READ'
*           EXPORTING
*                I_AKTYP  = g_aktyp_dun_proposal_fica
*                I_LAUFD  = FKKMA_DYNP_1280-LAUFD
*                I_LAUFI  = FKKMA_DYNP_1280-LAUFI
*           IMPORTING
*                E_STATUS = STATUS.
*
*      IF STATUS = 'E'.
*     MESSAGE E360(>3) WITH FKKMA_DYNP_1280-LAUFD FKKMA_DYNP_1280-LAUFI.
*      ELSE.
*        IF STATUS = 'X' OR STATUS = 'D'.
**-läuft der Vorschlag noch?
*          CALL FUNCTION 'FKK_AKTIV2_RUN_STILL_RUNNING'
*               EXPORTING
*                    I_AKTYP = g_aktyp_dun_proposal_fica
*                    I_LAUFD = FKKMA_DYNP_1280-LAUFD
*                    I_LAUFI = FKKMA_DYNP_1280-LAUFI
*               EXCEPTIONS
*                    NO      = 1
*                    OTHERS  = 2.
*
*          IF SY-SUBRC = 0.
*     MESSAGE E361(>3) WITH FKKMA_DYNP_1280-LAUFD FKKMA_DYNP_1280-LAUFI.
*          ENDIF.
*        ENDIF.
*
**-gibts ueberhaupt Mahnergebnisse?
*        SELECT SINGLE * FROM FKKMAKO
*             WHERE LAUFD = FKKMA_DYNP_1280-LAUFD
*               AND LAUFI = FKKMA_DYNP_1280-LAUFI.
*
*        IF SY-SUBRC <> 0.
*     MESSAGE I362(>3) WITH FKKMA_DYNP_1280-LAUFD FKKMA_DYNP_1280-LAUFI.
**-Führt zu Sperrfehler !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
**-nimmt irgendein Mahnaktivitätenlauf schon Bezug auf den
**-Vorschlagslauf?
**            CALL FUNCTION 'FKK_AKTIV2_RUN_ENQUEUE'
**                 EXPORTING
**                      I_AKTYP      = g_aktyp_dun_proposal_fica
**                      I_LAUFD      = FKKMA_DYNP_1280-LAUFD
**                      I_LAUFI      = FKKMA_DYNP_1280-LAUFI
**                 EXCEPTIONS
**                      FOREIGN_LOCK = 1
**                      OTHERS       = 2.
**
**            IF SY-SUBRC <> 0.
**              MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
**               WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
*
*        ELSE.
*          G_ADDONS-LAUFD = FKKMA_DYNP_1280-LAUFD.
*          G_ADDONS-LAUFI = FKKMA_DYNP_1280-LAUFI.
*          EXPORT ADDONS FROM G_ADDONS TO MEMORY ID 'FKKMADADDONS'.
*        ENDIF.
*      ENDIF.
*    ENDIF.
*
*  ELSE.
**-Applikation Versicherung
**-gibts den Mahnvorschlagslauf dazu und ist dieser fertig
*    CLEAR: RUNKEY.
*    CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
*         EXPORTING
*              I_AKTYP  = 'VMAK'
*              I_LAUFD  = FKKMA_DYNP_1280-LAUFD
*              I_LAUFI  = FKKMA_DYNP_1280-LAUFI
*         IMPORTING
*              E_RUNKEY = RUNKEY.
*
*    SELECT SINGLE * FROM RFDT WHERE RELID = 'KK'
*                                AND SRTFD = RUNKEY.
*    IF SY-SUBRC <> 0.
*     MESSAGE I359(>3) WITH FKKMA_DYNP_1280-LAUFD FKKMA_DYNP_1280-LAUFI.
*    ELSE.
**-Mahnvorschlagslauf fertig?
*      CLEAR STATUS.
*      CALL FUNCTION 'FKK_AKTIV2_RUN_STATUS_READ'
*           EXPORTING
*                I_AKTYP  = 'VMAH'
*                I_LAUFD  = FKKMA_DYNP_1280-LAUFD
*                I_LAUFI  = FKKMA_DYNP_1280-LAUFI
*           IMPORTING
*                E_STATUS = STATUS.
*
**-geplant
*      IF STATUS = 'E'.
*     MESSAGE E360(>3) WITH FKKMA_DYNP_1280-LAUFD FKKMA_DYNP_1280-LAUFI.
*      ELSE.
*        IF STATUS = 'X' OR STATUS = 'D'.
**-läuft der Vorschlag noch?
*          CALL FUNCTION 'FKK_AKTIV2_RUN_STILL_RUNNING'
*               EXPORTING
*                    I_AKTYP = 'VMAH'
*                    I_LAUFD = FKKMA_DYNP_1280-LAUFD
*                    I_LAUFI = FKKMA_DYNP_1280-LAUFI
*               EXCEPTIONS
*                    NO      = 1
*                    OTHERS  = 2.
*
*          IF SY-SUBRC = 0.
*     MESSAGE E361(>3) WITH FKKMA_DYNP_1280-LAUFD FKKMA_DYNP_1280-LAUFI.
*          ENDIF.
*        ENDIF.
**-gibts ueberhaupt Mahnergebnisse?
*        SELECT SINGLE * FROM FKKMAKO
*             WHERE LAUFD = FKKMA_DYNP_1280-LAUFD
*               AND LAUFI = FKKMA_DYNP_1280-LAUFI.
*
*        IF SY-SUBRC <> 0.
*     MESSAGE I362(>3) WITH FKKMA_DYNP_1280-LAUFD FKKMA_DYNP_1280-LAUFI.
*
*
** Führt zu Sperrfehler!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
***-nimmt irgendein Mahnaktivitätenlauf schon Bezug auf den
***-Vorschlagslauf?
**            CALL FUNCTION 'FKK_AKTIV2_RUN_ENQUEUE'
**                 EXPORTING
**                      I_AKTYP      = 'VMAH'
**                      I_LAUFD      = FKKMA_DYNP_1280-LAUFD
**                      I_LAUFI      = FKKMA_DYNP_1280-LAUFI
**                 EXCEPTIONS
**                      FOREIGN_LOCK = 1
**                      OTHERS       = 2.
**
**            IF SY-SUBRC <> 0.
**              MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
**               WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
*        ELSE.
*          G_ADDONS-LAUFD = FKKMA_DYNP_1280-LAUFD.
*          G_ADDONS-LAUFI = FKKMA_DYNP_1280-LAUFI.
*          EXPORT ADDONS FROM G_ADDONS TO MEMORY ID 'FKKMADADDONS'.
*        ENDIF.
*      ENDIF.
*    ENDIF.
*  ENDIF.
ENDMODULE.                             " EXPORT_DATA_1280  INPUT
*&---------------------------------------------------------------------*
*&      Module  TABLE_mahnv_CHECK_1260  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE table_mahnv_check_1260 INPUT.
  DATA: hs_mahnv LIKE fkkr_mahnv.
  CLEAR gt_mahnv.
  IF NOT fkkma_dynp_1260-lo  IS INITIAL OR
     NOT fkkma_dynp_1260-hi IS INITIAL.
    gt_mahnv-low  = fkkma_dynp_1260-lo.
    gt_mahnv-high = fkkma_dynp_1260-hi.

    IF fkkma_dynp_1260-lo IS NOT INITIAL
      AND fkkma_dynp_1260-hi IS NOT INITIAL.
      IF fkkma_dynp_1260-lo > fkkma_dynp_1260-hi.
        MESSAGE e650(db).
      ENDIF.
    ENDIF.

    CALL FUNCTION 'SELOPTS_INPUT_ADJUST'
      CHANGING
        sign   = gt_mahnv-sign
        option = gt_mahnv-option
        low    = gt_mahnv-low
        high   = gt_mahnv-high
      EXCEPTIONS
        OTHERS = 1.
    IF sy-subrc NE 0.
      SET CURSOR FIELD 'FKKMA_DYNP_1260-LO'.                "#EC NOTEXT
    ELSE.
      hs_mahnv = gt_mahnv.
      READ TABLE gt_mahnv INDEX 1.
      IF sy-subrc = 0 AND
         gt_mahnv-sign = 'I' AND
         ( gt_mahnv-option = 'EQ' OR gt_mahnv-option = 'BT' ).
        MODIFY gt_mahnv FROM hs_mahnv INDEX 1.
      ELSE.
        READ TABLE gt_mahnv WITH KEY
             sign = hs_mahnv-sign
             option = hs_mahnv-option
             low = hs_mahnv-low
             high = hs_mahnv-high.
        IF sy-subrc <> 0.
          APPEND hs_mahnv TO gt_mahnv.
        ENDIF.
        SORT gt_mahnv DESCENDING.
      ENDIF.
    ENDIF.
  ELSE.
    READ TABLE gt_mahnv INDEX 1.
    IF gt_mahnv-sign = 'I' AND
         ( gt_mahnv-option = 'EQ' OR gt_mahnv-option = 'BT' ).
      DELETE gt_mahnv INDEX 1.
    ENDIF.
  ENDIF.

ENDMODULE.                             " TABLE_mahnv_CHECK_1260  INPUT
*&---------------------------------------------------------------------*
*&      Module  OKCODE_1260  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE okcode_1260 INPUT.


  CALL FUNCTION 'FKK_AKTIV2_OK_CODE_GET'
    IMPORTING
      e_ok_code = ok_code.

  CASE ok_code.

    WHEN 'MVMO'.
      PERFORM okcode_1260_mvmo.
    WHEN OTHERS.

  ENDCASE.

ENDMODULE.                             " OKCODE_1260  INPUT
*&---------------------------------------------------------------------*
*&      Module  EXPORT_DATA_1250  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE export_data_1250 INPUT.
  g_addons-xdpro = fkkma_dynp_1250-xdpro.
  EXPORT addons FROM g_addons TO MEMORY ID 'FKKMADADDONS'.

ENDMODULE.                 " EXPORT_DATA_1250  INPUT

*&---------------------------------------------------------------------*
*&      Module  EXPORT_DATA_1290  INPUT
*&---------------------------------------------------------------------*
MODULE export_data_1290 INPUT.

  g_addons-todat = fkkma_dynp_1290-todat.
  EXPORT addons FROM g_addons TO MEMORY ID 'FKKMADADDONS'.

ENDMODULE.                 " EXPORT_DATA_1290  INPUT
*&---------------------------------------------------------------------*
*&      Module  EXPORT_DATA_1300  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE export_data_1300 INPUT.
  g_addons-actbrftrace = fkkma_0300-actbrftrace.
  g_addons-expdays     = fkkma_0300-expdays.
  EXPORT addons FROM g_addons TO MEMORY ID 'FKKMADADDONS'.
ENDMODULE.                 " EXPORT_DATA_1300  INPUT
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_1300  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_1300 INPUT.
  CASE sy-ucomm.
    WHEN 'TRACEDISPLAY'.
      IMPORT basics TO g_basics FROM MEMORY ID 'FKKMADBASICS'.
      SUBMIT rfkkcm_brftrace_display
            WITH laufd = g_basics-runkey-laufd
            WITH laufi = g_basics-runkey-laufi
            VIA SELECTION-SCREEN
            AND RETURN.

    WHEN OTHERS.
  ENDCASE.
ENDMODULE.                 " USER_COMMAND_1300  INPUT
