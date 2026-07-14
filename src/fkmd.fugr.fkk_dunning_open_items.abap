FUNCTION fkk_dunning_open_items.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     VALUE(I_X_CONVERT_CURR) TYPE  BOOLE-BOOLE DEFAULT SPACE
*"     VALUE(I_CHECK_SUBITEM) TYPE  BOOLE-BOOLE DEFAULT SPACE
*"     VALUE(I_NO_AGGREGATE) TYPE  BOOLE-BOOLE DEFAULT SPACE
*"     VALUE(I_NOTDUNNED_SUBITEMS) TYPE  BOOLE-BOOLE DEFAULT SPACE
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"      T_FKKEPOS STRUCTURE  FKKEPOS
*"      T_FKKVKP1 STRUCTURE  FKKVKP1
*"  EXCEPTIONS
*"      NO_ENTRY_IN_TABLE
*"----------------------------------------------------------------------

  DATA t_fkkopw LIKE fkkopw OCCURS 0 WITH HEADER LINE.

* Keyfields for line item selection:
  DATA: BEGIN OF t_fkkop_key OCCURS 1,
          opbel LIKE fkkop-opbel,
          opupw LIKE fkkop-opupw,
          opupk LIKE fkkop-opupk,
          opupz LIKE fkkop-opupz,
        END OF t_fkkop_key.

  DATA: l_deadt TYPE deadt_kk,
        l_opbel TYPE opbel_kk.
  TYPES: BEGIN OF type_opbel_t,
           opbel LIKE fkkop-opbel,
         END OF type_opbel_t.
  DATA:  t_instpln_deact TYPE TABLE OF type_opbel_t.

  DATA: ls_fkkepos TYPE fkkepos,
        ls_fkkop   TYPE fkkop.

  DATA: l_sav_mahns    TYPE mahns_kk,                              " Note 2165004
        l_no_aggregate.
  FIELD-SYMBOLS: <l_f_fkkmaze> LIKE fkkmaze.                    " Note 2165004

* >>> 3194045
  DATA:
    lt_fkkepos_sort TYPE SORTED TABLE OF fkkepos WITH UNIQUE KEY opbel opupw opupk opupz,
    lt_fkkmaze_sort TYPE SORTED TABLE OF fkkmaze WITH UNIQUE KEY opbel opupw opupk opupz.
  FIELD-SYMBOLS:
    <fs_fkkepos> TYPE fkkepos,
    <fs_fkkmaze> TYPE fkkmaze.
* <<< 3194045


  REFRESH: t_fkkop_key, t_fkkopw, t_fkkvkp1, t_instpln_deact.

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

    IF gv_fkkepos_buffered = abap_true.
      IF i_check_subitem = 'X'.
        LOOP AT t_fkkop_key.
          LOOP AT gt_fkkepos INTO ls_fkkepos WHERE opbel = t_fkkop_key-opbel
                                               AND opupw = t_fkkop_key-opupw
                                               AND opupk = t_fkkop_key-opupk
                                               AND opupz = t_fkkop_key-opupz.
            APPEND ls_fkkepos TO t_fkkepos.
          ENDLOOP.
        ENDLOOP.
*            Only dunned partial positions should be selected
      ELSE.
        SORT t_fkkop_key BY opbel opupw opupk.
        DELETE ADJACENT DUPLICATES FROM t_fkkop_key COMPARING opbel opupw opupk.
        LOOP AT t_fkkop_key.
          LOOP AT gt_fkkepos INTO ls_fkkepos WHERE opbel = t_fkkop_key-opbel
                                               AND opupw = t_fkkop_key-opupw
                                               AND opupk = t_fkkop_key-opupk.
            APPEND ls_fkkepos TO t_fkkepos.
          ENDLOOP.
        ENDLOOP.
      ENDIF.

    ELSE.
*     Old selection (default):
      IF i_check_subitem = 'X'.                        "Note 1319215
        SELECT * INTO CORRESPONDING FIELDS OF TABLE t_fkkepos
        FROM  dfkkop
        FOR ALL ENTRIES IN t_fkkop_key
            WHERE  opbel       = t_fkkop_key-opbel
            AND    opupw       = t_fkkop_key-opupw
            AND    opupk       = t_fkkop_key-opupk
            AND    opupz       = t_fkkop_key-opupz.   "Note 1101276
*             Only dunned partial positions should be selected
      ELSE.
        SELECT * INTO CORRESPONDING FIELDS OF TABLE t_fkkepos
          FROM  dfkkop
          FOR ALL ENTRIES IN t_fkkop_key
              WHERE  opbel       = t_fkkop_key-opbel
              AND    opupw       = t_fkkop_key-opupw
              AND    opupk       = t_fkkop_key-opupk.
      ENDIF.                                            "Note 1319215
    ENDIF.

  ELSE.
*   Wenn die Korrespondenzen selbst nicht schon die Währungen
*   laut TFK042c umsetzten,
*   muss man alternativ zu obigem SELECT:
    DATA lt_fkkop LIKE fkkop OCCURS 10 WITH HEADER LINE.

    IF gv_fkkop_buffered = abap_true.
      IF i_check_subitem = 'X'.
        LOOP AT t_fkkop_key.
          LOOP AT gt_fkkop INTO ls_fkkop WHERE opbel = t_fkkop_key-opbel
                                           AND opupw = t_fkkop_key-opupw
                                           AND opupk = t_fkkop_key-opupk
                                           AND opupz = t_fkkop_key-opupz.
            APPEND ls_fkkop TO lt_fkkop.
          ENDLOOP.
        ENDLOOP.
*            Only dunned partial positions should be selected
      ELSE.
        SORT t_fkkop_key BY opbel opupw opupk.                "note 2561196
        DELETE ADJACENT DUPLICATES FROM t_fkkop_key COMPARING opbel opupw opupk.
        LOOP AT t_fkkop_key.
          LOOP AT gt_fkkop INTO ls_fkkop WHERE opbel = t_fkkop_key-opbel
                                           AND opupw = t_fkkop_key-opupw
                                           AND opupk = t_fkkop_key-opupk.
            APPEND ls_fkkop TO lt_fkkop.
          ENDLOOP.
        ENDLOOP.
      ENDIF.

    ELSE.
      IF i_check_subitem = 'X'.                         "Note 1319215
        SELECT * INTO CORRESPONDING FIELDS OF TABLE lt_fkkop FROM dfkkop
           FOR ALL ENTRIES IN t_fkkop_key
           WHERE  opbel       = t_fkkop_key-opbel
           AND    opupw       = t_fkkop_key-opupw
           AND    opupk       = t_fkkop_key-opupk
           AND    opupz       = t_fkkop_key-opupz.     "Note 1101276
*            Only dunned partial positions should be selected
      ELSE.
        SELECT * INTO CORRESPONDING FIELDS OF TABLE lt_fkkop FROM dfkkop
             FOR ALL ENTRIES IN t_fkkop_key
             WHERE  opbel       = t_fkkop_key-opbel
             AND    opupw       = t_fkkop_key-opupw
             AND    opupk       = t_fkkop_key-opupk.
      ENDIF.                                             "Note 1319215
    ENDIF.

    CALL FUNCTION 'EWU_FICA_ITEMS_CONVERT_CURR'
      EXPORTING
        x_date    = i_fkkmako-ausdt
        x_proid   = '0002'
      TABLES
        txy_fkkop = lt_fkkop
      EXCEPTIONS
        OTHERS    = 1.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.
    REFRESH t_fkkepos.
    LOOP AT lt_fkkop.
      CLEAR t_fkkepos.
      MOVE-CORRESPONDING lt_fkkop TO t_fkkepos.
      APPEND t_fkkepos.
    ENDLOOP.
  ENDIF.
* Now table T_FKKEPOS contains open items.

* Schauen, ob es Wiederholungspositionen gibt
  REFRESH t_fkkop_key.
  LOOP AT t_fkkmaze
    WHERE opupw > 0
      AND xmsus = space.   "17.11.99 StGr
    MOVE-CORRESPONDING t_fkkmaze TO t_fkkop_key.
    APPEND t_fkkop_key.
  ENDLOOP.
  IF sy-subrc = 0.
* wenn ja: einlesen, falls sie noch nicht aufgelöst sind
    SELECT * INTO CORRESPONDING FIELDS OF TABLE t_fkkopw
      FROM dfkkopw
      FOR ALL ENTRIES IN t_fkkop_key
           WHERE  opbel       = t_fkkop_key-opbel
           AND    opupw       = t_fkkop_key-opupw
           AND xaufl          = space.
  ENDIF.

* nicht aufgelöste positionen auflösen
  LOOP AT t_fkkopw.
    LOOP AT t_fkkepos
      WHERE opbel = t_fkkopw-opbel
        AND opupw = 0
        AND whgrp = t_fkkopw-whgrp.
      MOVE-CORRESPONDING t_fkkopw TO t_fkkepos.
*     Clearing status has to be set         " Note 1405264
      IF NOT t_fkkopw-augbl IS INITIAL.
        t_fkkepos-augst = '9'.
      ENDIF.                                " Note 1405264
      CLEAR t_fkkepos-opsta.                " Note 2012521
      APPEND t_fkkepos.
    ENDLOOP.
  ENDLOOP.

* Replace deactivated installment plan by original document
  SORT t_fkkepos BY opbel.
  LOOP AT t_fkkepos WHERE stakz EQ 'R'.
    AT NEW opbel.
      SELECT SINGLE deadt FROM fkk_instpln_head
                          INTO l_deadt
                          WHERE rpnum EQ t_fkkepos-opbel.
      IF sy-subrc IS INITIAL AND NOT l_deadt IS INITIAL.
        APPEND t_fkkepos-opbel TO t_instpln_deact.
      ENDIF.
    ENDAT.
  ENDLOOP.

  REFRESH: t_fkkop_key, lt_fkkop.
  DATA lv_exist_instpln_deact(1) TYPE c VALUE ''. "is any deactivate installment plan
  LOOP AT t_instpln_deact INTO l_opbel.
    IF lv_exist_instpln_deact IS INITIAL .
      lv_exist_instpln_deact = 'X'.
    ENDIF.
    DELETE t_fkkepos WHERE opbel EQ l_opbel.

    SELECT * FROM fkk_instpln_hist
             INTO CORRESPONDING FIELDS OF TABLE t_fkkop_key
             WHERE rpnum EQ l_opbel.
    SELECT * FROM dfkkop
             INTO CORRESPONDING FIELDS OF TABLE lt_fkkop
             FOR ALL ENTRIES IN t_fkkop_key
             WHERE  opbel       = t_fkkop_key-opbel
             AND    opupw       = t_fkkop_key-opupw
             AND    opupk       = t_fkkop_key-opupk.   "Note 1176895
*            Only dunned partial positions should be selected
    LOOP AT lt_fkkop WHERE augst IS INITIAL.
      CLEAR t_fkkepos.
      MOVE-CORRESPONDING lt_fkkop TO t_fkkepos.
      APPEND t_fkkepos.
    ENDLOOP.
  ENDLOOP.
  "if there is any deactivated installment plan we make sure to delete any duplicate infos
  IF lv_exist_instpln_deact = 'X'.
    SORT t_fkkepos BY opbel opupw opupk opupz.
    DELETE ADJACENT DUPLICATES FROM t_fkkepos.
  ENDIF.

* löschen der muster-op's
  LOOP AT t_fkkepos
    WHERE opupw = 0
      AND whang > 0.
    DELETE t_fkkepos.
  ENDLOOP.

  DATA h1_fkkepos LIKE fkkepos.
  DATA h2_fkkepos LIKE fkkepos.
  DATA h1_tabix LIKE sy-tabix.
  DATA h2_tabix LIKE sy-tabix.
  DATA t_tabix LIKE sy-tabix.
  DATA: l_f_dunned,                                           "Note 2012521
        flg_first_loop.                                       "Note 2335029

* If the field OPUPZ is in FKKIV, than no merge by OPUPZ       Note 1386812
  DATA: x_fieldtab         LIKE dfies OCCURS 10 WITH HEADER LINE,     "Note 1386812
        l_f_no_opupz_merge.

  IF i_check_subitem = 'X'.
    CALL FUNCTION 'GET_FIELDTAB'
      EXPORTING
        tabname  = 'FKKIV'
        withtext = ' '
      TABLES
        fieldtab = x_fieldtab
      EXCEPTIONS
        OTHERS   = 1.
    IF sy-subrc EQ 0.
      READ TABLE x_fieldtab WITH KEY fieldname = 'OPUPZ'.
      IF sy-subrc = 0.
        l_f_no_opupz_merge = 'X'.
      ENDIF.
    ENDIF.
  ENDIF.                                                      "Note 1386812
* Without aggregation of subitems
  IF i_no_aggregate = 'X'.                                    "Note 2315044
    l_f_no_opupz_merge = 'X'.
  ENDIF.                                                      "Note 2315044
* Zusammenfassen der offenen Posten nach OP's
* (Split-Zeilen zusammenführen)
  SORT t_fkkepos BY opbel opupw opupk opupz.
  IF NOT l_f_no_opupz_merge = 'X'.                             "Note 1386812
    LOOP AT t_fkkepos INTO h1_fkkepos
      WHERE opupz > 0.

      h1_tabix = sy-tabix.
*   Delete not dunned items - only in case without subitems check
      IF i_check_subitem  IS INITIAL AND                         "Note 1734423
         h1_fkkepos-betrw  > 0 AND                               "Note 1850424
         h1_fkkepos-opsta IS INITIAL AND
         i_notdunned_subitems IS INITIAL.                        "Note 2375149
        CLEAR l_f_dunned.                                        ">> Note 2012521
        READ TABLE t_fkkmaze WITH KEY opbel = h1_fkkepos-opbel
                                      opupw = h1_fkkepos-opupw
                                      opupk = h1_fkkepos-opupk
                                      opupz = h1_fkkepos-orupz.
        IF sy-subrc EQ 0 AND h1_fkkepos-opupz > t_fkkmaze-mopupz.
          l_f_dunned = 'X'.
        ENDIF.                                                   "<< Note 2012521
        IF l_f_dunned IS INITIAL.
          DELETE t_fkkepos INDEX h1_tabix.
          CONTINUE.
        ENDIF.
      ENDIF.                                                     "Note 1734423

      READ TABLE t_fkkepos WITH KEY opbel = h1_fkkepos-opbel
                                    opupw = h1_fkkepos-opupw
                                    opupk = h1_fkkepos-opupk
                                    opupz = '000'
                                    INTO h2_fkkepos.
      IF sy-subrc = 0.
        h2_tabix = sy-tabix.
        flg_first_loop = 'X'.                                    " Note 2335029
        LOOP AT t_fkkmaze ASSIGNING <l_f_fkkmaze>                ">> Note 2165004
          WHERE opbel = h1_fkkepos-opbel AND
                opupw = h1_fkkepos-opupw AND
                opupk = h1_fkkepos-opupk.
          IF flg_first_loop = 'X'.                               " Note 2335029
            l_sav_mahns = <l_f_fkkmaze>-mahns.
            CLEAR l_no_aggregate.
            CLEAR flg_first_loop.                                " Note 2335029
          ELSEIF l_sav_mahns = <l_f_fkkmaze>-mahns.
          ELSE.
*       No aggregation when the partial positions have different dunning levels
            l_no_aggregate = 'X'.
          ENDIF.
        ENDLOOP.
        IF l_no_aggregate = 'X'.
          CONTINUE.
        ENDIF.                                                   "<< Note 2165004
*       If there is an installment plan only on one partial position and
*       not on another one, no merge. Delete the original position! Note
*       1087907
        IF h1_fkkepos-abwbl <> h2_fkkepos-abwbl.
          IF NOT h1_fkkepos-abwbl IS INITIAL.
            DELETE t_fkkepos INDEX h1_tabix.
          ENDIF.
          IF NOT h2_fkkepos-abwbl IS INITIAL.
            DELETE t_fkkepos INDEX h2_tabix.
          ENDIF.
        ELSE.
* Gesamtbetrag
          ADD h1_fkkepos-betrh TO h2_fkkepos-gbeth.
          ADD h1_fkkepos-betrw TO h2_fkkepos-gbetw.
*         add h1_fkkepos-skfbt to h2_fkkepos-skfbt.
*         add h1_fkkepos-sbeth to h2_fkkepos-sbeth.
*         add h1_fkkepos-sbetw to h2_fkkepos-sbetw.
          IF h1_fkkepos-augst = space.
* Offener Betrag
            ADD h1_fkkepos-betrh TO h2_fkkepos-obeth.
            ADD h1_fkkepos-betrw TO h2_fkkepos-obetw.
          ELSE.
* Ausgeglichener Betrag
            ADD h1_fkkepos-betrh TO h2_fkkepos-cbeth.
            ADD h1_fkkepos-betrw TO h2_fkkepos-cbetw.
          ENDIF.
          MODIFY t_fkkepos FROM h2_fkkepos INDEX h2_tabix.
          DELETE t_fkkepos INDEX h1_tabix.
        ENDIF.
      ELSE.
        h1_fkkepos-opupz = '000'.
        MODIFY t_fkkepos FROM h1_fkkepos INDEX h1_tabix.
      ENDIF.
    ENDLOOP.
  ENDIF.

* Jetzt sind nur noch die komprimierten Belege vorhanden
  lt_fkkepos_sort = t_fkkepos[].
  lt_fkkmaze_sort = t_fkkmaze[].

  LOOP AT lt_fkkepos_sort ASSIGNING <fs_fkkepos>.
*   Gesamtbetrag
    ADD <fs_fkkepos>-betrh TO <fs_fkkepos>-gbeth.
    ADD <fs_fkkepos>-betrw TO <fs_fkkepos>-gbetw.
    IF <fs_fkkepos>-augst = space.
*     Offener Betrag
      ADD <fs_fkkepos>-betrh TO <fs_fkkepos>-obeth.
      ADD <fs_fkkepos>-betrw TO <fs_fkkepos>-obetw.
*                                                              "Note 1850424 + 1808515
    ELSE.
*     Ausgeglichener Betrag
      ADD <fs_fkkepos>-betrh TO <fs_fkkepos>-cbeth.
      ADD <fs_fkkepos>-betrw TO <fs_fkkepos>-cbetw.
    ENDIF.

    <fs_fkkepos>-betrh = <fs_fkkepos>-obeth.
    <fs_fkkepos>-betrw = <fs_fkkepos>-obetw.
*   Mahninformationen übernehmen
*   (Mahninformationen aus Split-Zeilen zusammenführen)
    IF NOT l_f_no_opupz_merge = 'X' AND <fs_fkkepos>-opupz = '000'.  "Note 1386812 Note 2165004
*     If one of the subpositions is open, the AUGST of aggregated
*     Position must be open as well                            ">>Note 1850424
      IF <fs_fkkepos>-obeth NE 0 OR <fs_fkkepos>-obetw NE 0.
        CLEAR <fs_fkkepos>-augst.
      ENDIF.                                                   "<<Note 1850424
      LOOP AT lt_fkkmaze_sort ASSIGNING <fs_fkkmaze>
        WHERE opbel = <fs_fkkepos>-opbel
          AND opupw = <fs_fkkepos>-opupw
          AND opupk = <fs_fkkepos>-opupk.
        IF <fs_fkkmaze>-opupz NE '000'.                           ">>Note 2165004
*         If the partial position has not been aggregated, do not add
          READ TABLE lt_fkkepos_sort TRANSPORTING NO FIELDS
             WITH KEY opbel = <fs_fkkmaze>-opbel
                      opupw = <fs_fkkmaze>-opupw
                      opupk = <fs_fkkmaze>-opupk
                      opupz = <fs_fkkmaze>-opupz.
          IF sy-subrc = 0.
            CONTINUE.
          ENDIF.
        ENDIF.                                                 "<<Note 2165004
        ADD <fs_fkkmaze>-mbetm TO <fs_fkkepos>-mbetm.
        ADD <fs_fkkmaze>-mbeth TO <fs_fkkepos>-mbeth.
        IF <fs_fkkmaze>-mahns > <fs_fkkepos>-mahns.
          <fs_fkkepos>-mahns = <fs_fkkmaze>-mahns.
          <fs_fkkepos>-mstyp = <fs_fkkmaze>-mstyp.
        ENDIF.
*       The currency in all FKKMAZE for one OPBEL/OPUPW/OPUPK is
*       supposed to be identical:
        <fs_fkkepos>-mwaer = <fs_fkkmaze>-waers.              " GD: 3. Nov 00
      ENDLOOP.
*     Installment plan deactivated: original items are not in dunning history
      IF NOT sy-subrc IS INITIAL.
        MOVE: <fs_fkkepos>-betrw TO <fs_fkkepos>-mbetm,
              <fs_fkkepos>-betrh TO <fs_fkkepos>-mbeth,
              <fs_fkkepos>-waers TO <fs_fkkepos>-mwaer.
      ENDIF.
*   " If the open items are not merged by OPUPZ                 Note 1386812
    ELSE.                                                      "Note 1386812
      LOOP AT t_fkkmaze ASSIGNING <fs_fkkmaze>
        WHERE opbel = <fs_fkkepos>-opbel
          AND opupw = <fs_fkkepos>-opupw
          AND opupk = <fs_fkkepos>-opupk
          AND opupz = <fs_fkkepos>-opupz.                         "Note 1386812 !!!
        ADD <fs_fkkmaze>-mbetm TO <fs_fkkepos>-mbetm.
        ADD <fs_fkkmaze>-mbeth TO <fs_fkkepos>-mbeth.
        IF <fs_fkkmaze>-mahns > <fs_fkkepos>-mahns.
          <fs_fkkepos>-mahns = <fs_fkkmaze>-mahns.
          <fs_fkkepos>-mstyp = <fs_fkkmaze>-mstyp.
        ENDIF.
*       The currency in all FKKMAZE for one OPBEL/OPUPW/OPUPK is
*       supposed to be identical:
        <fs_fkkepos>-mwaer = <fs_fkkmaze>-waers.              " GD: 3. Nov 00
      ENDLOOP.
*     Installment plan deactivated: original items are not in dunning history
      IF NOT sy-subrc IS INITIAL.
        MOVE: <fs_fkkepos>-betrw TO <fs_fkkepos>-mbetm,
              <fs_fkkepos>-betrh TO <fs_fkkepos>-mbeth,
              <fs_fkkepos>-waers TO <fs_fkkepos>-mwaer.
      ENDIF.
    ENDIF.                                                     "Note 1386812
  ENDLOOP.

  t_fkkepos[] = lt_fkkepos_sort.
  t_fkkmaze[] = lt_fkkmaze_sort.

* Jetzt noch die Vertragskonten dazulesen
  REFRESH t_fkkvkp1.
  CLEAR t_fkkvkp1.
  IF i_fkkmako-vkont IS INITIAL.
    LOOP AT t_fkkmaze.                                         "Note 1501339
      READ TABLE t_fkkvkp1 WITH KEY vkont = t_fkkmaze-vkont.   "Note 1501339
      IF sy-subrc NE 0.
        t_fkkvkp1-vkont = t_fkkmaze-vkont.                     "Note 1501339
        APPEND t_fkkvkp1.
      ENDIF.
    ENDLOOP.
  ELSE.
    t_fkkvkp1-vkont = i_fkkmako-vkont.
    APPEND t_fkkvkp1.
  ENDIF.

  CHECK NOT t_fkkvkp1[] IS INITIAL.                            "Note 1501339
  CALL FUNCTION 'FKK_DB_FKKVKP1_FORALL'
    TABLES
      t_fkkvkp1    = t_fkkvkp1
    EXCEPTIONS
      not_found    = 1
      system_error = 2
      OTHERS       = 3.

* Zur Sicherheit nochmal alle Einträge löschen, die nicht zum
* Geschäftspartner gehören (sollte eigentlich nicht vorkommen)
  LOOP AT t_fkkvkp1
    WHERE gpart NE i_fkkmako-gpart.
    DELETE t_fkkvkp1.
  ENDLOOP.

ENDFUNCTION.
