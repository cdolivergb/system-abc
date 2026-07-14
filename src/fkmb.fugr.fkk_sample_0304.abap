FUNCTION fkk_sample_0304.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(PARA_0300) LIKE  FKKMA_0300 STRUCTURE  FKKMA_0300
*"     REFERENCE(I_FKKMAVS) LIKE  FKKMAVS STRUCTURE  FKKMAVS
*"  EXPORTING
*"     REFERENCE(E_XLMST) LIKE  FKKMAVS-XLMST
*"  TABLES
*"      IT_FKKMAVS STRUCTURE  FKKMAVS OPTIONAL
*"  CHANGING
*"     REFERENCE(C_MAHNN) LIKE  FKKMAVS-MAHNN
*"     REFERENCE(C_MSTNN) LIKE  FKKMAVS-MSTNN
*"     REFERENCE(C_MAHNS) TYPE  FKKMAVS-MAHNS OPTIONAL
*"     REFERENCE(C_DL_MANUAL) TYPE  FKKMAVS-DL_MANUAL OPTIONAL
*"----------------------------------------------------------------------

  DATA:
    l_vertg TYPE p,              "days in arrears of the item
    l_mahnn LIKE fkkmavs-mahnn,  "possible dunning level
    l_mstnn LIKE fkkmavs-mstnn,  "possible dunning level type
    l_tfk047b type tfk047b.
* In a customer specific function module there may be a difference:
*  if it_fkkmavs is requested or not it_fkkmavs is requested.

* Kommando zurueck, naechsten paar Zeilen wieder weg. Auch bei einem
* eingeschraenkt zum Mahnen geperrten Posten muessen die Verzugstage
* ganz normal geprueft werden, d.h. die naechste Mahnstufe bestimmt
* werden!
*  if not i_fkkmavs-mansp is initial.
**   Special case the dunning contains an item which has as dunning lock
**   of a special type "dunnable".
*    perform read_tfk047s using i_fkkmavs-mansp.
*    if tfk047s-xmahn = 'X'.
**     An open item which has a dunnable dunning lock does not change
**     its dunning level (and we don't care about manual dunning levels)
*      c_mahnn = i_fkkmavs-mahns.
*      c_mstnn = i_fkkmavs-mstnn.
**     We do not care about whether this dunning level is the last:
*      clear e_xlmst.
*      exit.                          " Exit from function module
*    endif.
*  endif.

* If an open item is deferred, the days of arrears are taken from
* the deferral date, otherwise from net due date
* wenn der Posten gestundet ist, werden die Verzugstage vom Stundungs-
* datum genommen, sonst vom Faelligkeitsdatum.
  CALL FUNCTION 'FKK_DUNN_GET_DAYS_IN_ARREARS'
       EXPORTING
            x_mahnv = i_fkkmavs-mahnv
            x_faedn = i_fkkmavs-faedn
            x_studn = i_fkkmavs-studt
            x_ausdt = para_0300-ausdt
       IMPORTING
            y_vertg = l_vertg
       EXCEPTIONS
            OTHERS  = 1.
  IF sy-subrc NE 0.
    MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

* If the open item is not due or it is deferred, in no way it gets
* to the dunning. (The case may happen, if a dunned item is deferred
* afterwards)
* Ist Posten noch nicht faellig oder noch gestundet, wird er auf
* keinen Fall beruecksichtigt, auch wenn er bereits gemahnt wurde.
* (Kann passieren, wenn bereits gemahnter Posten gestundet wird)
  IF l_vertg < 0.
    c_mahnn = 0.
    c_mstnn = space.
  ELSE.
    IF NOT i_fkkmavs-mahnn IS INITIAL.
*     Wenn schon eine neue Mahnstufe gesetzt worden ist,
*     wird diese genommen:
      c_mahnn = i_fkkmavs-mahnn.
      IF i_fkkmavs-mstnn IS INITIAL.
*       Neuer Mahnstufentyp fehlt noch.
*       Mahnstufentyp der neuen Mahnstufe bestimmen und als
*       neuen Mahnstufentyp im Mahnvorschlag setzen:
        PERFORM read_tfk047b USING i_fkkmavs-mahnv
                                   i_fkkmavs-mahnn
                             changing l_tfk047b.
        IF sy-subrc = 0.
          c_mstnn = l_tfk047b-mstyp.
        ENDIF.
      ENDIF.
    ELSE.
      l_mahnn = i_fkkmavs-mahns.
      l_mstnn = i_fkkmavs-mstyp.
      SELECT * FROM tfk047b into l_tfk047b
                            WHERE mahnv = i_fkkmavs-mahnv
                              AND mahns > i_fkkmavs-mahns
                            ORDER BY PRIMARY KEY.
        IF ( para_0300-xextm = '1' AND l_vertg < l_tfk047b-vertg ) OR
           ( para_0300-xextm = '2' AND l_vertg < l_tfk047b-avert ).
* If days in arrears are not reached, the dunning level will not be
* increased. Dunning run takes regular days in arrears, external
* program takes alternativ days in arrears.
* Wenn die Verzugtage aus der Tabelle nicht erreicht sind,
* wird die Mahnstufe nicht erhöht. Mahnlauf nimmt normale Verzugstage,
* externes Programm nimmt alternative Verzugstage
          EXIT.                 " Exit from SELECT / ENDSELECT
        ELSE.
*         Days in arrears are reached. -> take selected dunning level:
          l_mahnn = l_tfk047b-mahns.
          l_mstnn = l_tfk047b-mstyp.
        ENDIF.
* If dunning level is not fakultativ, take it, otherwise try also
* the next dunning level
* wenn Mahnstufe nicht fakultativ ist, diese nehmen, sonst
* noch weiter suchen
        IF l_tfk047b-xmfak IS INITIAL.
          EXIT.                    " Exit from SELECT / ENDSELECT
        ENDIF.
      ENDSELECT.
      IF sy-subrc NE 0.
*       No higher dunning level found in the last SELECT statement ->
*       Open item has reached the last dunning level, -> set flag
        e_xlmst = 'X'.
      ENDIF.

* Return dunning level and corresponding dunning level type
      c_mahnn = l_mahnn.
      c_mstnn = l_mstnn.
    ENDIF.
  ENDIF.

ENDFUNCTION.
