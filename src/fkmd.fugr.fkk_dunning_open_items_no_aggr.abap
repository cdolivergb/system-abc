FUNCTION FKK_DUNNING_OPEN_ITEMS_NO_AGGR.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     VALUE(I_X_CONVERT_CURR) TYPE  BOOLE-BOOLE DEFAULT SPACE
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

  DATA:  l_deadt TYPE deadt_kk,
         l_opbel TYPE opbel_kk.
  TYPES: BEGIN OF type_opbel_t,
           opbel LIKE fkkop-opbel,
         END OF type_opbel_t.
  DATA:  t_instpln_deact TYPE TABLE OF type_opbel_t.


  REFRESH: t_fkkop_key, t_fkkopw, t_fkkvkp1, t_instpln_deact.

***** Achtung: In der Mahnhistorie werden zu Ratenplänen auch die
* Ursprungsforderungen gespeichert, damit es auch nach dem Deaktivieren
* des Ratenplans z.B. eine Verknüpfung von Sperrbelegen zu OPs gibt.
* Die Ursprungsforderungen werden damit gekennzeichnet, dass das Feld
* XMSUS gesetzt wird. Beim Druck der OPs müssen daher diese OPs
* ignoriert werden, sonst würden Raten + Ursprungsforderungen gemeinsam
* als gemahnte Posten auf dem Formular stehen.

  LOOP AT t_fkkmaze
    WHERE xmsus = space.
    MOVE-CORRESPONDING t_fkkmaze TO t_fkkop_key.
    APPEND t_fkkop_key.
*   Add also master item for repetition items
    IF t_fkkop_key-opupw > 0.
      t_fkkop_key-opupw = 0.
      APPEND t_fkkop_key.
    ENDIF.
  ENDLOOP.
* Exception no entries
  IF sy-subrc NE 0.
    RAISE no_entry_in_table.
  ENDIF.

* Read op-positions
  IF i_x_convert_curr IS INITIAL.
    SELECT * INTO CORRESPONDING FIELDS OF TABLE t_fkkepos   ##TOO_MANY_ITAB_FIELDS
      FROM  dfkkop
      FOR ALL ENTRIES IN t_fkkop_key
          WHERE  opbel       = t_fkkop_key-opbel
          AND    opupw       = t_fkkop_key-opupw
          AND    opupk       = t_fkkop_key-opupk.
  ELSE.
*   Select for currency conversion
*   (In case that the calling program does require it (Table TFK042c))
    DATA lt_fkkop LIKE fkkop OCCURS 10 WITH HEADER LINE.
    SELECT * INTO CORRESPONDING FIELDS OF TABLE lt_fkkop FROM dfkkop   ##TOO_MANY_ITAB_FIELDS
         FOR ALL ENTRIES IN t_fkkop_key
         WHERE  opbel       = t_fkkop_key-opbel
         AND    opupw       = t_fkkop_key-opupw
         AND    opupk       = t_fkkop_key-opupk.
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

* Check if there are repetition items
  REFRESH t_fkkop_key.
  LOOP AT t_fkkmaze
    WHERE opupw > 0
      AND xmsus = space.
    MOVE-CORRESPONDING t_fkkmaze TO t_fkkop_key.
    APPEND t_fkkop_key.
  ENDLOOP.
  IF sy-subrc = 0.
*   Read repetition items (if they are not broken down)
    SELECT * INTO CORRESPONDING FIELDS OF TABLE t_fkkopw
      FROM dfkkopw
      FOR ALL ENTRIES IN t_fkkop_key
           WHERE  opbel       = t_fkkop_key-opbel
           AND    opupw       = t_fkkop_key-opupw
           AND    xaufl       = space.
  ENDIF.

* Broken down (aufgelöste) positions
  LOOP AT t_fkkopw.
    LOOP AT t_fkkepos
      WHERE opbel = t_fkkopw-opbel
        AND opupw = 0
        AND whgrp = t_fkkopw-whgrp.
      MOVE-CORRESPONDING t_fkkopw TO t_fkkepos.
*     Clearing status has to be set
      IF NOT t_fkkopw-augbl IS INITIAL.
        t_fkkepos-augst = '9'.
      ENDIF.
      CLEAR t_fkkepos-opsta.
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
  LOOP AT t_instpln_deact INTO l_opbel.
    DELETE t_fkkepos WHERE opbel EQ l_opbel.

    SELECT * FROM fkk_instpln_hist
             INTO CORRESPONDING FIELDS OF TABLE t_fkkop_key
             WHERE rpnum EQ l_opbel.
    SELECT * FROM dfkkop                                     ##TOO_MANY_ITAB_FIELDS
             INTO CORRESPONDING FIELDS OF TABLE lt_fkkop
             FOR ALL ENTRIES IN t_fkkop_key
             WHERE  opbel       = t_fkkop_key-opbel
             AND    opupw       = t_fkkop_key-opupw
             AND    opupk       = t_fkkop_key-opupk.
*            Only dunned partial positions should be selected
    LOOP AT lt_fkkop WHERE augst IS INITIAL.
      CLEAR t_fkkepos.
      MOVE-CORRESPONDING lt_fkkop TO t_fkkepos.
      APPEND t_fkkepos.
    ENDLOOP.
  ENDLOOP.

* delete of master-op's
  LOOP AT t_fkkepos
    WHERE opupw = 0
      AND whang > 0.
    DELETE t_fkkepos.
  ENDLOOP.

  DATA h1_tabix LIKE sy-tabix.
  DATA: l_f_dunned,
        l_opupz LIKE fkkmaze-opupz.

  SORT t_fkkepos BY opbel opupw opupk opupz.

  LOOP AT t_fkkepos.
    h1_tabix = sy-tabix.
*   Delete not dunned items
    IF t_fkkepos-betrw  > 0 AND
       t_fkkepos-opsta IS INITIAL.
      CLEAR l_f_dunned.
      l_opupz = t_fkkepos-orupz.
      READ TABLE t_fkkmaze WITH KEY opbel = t_fkkepos-opbel
                                    opupw = t_fkkepos-opupw
                                    opupk = t_fkkepos-opupk
                                    opupz = l_opupz.
      IF sy-subrc EQ 0 AND t_fkkepos-opupz <= t_fkkmaze-mopupz.
        l_f_dunned = 'X'.
      ENDIF.
      IF l_f_dunned IS INITIAL.
        DELETE t_fkkepos INDEX h1_tabix.
        CONTINUE.
      ENDIF.
    ENDIF.
* Overall amount
    ADD t_fkkepos-betrh TO t_fkkepos-gbeth.
    ADD t_fkkepos-betrw TO t_fkkepos-gbetw.
    IF t_fkkepos-augst = space.
* Open amount
      ADD t_fkkepos-betrh TO t_fkkepos-obeth.
      ADD t_fkkepos-betrw TO t_fkkepos-obetw.
    ELSE.
* Closed amount
      ADD t_fkkepos-betrh TO t_fkkepos-cbeth.
      ADD t_fkkepos-betrw TO t_fkkepos-cbetw.
    ENDIF.

    t_fkkepos-betrh = t_fkkepos-obeth.
    t_fkkepos-betrw = t_fkkepos-obetw.
*   Takeover of dunning information
    READ TABLE t_fkkmaze WITH KEY opbel = t_fkkepos-opbel
                                  opupw = t_fkkepos-opupw
                                  opupk = t_fkkepos-opupk
                                  opupz = t_fkkepos-opupz.
    IF SY-SUBRC = 0.
      ADD t_fkkmaze-mbetm TO t_fkkepos-mbetm.
      ADD t_fkkmaze-mbeth TO t_fkkepos-mbeth.
      t_fkkepos-mahns = t_fkkmaze-mahns.
      t_fkkepos-mstyp = t_fkkmaze-mstyp.
*     The currency in all FKKMAZE for one OPBEL/OPUPW/OPUPK is
*     supposed to be identical:
      t_fkkepos-mwaer = t_fkkmaze-waers.
    ELSE.
      l_opupz = t_fkkepos-orupz.
      READ TABLE t_fkkmaze WITH KEY opbel = t_fkkepos-opbel
                                    opupw = t_fkkepos-opupw
                                    opupk = t_fkkepos-opupk
                                    opupz = l_opupz.
      IF sy-subrc EQ 0 AND t_fkkepos-opupz >= t_fkkmaze-mopupz.
        ADD t_fkkmaze-mbetm TO t_fkkepos-mbetm.
        ADD t_fkkmaze-mbeth TO t_fkkepos-mbeth.
        t_fkkepos-mahns = t_fkkmaze-mahns.
        t_fkkepos-mstyp = t_fkkmaze-mstyp.
*       The currency in all FKKMAZE for one OPBEL/OPUPW/OPUPK is
*       supposed to be identical:
        t_fkkepos-mwaer = t_fkkmaze-waers.
*     Installment plan deactivated: original items are not in dunning history
      ELSE.
        MOVE: t_fkkepos-betrw TO t_fkkepos-mbetm,
              t_fkkepos-betrh TO t_fkkepos-mbeth,
              t_fkkepos-waers TO t_fkkepos-mwaer.
      ENDIF.
    ENDIF.
    MODIFY t_fkkepos.
  ENDLOOP.

* Read contract accounts
  REFRESH t_fkkvkp1.
  CLEAR t_fkkvkp1.
  IF i_fkkmako-vkont IS INITIAL.
    LOOP AT t_fkkmaze.
      READ TABLE t_fkkvkp1 WITH KEY vkont = t_fkkmaze-vkont.
      IF sy-subrc NE 0.
        t_fkkvkp1-vkont = t_fkkmaze-vkont.
        APPEND t_fkkvkp1.
      ENDIF.
    ENDLOOP.
  ELSE.
    t_fkkvkp1-vkont = i_fkkmako-vkont.
    APPEND t_fkkvkp1.
  ENDIF.

  CHECK NOT t_fkkvkp1[] IS INITIAL.
  CALL FUNCTION 'FKK_DB_FKKVKP1_FORALL'
    TABLES
      t_fkkvkp1    = t_fkkvkp1
    EXCEPTIONS
      not_found    = 1
      system_error = 2
      OTHERS       = 3.

ENDFUNCTION.
