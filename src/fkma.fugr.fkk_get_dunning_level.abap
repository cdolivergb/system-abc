FUNCTION FKK_GET_DUNNING_LEVEL.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       IMPORTING
*"             VALUE(I_FKKOP) LIKE  FKKOP STRUCTURE  FKKOP
*"       EXPORTING
*"             VALUE(E_MAHNS) LIKE  FKKMAZE-MAHNS
*"             VALUE(E_MAHNV) LIKE  FKKOP-MAHNV
*"             VALUE(E_MSTYP) LIKE  FKKMAZE-MSTYP
*"----------------------------------------------------------------------

*Mindestens zwei Aspekte sind noch nicht beruecksichtigt:
* 1.) Ein Posten wird teilausgeglichen und dann wieder zurueckgenommen
*     Bspl. Ruecklaeufer  (hat der dann Status 9 ?)
* 2.) Was passiert, wenn ein Beleg gesplittet wird, ohne dass es zu
*     einer Zahlung kommt ?





  DATA: I_FKKMAZE LIKE FKKMAZE OCCURS 10 WITH HEADER LINE.
  DATA: LIN LIKE SY-TFILL.


  E_MAHNS = 0. "vorbelegen
  E_MAHNV = I_FKKOP-MAHNV.
  CLEAR E_MSTYP.
  CHECK I_FKKOP-AUGST = ' '.           "nur für nicht ausgeglichene OP
                                       "gibt es eine Mahnstufe
  CHECK NOT I_FKKOP-OPSTA IS INITIAL
    AND     I_FKKOP-OPSTA LE I_FKKOP-OPUPW. "#EC PORTABLE

    SELECT * FROM FKKMAZE INTO TABLE I_FKKMAZE
      WHERE GPART = I_FKKOP-GPART
       AND  OPBEL = I_FKKOP-OPBEL
       AND OPUPW = I_FKKOP-OPUPW
       AND OPUPK = I_FKKOP-OPUPK
       AND XMSTO = SPACE
       AND ( XINFO = SPACE OR
             XINFO IS NULL ).
* Nach Zahlungsstorno kann auch ein anderer Teil noch offen sein
*      and opupz = '000'.              "OP noch offen

    DESCRIBE TABLE I_FKKMAZE LINES LIN.
    IF LIN GT 0.
      SORT I_FKKMAZE BY LAUFD DESCENDING.
      READ TABLE I_FKKMAZE INDEX 1.
      E_MSTYP = I_FKKMAZE-MSTYP.
      E_MAHNV = I_FKKMAZE-MAHNV.
*Posten in Mahnung
*Mahnstufe manuell verändert?
      IF NOT I_FKKMAZE-MAHNN IS INITIAL.
        E_MAHNS = I_FKKMAZE-MAHNN.
      ELSE.
*Mahnstufe nicht manuell geändert.
        E_MAHNS = I_FKKMAZE-MAHNS.
      ENDIF.
    ENDIF.





ENDFUNCTION.
