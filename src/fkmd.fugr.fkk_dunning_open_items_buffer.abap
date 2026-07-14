FUNCTION FKK_DUNNING_OPEN_ITEMS_BUFFER.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_X_CONVERT_CURR) TYPE  BOOLE-BOOLE DEFAULT SPACE
*"     VALUE(I_CHECK_SUBITEM) TYPE  BOOLE-BOOLE DEFAULT SPACE
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"  EXCEPTIONS
*"      NO_ENTRY_IN_TABLE
*"----------------------------------------------------------------------

  DATA t_fkkopw LIKE fkkopw OCCURS 0 WITH HEADER LINE.
  DATA i_fkkeposm LIKE fkkeposm.

* Keyfields for line item selection:
  DATA: BEGIN OF t_fkkop_key OCCURS 1,
          opbel LIKE fkkop-opbel,
          opupw LIKE fkkop-opupw,
          opupk LIKE fkkop-opupk,
          opupz LIKE fkkop-opupz,
        END OF t_fkkop_key.


  REFRESH: t_fkkop_key, gt_fkkepos, gt_fkkop.
  CLEAR: gv_fkkepos_buffered, gv_fkkop_buffered.

***** Achtung: In der Mahnhistorie werden zu Ratenplänen auch die
* Ursprungsforderungen gespeichert, damit es auch nach dem Deaktivieren
* des Ratenplans z.B. eine Verknüpfung von Sperrbelegen zu OPs gibt.
* Die Ursprungsforderungen werden damit gekennzeichnet, dass das Feld
* XMSUS gesetzt wird. Beim Druck der OPs müssen daher diese OPs
* ignoriert werden, sonst würden Raten + Ursprungsforderungen gemeinsa
* als gemahnte Posten auf dem Formular stehen.

  LOOP AT t_fkkmaze
    WHERE xmsus = space.   "17.11.99 StGr
    MOVE-CORRESPONDING t_fkkmaze TO t_fkkop_key.
    APPEND t_fkkop_key.
* Wenn ich eine Wiederholungspos. habe, immer Muster dazu lesen
    IF t_fkkop_key-opupw > 0.
      t_fkkop_key-opupw = 0.
      APPEND t_fkkop_key.
    ENDIF.
  ENDLOOP.
* Tabelle leer übergeben? -> Abbruch
  IF sy-subrc NE 0.
    RAISE no_entry_in_table.
  ENDIF.
* erstmal alle Muster und aufgelösten OPs lesen.

  IF i_x_convert_curr IS INITIAL.
*   Old selection (default):
    IF i_check_subitem = 'X'.
      SELECT * INTO CORRESPONDING FIELDS OF TABLE gt_fkkepos
      FROM  dfkkop
      FOR ALL ENTRIES IN t_fkkop_key
          WHERE  opbel       = t_fkkop_key-opbel
          AND    opupw       = t_fkkop_key-opupw
          AND    opupk       = t_fkkop_key-opupk
          AND    opupz       = t_fkkop_key-opupz.
*           Only dunned partial positions should be selected
    ELSE.
      SELECT * INTO CORRESPONDING FIELDS OF TABLE gt_fkkepos
        FROM  dfkkop
        FOR ALL ENTRIES IN t_fkkop_key
            WHERE  opbel       = t_fkkop_key-opbel
            AND    opupw       = t_fkkop_key-opupw
            AND    opupk       = t_fkkop_key-opupk.
    ENDIF.

    IF lines( gt_fkkepos ) > 0.
      gv_fkkepos_buffered = abap_true.
    ENDIF.

  ELSE.
*   Wenn die Korrespondenzen selbst nicht schon die Währungen
*   laut TFK042c umsetzten,
*   muss man alternativ zu obigem SELECT:
    IF i_check_subitem = 'X'.
      SELECT * INTO CORRESPONDING FIELDS OF TABLE gt_fkkop FROM dfkkop
         FOR ALL ENTRIES IN t_fkkop_key
         WHERE  opbel       = t_fkkop_key-opbel
         AND    opupw       = t_fkkop_key-opupw
         AND    opupk       = t_fkkop_key-opupk
         AND    opupz       = t_fkkop_key-opupz.
*          Only dunned partial positions should be selected
    ELSE.
      SELECT * INTO CORRESPONDING FIELDS OF TABLE gt_fkkop FROM dfkkop
           FOR ALL ENTRIES IN t_fkkop_key
           WHERE  opbel       = t_fkkop_key-opbel
           AND    opupw       = t_fkkop_key-opupw
           AND    opupk       = t_fkkop_key-opupk.
    ENDIF.

    IF lines( gt_fkkop ) > 0.
      gv_fkkop_buffered = abap_true.
    ENDIF.

  ENDIF.


ENDFUNCTION.
