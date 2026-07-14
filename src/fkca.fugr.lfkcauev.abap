*-------------------------------------------------------------------
***INCLUDE LFKCAUEV .
*-------------------------------------------------------------------

*&---------------------------------------------------------------------*
*&      Form  BEFORE_DELETE_TFK047B
*&---------------------------------------------------------------------*
*       Überprüft ob eine Mahnstufe gelöscht werden darf. Dies ist nur *
*       dann der Fall, wenn es sich um die letzte Mahnstufe handelt.   *
*       Das löschen ist dann ok, wenn alle verbleibenden Mahnsstufen   *
*       also die ohne Löschmarkierung aufsteigend bei 1 beginnen und   *
*       keine Lücken haben
*----------------------------------------------------------------------*
FORM BEFORE_DELETE_TFK047B.
  DATA: EXPECTED_MAHNS LIKE V_TFK047B_EXTRACT-MAHNS VALUE 1,
        WA LIKE V_TFK047B_EXTRACT.
  LOOP AT EXTRACT INTO WA.
    IF WA-MARK IS INITIAL AND WA-ACTION CN 'DYX'.
      IF WA-MAHNS = EXPECTED_MAHNS.
        EXPECTED_MAHNS = EXPECTED_MAHNS + 1.
      ELSE.
        MESSAGE E201(>9).
        EXIT.
      ENDIF.
    ENDIF.
  ENDLOOP.
ENDFORM.                               " BEFORE_DELETE_TFK047B
*&---------------------------------------------------------------------*
*&      Form  AT_NEW_TFK047B
*&---------------------------------------------------------------------*
*       Überprüft ob der aktuelle Eintrag prinzipiell an die Liste     *
*       angefügt werden kann. D.h. ob er die maximale Mahnstufe um 1   *
*       erhöht.
*----------------------------------------------------------------------*
FORM AT_NEW_TFK047B.
  DATA: EXPECTED_MAHNS LIKE V_TFK047B-MAHNS VALUE 0,
        WA LIKE V_TFK047B_TOTAL.

  PERFORM GET_MAX_MAHNS CHANGING EXPECTED_MAHNS.
  EXPECTED_MAHNS = EXPECTED_MAHNS + 1.
  IF EXPECTED_MAHNS < V_TFK047B-MAHNS.
    MESSAGE W202(>9) WITH V_TFK047B-MAHNS.
  ENDIF.
ENDFORM.                               " AT_NEW_TFK047B
*&---------------------------------------------------------------------*
*&      Form  GET_MAX_MAHNS
*&---------------------------------------------------------------------*
*       ermittelt die maximale Mahnstufe zum aktuell verwendeten       *
*       MAhnverfahren
*----------------------------------------------------------------------*
FORM GET_MAX_MAHNS CHANGING MAX_ST.
  DATA: WA LIKE V_TFK047B_TOTAL.
  LOOP AT TOTAL INTO WA.
    IF WA-MAHNV = V_TFK047B-MAHNV AND WA-ACTION CN 'DYX'.
      MAX_ST = WA-MAHNS.
    ENDIF.
  ENDLOOP.
ENDFORM.                               " GET_MAX_MAHNS
*&---------------------------------------------------------------------*
*&      Form  HAS_DELETED_ENTRYS
*&---------------------------------------------------------------------*
*       Ermittelt ob Einträge gelöscht werden können                   *
*----------------------------------------------------------------------*
*  <--  hdl       0   wenn kein gelöschte Einträge existieren          *
*                 >0  Nummer der ersten gelöschetn Mahnstufe
*----------------------------------------------------------------------*
FORM HAS_DELETED_ENTRYS CHANGING HDL_MAHNS.
  DATA: WA LIKE V_TFK047B_TOTAL.
  HDL_MAHNS = 0.
  LOOP AT TOTAL INTO WA.
    IF WA-MAHNV = V_TFK047B-MAHNV AND WA-ACTION CO 'DYX'.
      HDL_MAHNS = WA-MAHNS.
      EXIT.
    ENDIF.
  ENDLOOP.
ENDFORM.                               " HAS_DELETED_ENTRYS
*&---------------------------------------------------------------------*
*&      Form  RESTORE_DELETED_ENTRY
*&---------------------------------------------------------------------*
*       Positioniert die interne Tablle total auf die Mahnstufe des    *
*       aktuellen Mahnverfahrens und ändert das Flag auf aktuell       *
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM RESTORE_DELETED_ENTRY USING HDL_MAHNS CHANGING INIT LIKE V_TFK047B.
  DATA: WA LIKE V_TFK047B_TOTAL.
  LOOP AT TOTAL INTO WA.
    IF WA-MAHNV = V_TFK047B-MAHNV AND WA-MAHNS = HDL_MAHNS.
      CASE WA-ACTION.
        WHEN 'D'.                      "Eintrag vormals in db
          WA-ACTION = SPACE.
        WHEN 'X'.                      "Update gelöscht
          WA-ACTION = SPACE.
        WHEN 'Y'.                      "Neuer gelöscht
          WA-ACTION = 'N'.
      ENDCASE.
      MODIFY TOTAL FROM WA.
      MOVE-CORRESPONDING WA TO INIT.
      EXIT.
    ENDIF.
  ENDLOOP.
ENDFORM.                               " RESTORE_DELETED_ENTRY
*&---------------------------------------------------------------------*
*&      Form  AFTER_UPDATETEST_TFK047B
*&---------------------------------------------------------------------*
*       tested ob die Daten der Mahnstufen korrekt eingegeben worden   *
*       sind                                                           *
*----------------------------------------------------------------------*
FORM AFTER_UPDATETEST_TFK047B.
  DATA: WA     LIKE V_TFK047B_TOTAL,
        WA_OLD LIKE V_TFK047B_TOTAL.
  CLEAR WA_OLD.
  IF <STATUS>-UPD_FLAG = 'X'.
*    if v_tfk047b-vertg is initial and v_tfk047b-rhyth is initial.
*       message w205(>9).
*    endif.
    LOOP AT TOTAL INTO WA.
      IF WA-MAHNV = V_TFK047B-MAHNV AND
         WA-VERTG IS INITIAL AND WA-RHYTH IS INITIAL AND
         WA-ACTION CN 'DYX'.
         MESSAGE W205(>9).
      ENDIF.

      IF WA-MAHNV = V_TFK047B-MAHNV AND
         WA_OLD-VERTG > WA-VERTG AND
         WA-VERTG <> 0 AND
         WA-ACTION CN 'DYX'.
         MESSAGE W206(>9) WITH WA_OLD-MAHNS WA_OLD-VERTG
                               WA-MAHNS WA-VERTG.
      ENDIF.

      IF WA-MAHNV = V_TFK047B-MAHNV AND
         WA-MAHNS = V_TFK047B-MAHNS AND
         WA-ACTION CN 'DYX'.
         IF WA-CHGID IS INITIAL.
            IF NOT WA-CHGT1 IS INITIAL OR
               NOT WA-CHGT2 IS INITIAL OR
               NOT WA-CHGT3 IS INITIAL.
               MESSAGE W207(>9).
            ENDIF.
         ELSE.
            IF WA-CHGT1 IS INITIAL AND
               WA-CHGT2 IS INITIAL AND
               WA-CHGT3 IS INITIAL.
               MESSAGE W208(>9).
            ENDIF.
         ENDIF.
*         wa-chgt1 = v_tfk047b-chgt1.
*         wa-chgt2 = v_tfk047b-chgt2.
*         wa-chgt3 = v_tfk047b-chgt3.
*         modify total from wa index sy-tabix.
      ENDIF.
      IF WA-MAHNV = V_TFK047B-MAHNV AND
         WA-ACTION CN 'DYX'.
         WA_OLD = WA.
      ENDIF.

    ENDLOOP.
  ENDIF.
ENDFORM.                               " AFTER_UPDATETEST_TFK047B
*&---------------------------------------------------------------------*
*&      Form  AT_NEW_TFK047K
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM AT_NEW_TFK047K.
* declaration
  DATA: WA       LIKE V_TFK047K_TOTAL,
        WA_COUNT LIKE SY-TFILL.

* count charge types per charge schemata
  LOOP AT TOTAL INTO WA.
    IF WA-CHGID = V_TFK047K-CHGID AND WA-ACTION CN 'DYX'.
      WA_COUNT = WA_COUNT + 1.
    ENDIF.
  ENDLOOP.

* allow only three charge types per schema
  IF WA_COUNT > 2.
    MESSAGE E209(>9).
  ENDIF.


ENDFORM.                    " AT_NEW_TFK047K
