*-------------------------------------------------------------------
***INCLUDE LFKCAI01 .
*-------------------------------------------------------------------
*&---------------------------------------------------------------------*
*&      Module  LISTE_AFTER_LOOP_TFK047B  INPUT
*&---------------------------------------------------------------------*
*       hängt eigene Benutzderdefinierte aktionen in den view ein      *
*----------------------------------------------------------------------*
MODULE AFTER_LOOP_TFK047B INPUT.
  PERFORM LISTE_AFTER_LOOP_TFK047B.
ENDMODULE.                             " LISTE_AFTER_LOOP_OWN  INPUT

*&---------------------------------------------------------------------*
*&      Module  CHG_INIT  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE CHG_INIT_PAI INPUT.
* decalaration
  DATA: TI_TFK047K LIKE TFK047K OCCURS 10 WITH HEADER LINE.

* init the display fileds
  CLEAR: V_TFK047B-CHGT1,V_TFK047B-CHGT2,V_TFK047B-CHGT3,
         FKKHD-CHTXT1, FKKHD-CHTXT2, FKKHD-CHTXT3.
  FKKHD-CHTXT1 = TEXT-001.


* check if Fees are to be calculated
  CHECK V_TFK047B-CHGID <> SPACE.

* determine the fees from
  SELECT * FROM TFK047K INTO TABLE TI_TFK047K
                        WHERE CHGID = V_TFK047B-CHGID
                        ORDER BY CHGTY.
  READ TABLE TI_TFK047K INDEX 1.
  IF SY-SUBRC = 0.
    V_TFK047B-CHGT1 = TI_TFK047K-CHGTY.
    SELECT SINGLE CHTXT FROM  TFK047HT INTO FKKHD-CHTXT1
                        WHERE SPRAS = SY-LANGU
                        AND   CHGTY = V_TFK047B-CHGT1.
  ENDIF.
  READ TABLE TI_TFK047K INDEX 2.
  IF SY-SUBRC = 0.
    V_TFK047B-CHGT2 = TI_TFK047K-CHGTY.
    SELECT SINGLE CHTXT FROM  TFK047HT INTO FKKHD-CHTXT2
                        WHERE SPRAS = SY-LANGU
                        AND   CHGTY = V_TFK047B-CHGT2.
  ENDIF.
  READ TABLE TI_TFK047K INDEX 3.
  IF SY-SUBRC = 0.
    V_TFK047B-CHGT3 = TI_TFK047K-CHGTY.
    SELECT SINGLE CHTXT FROM  TFK047HT INTO FKKHD-CHTXT3
                        WHERE SPRAS = SY-LANGU
                        AND   CHGTY = V_TFK047B-CHGT3.
  ENDIF.

ENDMODULE.                             " CHG_INIT  INPUT
*&---------------------------------------------------------------------*
*&      Module  CHECK_ENTRIES_0240  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE CHECK_ENTRIES_0240 INPUT.

  DATA H_ACTIVE LIKE RS38L-GLOBAL.

* check function module
  IF NOT V_TFK047L-ACTFB IS INITIAL.
    CALL FUNCTION 'RS_FUNCTION_ACTIVE_CHECK'
         EXPORTING
              FUNCNAME  = V_TFK047L-ACTFB
         IMPORTING
              ACTIVE    = H_ACTIVE
         EXCEPTIONS
              NOT_FOUND = 1
              OTHERS    = 2.
    IF SY-SUBRC <> 0 OR
       H_ACTIVE NE 'X'.
      MESSAGE E297(>3) WITH V_TFK047L-ACTFB V_TFK047L-ACKEY.
    ENDIF.
  ENDIF.





ENDMODULE.                             " CHECK_ENTRIES_0240  INPUT
*&---------------------------------------------------------------------*
*&      Form  SCREEN_TVS047A
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM SCREEN_TVS047A.
* disable the 'Not supported group'
  LOOP AT SCREEN.                                           "PV
    IF screen-group1 = 'NS'.
      screen-invisible = 1.
      screen-input     = 0.
      MODIFY SCREEN.
    ENDIF.
  ENDLOOP.

ENDFORM.                    " SCREEN_TVS047A
