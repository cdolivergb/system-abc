FUNCTION FKK_GET_TFK047N.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_MGRUP) LIKE  TFK047F-MGRUP
*"  TABLES
*"      T_TFK047N STRUCTURE  TFK047N
*"----------------------------------------------------------------------

* initial load
  READ TABLE _T_TFK047N INDEX 1.
  IF SY-SUBRC <> 0.
    SELECT * FROM TFK047N INTO TABLE _T_TFK047N.
  ENDIF.

* determine grouping
  LOOP AT _T_TFK047N WHERE MGRUP = I_MGRUP.
    APPEND _T_TFK047N TO T_TFK047N.
  ENDLOOP.

** The next few coding lines have been put into FKK_CREATE_DUNNING_GROUP
** add at least the GPART
*  T_TFK047N-MANDT = SY-MANDT.
*  T_TFK047N-MGRUP = I_MGRUP.
*  T_TFK047N-FNAME = 'GPART'.
*  COLLECT T_TFK047N.
** and operative company code 17.05.99 StGr
*  T_TFK047N-MANDT = SY-MANDT.
*  T_TFK047N-MGRUP = I_MGRUP.
*  T_TFK047N-FNAME = 'OPBUK'.
*  COLLECT T_TFK047N.

* Erweiterung fuer Applikation Versicherung
* Deklaration
  data applk like fkkma_0300-applk.

  CALL FUNCTION 'FKK_GET_APPLICATION'
       IMPORTING
            E_APPLK          = APPLK
       EXCEPTIONS
            others = 0.

  if applk = 'V'.

    T_TFK047N-MANDT = SY-MANDT.
    T_TFK047N-MGRUP = I_MGRUP.
    T_TFK047N-FNAME = 'MGRUP'.
    COLLECT T_TFK047N.

    T_TFK047N-MANDT = SY-MANDT.
    T_TFK047N-MGRUP = I_MGRUP.
    T_TFK047N-FNAME = 'VKONT'.
    COLLECT T_TFK047N.

*    T_TFK047N-MANDT = SY-MANDT.
*    T_TFK047N-MGRUP = I_MGRUP.
*    T_TFK047N-FNAME = 'VTREF'.
*    COLLECT T_TFK047N.

    T_TFK047N-MANDT = SY-MANDT.
    T_TFK047N-MGRUP = I_MGRUP.
    T_TFK047N-FNAME = 'WAERS'.
    COLLECT T_TFK047N.

  endif.

ENDFUNCTION.
