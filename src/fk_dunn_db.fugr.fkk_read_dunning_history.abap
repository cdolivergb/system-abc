FUNCTION fkk_read_dunning_history.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(GPART) LIKE  FKKMAKO-GPART
*"     REFERENCE(VKONT) LIKE  FKKMAKO-VKONT DEFAULT SPACE
*"     REFERENCE(I_VTREF) LIKE  FKKMAKO-VTREF DEFAULT SPACE
*"     REFERENCE(CANCELLED_ALSO) TYPE  C DEFAULT SPACE
*"     REFERENCE(HEADERS_ONLY) TYPE  C DEFAULT SPACE
*"     REFERENCE(DIRECT_DUNNING) TYPE  C DEFAULT SPACE
*"     REFERENCE(DISPLAY_ITEM) LIKE  BOOLE-BOOLE OPTIONAL
*"     REFERENCE(FAST_DUNNING) TYPE  C OPTIONAL
*"     REFERENCE(FLEXIBLE_DUNNING_ONLY) TYPE  XFELD OPTIONAL
*"     REFERENCE(OLD_DUNNING_PROC_ONLY) TYPE  XFELD OPTIONAL
*"     REFERENCE(I_MIN_AUSDT) TYPE  AUSDT_KK DEFAULT '00010101'
*"     REFERENCE(I_SUBAP) TYPE  FKKMAKO-SUBAP DEFAULT SPACE
*"  TABLES
*"      I_FKKMAKO STRUCTURE  FKKMAKO
*"      I_FKKMAZE STRUCTURE  FKKMAZE OPTIONAL
*"      I_FKKMAREDUCT STRUCTURE  FKKMAREDUCT OPTIONAL
*"  EXCEPTIONS
*"      NOT_FOUND
*"----------------------------------------------------------------------

  DATA: xmsto1 LIKE fkkmako-xmsto,
        xmsto2 LIKE fkkmako-xmsto.
  DATA  lt_fkkmako_help LIKE fkkmako OCCURS 0 WITH HEADER LINE.
  DATA: l_r_vtref  TYPE fkkr_vtref,
        l_rt_vtref TYPE fkk_rt_vtref.
  DATA: l_r_mahnv  TYPE fkkr_mahnv,
        l_rt_mahnv TYPE fkk_rt_mahnv.
  DATA: l_hint_ora_mako TYPE char70,               "Note 2308022
        l_hint_ora_maze TYPE char70.               "Note 2308022

* Mögliche Performance-Probleme im Kontenstand FPL9, wenn dort die
* Mahnstufe angezeigt werden soll. Dann wird dieser Fuba mit
* DISPOLAY_ITEM = 'X' aufgefufen und wenn sehr viele
* Mahnungen für einen GPART vorliegen, dauert die Aussortierung
* ab Zeile 128 relativ lange.

* New flexible dunning only. No records with old dunning procedure.
  IF flexible_dunning_only EQ 'X'.
    MOVE: 'I'   TO l_r_mahnv-sign,
          'EQ'  TO l_r_mahnv-option,
          space TO l_r_mahnv-low.
    APPEND l_r_mahnv TO l_rt_mahnv.
  ENDIF.

* mask for cancelled dunning items
  IF cancelled_also = 'X'.
    xmsto1 = 'X'.
    xmsto2 = 'X'.
  ELSEIF direct_dunning = 'X'.
    xmsto1 = 'X'.
    xmsto2 = space.
  ELSE.
    xmsto1 = space.
    xmsto2 = space.
  ENDIF.

* Build range table for selection if contract is given
  REFRESH l_rt_vtref.
  IF NOT i_vtref IS INITIAL.
    CLEAR l_r_vtref.
    l_r_vtref-sign = 'I'.
    l_r_vtref-option = 'EQ'.
    l_r_vtref-low = i_vtref.
    APPEND l_r_vtref TO l_rt_vtref.
*   Dunning headers where VTREF is  " Note 646530
*   not filled are also relevant:
    l_r_vtref-low = space.
    APPEND l_r_vtref TO l_rt_vtref. " Note 646530
*   Hints to avoid the index on VTREF     Note 2308022
    l_hint_ora_mako = 'NO_INDEX("&TABLE&" "FKKMAKO~002" "FKKMAKO^002" "FKKMAKO_002")'.               "Note 2308022
    l_hint_ora_maze = 'NO_INDEX("&TABLE&" "FKKMAZE~003" "FKKMAZE^003" "FKKMAZE_003")'.               "Note 2308022
  ENDIF.

DATA: l_r_subap  TYPE fkkr_subap,                 ">>Note 2308022
      l_rt_subap TYPE fkk_rt_subap,
      l_rt_xmsto TYPE RANGE OF fkkmako-xmsto,
      l_r_xmsto  LIKE LINE OF l_rt_xmsto.

  l_r_subap-sign   = 'I'.
  l_r_subap-option = 'EQ'.
  APPEND l_r_subap TO l_rt_subap.
  IF i_subap NE SPACE.
    l_r_subap-low = i_subap.
    APPEND l_r_subap TO l_rt_subap.
  ENDIF.

  l_r_xmsto-sign   = 'I'.
  l_r_xmsto-option = 'EQ'.
  APPEND l_r_xmsto TO l_rt_xmsto.
  IF xmsto1 NE SPACE.
    l_r_xmsto-low = xmsto1.
    APPEND l_r_xmsto TO l_rt_xmsto.
  ENDIF.                                          "<<Note 2308022

  REFRESH: i_fkkmako, i_fkkmaze.

* Read dunning headers
  IF vkont IS INITIAL.
    IF lines( l_rt_vtref ) > 0.
      SELECT * FROM  fkkmako INTO TABLE i_fkkmako
        WHERE  gpart       = gpart
          AND  vtref IN l_rt_vtref
          AND  subap IN l_rt_subap                 "Note 2308022
          AND  ausdt >= i_min_ausdt
          AND  xmsto IN l_rt_xmsto                 "Note 2308022
          AND  mahnv IN l_rt_mahnv
     %_HINTS ORACLE l_hint_ora_mako. "#EC CI_HINTS  Note 2308022
*         "Note 2000205 - Oracle Histogram must be created before
*         "Note 2269280 - The hint can cause performance issues !
*          %_HINTS ORACLE '&SUBSTITUTE VALUES&'.
    ELSE.
      SELECT * FROM  fkkmako INTO TABLE i_fkkmako
        WHERE  gpart       = gpart
          AND  ausdt >= i_min_ausdt
          AND  xmsto IN l_rt_xmsto                 "Note 2308022
          AND  mahnv IN l_rt_mahnv.
    ENDIF.
  ELSE.
    IF lines( l_rt_vtref ) > 0.
      SELECT * FROM fkkmako INTO TABLE i_fkkmako
        WHERE  gpart = gpart
          AND  vkont IN (vkont, space)
          AND  ausdt >= i_min_ausdt
          AND  vtref IN l_rt_vtref
          AND  subap IN l_rt_subap                 "Note 2308022
          AND  xmsto IN l_rt_xmsto                 "Note 2308022
          AND  mahnv IN l_rt_mahnv
     %_HINTS ORACLE l_hint_ora_mako. "#EC CI_HINTS  Note 2308022
*         "Note 2000205 - Oracle Histogram must be created before
*         "Note 2269280 - The hint can cause performance issues !
*          %_HINTS ORACLE '&SUBSTITUTE VALUES&'.
    ELSE.
      SELECT * FROM fkkmako INTO TABLE i_fkkmako
        WHERE  gpart = gpart
          AND  vkont IN (vkont, space)
          AND  ausdt >= i_min_ausdt
          AND  xmsto IN l_rt_xmsto                 "Note 2308022
          AND  mahnv IN l_rt_mahnv.
    ENDIF.
  ENDIF.

* Keine LIKE-Anweisungen wegen DB2 !!

* I want to count the dunnings that have been printed:
* (The unprinted dunnings are
* needed to be able to throw away the corresponding
* lines. Alteratively we could select the lines for each
* printed header.)
  lt_fkkmako_help[] = i_fkkmako[].
  IF display_item = 'X'.
    LOOP AT lt_fkkmako_help WHERE mdrkd = '00000000'.
      DELETE lt_fkkmako_help.
    ENDLOOP.
  ENDIF.
  DESCRIBE TABLE lt_fkkmako_help LINES sy-tfill.

  IF sy-tfill > 0 AND headers_only IS INITIAL.
    IF fast_dunning = 'X'.   " 08.05.2000 StGr
*     To spare some reads take only from the last dunning action
*     60 days in past for the FKKMAZE lines.
      DATA h_ausdt LIKE fkkmaze-ausdt.
      SORT i_fkkmako BY ausdt DESCENDING.
      READ TABLE i_fkkmako INDEX 1.
      h_ausdt = i_fkkmako-ausdt - 60.
      IF vkont IS INITIAL.
        SELECT * FROM  fkkmaze INTO TABLE i_fkkmaze
          WHERE  gpart       = gpart
            AND vtref IN l_rt_vtref
            AND xmsto = space
            AND ( ausdt > h_ausdt OR
                  ausdt = '00000000' )
            AND mahnv IN l_rt_mahnv
*  The index at VTREF should not be used. The selection with VTREF = SPACE causes
*  performance issues  - Note 2308022
        %_HINTS ORACLE l_hint_ora_maze  "#EC CI_HINTS  Note 2308022
               MSSQLNT 'TABLE &TABLE& ABINDEX(001)'.  "Note 3111911
      ELSE.
        SELECT * FROM  fkkmaze INTO TABLE i_fkkmaze
          WHERE gpart = gpart
            AND vkont = vkont
            AND vtref IN l_rt_vtref
            AND xmsto = space
            AND ( ausdt > h_ausdt OR
                  ausdt = '00000000' )
            AND mahnv IN l_rt_mahnv
*  The index at VTREF should not be used. The selection with VTREF = SPACE causes
*  performance issues  - Note 2308022
        %_HINTS ORACLE l_hint_ora_maze  "#EC CI_HINTS  Note 2308022
               MSSQLNT 'TABLE &TABLE& ABINDEX(001)'.  "Note 3111911
      ENDIF.
    ELSE.
*     Regular case without "fast dunning"
      IF vkont IS INITIAL.
        SELECT * FROM  fkkmaze INTO TABLE i_fkkmaze
          WHERE  gpart       = gpart
            AND vtref IN l_rt_vtref
            AND xmsto IN (xmsto2, space)
            AND mahnv IN l_rt_mahnv
*  The index at VTREF should not be used. The selection with VTREF = SPACE causes
*  performance issues  - Note 2308022
        %_HINTS ORACLE l_hint_ora_maze  "#EC CI_HINTS  Note 2308022
               MSSQLNT 'TABLE &TABLE& ABINDEX(001)'.  "Note 3111911
      ELSE.
        SELECT * FROM  fkkmaze INTO TABLE i_fkkmaze
          WHERE gpart = gpart
            AND vkont = vkont
            AND vtref IN l_rt_vtref
            AND xmsto IN (xmsto2, space)
            AND mahnv IN l_rt_mahnv
*  The index at VTREF should not be used. The selection with VTREF = SPACE causes
*  performance issues  - Note 2308022
        %_HINTS ORACLE l_hint_ora_maze  "#EC CI_HINTS  Note 2308022
               MSSQLNT 'TABLE &TABLE& ABINDEX(001)'.  "Note 3111911
      ENDIF.
    ENDIF.                             " 08.05.2000 StGr

* Bei Mahnvorschlag vor Release 12.98 muß noch AUSDT und MAHNV
* gefüllt werden - parallel cursor faster than loop at where...
  FIELD-SYMBOLS: <l_f_fkkmaze> LIKE LINE OF i_fkkmaze.                 ">> Note 2105992
  DATA: l_coll_strat    TYPE xfeld.
    IF flexible_dunning_only IS INITIAL.
      PERFORM check_coll_strat CHANGING l_coll_strat.
*     The fields MAHNV and AUSDT must be filled only for very old data
*     We suppose that if collection strategy is active for an company code
*     data are not so old and we do not need to fill MAHNV in FKKMAZE
      IF l_coll_strat IS INITIAL.
        LOOP AT i_fkkmaze ASSIGNING <l_f_fkkmaze> WHERE mahnv = space.
          LOOP AT i_fkkmako WHERE step EQ space. "Not relevant for flexible dunning
            CHECK <l_f_fkkmaze>-laufd = i_fkkmako-laufd AND
                  <l_f_fkkmaze>-laufi = i_fkkmako-laufi AND
                  <l_f_fkkmaze>-gpart = i_fkkmako-gpart AND
                ( <l_f_fkkmaze>-vkont = i_fkkmako-vkont OR
                   i_fkkmako-vkont = space )         AND
                  <l_f_fkkmaze>-mazae = i_fkkmako-mazae.
            <l_f_fkkmaze>-ausdt = i_fkkmako-ausdt.
            <l_f_fkkmaze>-mahnv = i_fkkmako-mahnv.
          EXIT.
        ENDLOOP.
      ENDLOOP.
      ENDIF.                                                           "<< Note 2105992
    ENDIF.

*   Only old dunning procedure
*   FKKMAZE-MAHNV is now sure to be filled for the old
*   dunning procedure's records (see above)
    IF old_dunning_proc_only = 'X'.
      DELETE i_fkkmako WHERE mahnv IS INITIAL.
      DELETE i_fkkmaze WHERE mahnv IS INITIAL.
    ENDIF.

*   Only dunnings that have been printed
    IF display_item = 'X'.
      LOOP AT i_fkkmako WHERE mdrkd = '00000000'.
*       Thow away header...
        DELETE i_fkkmako.
*       ... and for both cases (VKONT initial or not)...
        IF i_fkkmako-vkont IS INITIAL.
*         ... throw away corresponding lines, too.
          DELETE i_fkkmaze  WHERE laufd = i_fkkmako-laufd  AND
                                  laufi = i_fkkmako-laufi  AND
                                  mazae = i_fkkmako-mazae.
        ELSE.
*         ... throw away corresponding lines, too.
          DELETE i_fkkmaze  WHERE laufd = i_fkkmako-laufd AND
                                  laufi = i_fkkmako-laufi AND
                                  vkont = i_fkkmako-vkont AND
                                  mazae = i_fkkmako-mazae.
        ENDIF.

      ENDLOOP.
    ENDIF.

*   Read reduction items
    IF i_fkkmareduct IS REQUESTED.
      IF vkont IS INITIAL.
        SELECT * FROM  fkkmareduct INTO TABLE i_fkkmareduct
          WHERE gpart = gpart.
      ELSE.
        SELECT * FROM  fkkmareduct INTO TABLE i_fkkmareduct
          WHERE gpart = gpart
            AND ( vkont = vkont
             OR   vkont = space ).
      ENDIF.

      IF NOT i_fkkmareduct[] IS INITIAL.
        SORT i_fkkmako BY laufd laufi gpart vkont mazae ASCENDING.

        LOOP AT i_fkkmareduct.
          READ TABLE i_fkkmako WITH KEY laufd = i_fkkmareduct-laufd
                                        laufi = i_fkkmareduct-laufi
                                        gpart = i_fkkmareduct-gpart
                                        vkont = i_fkkmareduct-vkont
                                        mazae = i_fkkmareduct-mazae
                                        BINARY SEARCH
                                        TRANSPORTING NO FIELDS.
          IF NOT sy-subrc IS INITIAL.
            DELETE i_fkkmareduct.
          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDIF.

**** WvG 22.05.00
* beendete Mahnungen sammeln (nur für IS-IS-CD relevant)
    DATA: applk LIKE fkkko-applk.
    CALL FUNCTION 'FKK_GET_APPLICATION'
      IMPORTING
        e_applk          = applk
      EXCEPTIONS
        no_appl_selected = 1
        OTHERS           = 2.
    IF sy-subrc <> 0.
* MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*         WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
    ENDIF.

    CONSTANTS c_fuba TYPE funcname VALUE 'VKKMA6_MAHNS_CHECK'.
    DATA l_fuba TYPE funcname.
    IF applk = 'V'.
* Leider wird hier unsauber hart auf Applikationskennzeichen
* programmiert.
      l_fuba = c_fuba.
      CALL FUNCTION l_fuba
        TABLES
          c_fkkmako = i_fkkmako
          c_fkkmaze = i_fkkmaze.
*   ENDIF.
      SET EXTENDED CHECK OFF.
*      if 1 = 0. call function 'VKKMA6_MAHNS_CHECK'. endif.
      SET EXTENDED CHECK ON.

    ELSE.

      SORT i_fkkmako BY ausdt DESCENDING mahns DESCENDING.
      SORT i_fkkmaze BY ausdt DESCENDING mahns DESCENDING.

    ENDIF.
**** WvG 22.05.00

* nichts gefunden, dann exception ausgeben
  ELSEIF sy-tfill = 0.
    RAISE not_found.
  ELSE.
    SORT i_fkkmako BY ausdt DESCENDING mahns DESCENDING.
    SORT i_fkkmaze BY ausdt DESCENDING mahns DESCENDING.
  ENDIF.


ENDFUNCTION.
*-----------------------------------------------------------------
* FORM CHECK_COLL_STRAT
*
* Check if the collection strategy is used at all
*-----------------------------------------------------------------
FORM check_coll_strat CHANGING c_coll_strat TYPE xfeld.     ">> Note 2105992
  STATICS: l_sav_readed,
           l_sav_coll_strat.
  DATA: l_grplvl  LIKE tfk001b-grplvl.

  IF l_sav_readed IS INITIAL.
    SELECT grplvl FROM tfk001b INTO l_grplvl
        UP TO 1 ROWS
        WHERE grplvl NE SPACE.
    ENDSELECT.
    IF sy-subrc = 0.
      c_coll_strat     = 'X'.
      l_sav_coll_strat = 'X'.
    ELSE.
      CLEAR c_coll_strat.
      CLEAR l_sav_coll_strat.
    ENDIF.
    l_sav_readed = 'X'.
  ELSE.
    c_coll_strat = l_sav_coll_strat.
  ENDIF.

ENDFORM.              " CHECK_COLL_STRAT                    "<< Note 2105992
