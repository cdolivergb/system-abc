FUNCTION fkk_determine_dunning_history.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(I_LAUFD) LIKE  FKKMAKO-LAUFD
*"     REFERENCE(I_LAUFI) LIKE  FKKMAKO-LAUFI
*"     REFERENCE(I_AUSDT) LIKE  FKKMAKO-AUSDT
*"     REFERENCE(I_MAZAE) LIKE  FKKMAKO-MAZAE OPTIONAL
*"     REFERENCE(I_EXTERN) TYPE  C DEFAULT SPACE
*"     REFERENCE(I_NO_CHARGE_CALC) TYPE  FKK_MAD_MAHN-XPRIN DEFAULT
*"       SPACE
*"  EXPORTING
*"     REFERENCE(E_FIMSG) TYPE  FIMSG
*"  TABLES
*"      I_FKKMAKO_OLD STRUCTURE  FKKMAKO
*"      I_FKKMAVS STRUCTURE  FKKMAVS
*"      I_FKKMAGRP STRUCTURE  FKKMAGRP
*"      I_FKKMARED STRUCTURE  FKKMARED OPTIONAL
*"      I_FKKMAKO STRUCTURE  FKKMAKO
*"      I_FKKMAZE STRUCTURE  FKKMAZE
*"      I_FKKMAREDUCT STRUCTURE  FKKMAREDUCT OPTIONAL
*"      I_FKKMACTIVITIES STRUCTURE  FKKMACTIVITIES OPTIONAL
*"      I_FKKOP_ALL STRUCTURE  FKKOP OPTIONAL
*"  CHANGING
*"     REFERENCE(COUNT_DUNNINGS) TYPE  P OPTIONAL
*"----------------------------------------------------------------------

  DATA: l_mazae LIKE i_mazae,
        l_rsalh TYPE msalm_kk.
  DATA  lt_maze_charge LIKE fkkmaze OCCURS 0.
  DATA  lt_tfk047v  TYPE TABLE OF tfk047v.
  DATA  wa_tfk047v  TYPE          tfk047v.
  DATA: lt_tfk047m       TYPE TABLE OF tfk047m,
        lt_tfk047m_actyp TYPE TABLE OF tfk047m,
        aktyp            TYPE          aktyp_kk.
  DATA  wa_tfk047m  TYPE          tfk047m.
  DATA  wa_tfk047l  TYPE          tfk047l.
  DATA  lt_tfkcmcap TYPE TABLE OF tfkcmcap.
  DATA  gpart       LIKE fkkmako-gpart. " Cloud for Utilities: i_fkkmako is empty

  TYPES: BEGIN OF ty_cap_active,
           first  TYPE boole-boole,
           active TYPE boole-boole,
         END   OF ty_cap_active.
  STATICS sf_cap_active TYPE ty_cap_active VALUE 'X '.


* determine dunning counter in case, there are entries with same key
  IF i_mazae IS INITIAL.
    l_mazae = 1.
    LOOP AT i_fkkmako_old
      WHERE laufd = i_laufd
        AND laufi = i_laufi.
      IF i_fkkmako_old-mazae GE l_mazae.
        l_mazae = i_fkkmako_old-mazae + 1.
      ENDIF.
    ENDLOOP.
  ELSE.
    l_mazae = i_mazae + 1.
  ENDIF.

* Get current mass activity                                ">> Note 2182222
  CALL FUNCTION 'FKK_AKTIV_GET_CURRENT_ACTIVITY'
    IMPORTING
      e_aktyp             = aktyp
    EXCEPTIONS
      unable_to_determine = 0.                             "<< Note 2182222

* Wenn es nur eine Mahnung gibt, kann ich mir es ersparen, die
* Mahnzeilen der verschiedenen Mahnungen in eine separate Tabelle
* zu packen, um sie für die Gebührenberechnung zu übergeben.
  DESCRIBE TABLE i_fkkmagrp.
  DATA single_dunning TYPE xfeld.
  IF sy-tfill = 1.
    single_dunning = 'X'.
  ELSE.
    CLEAR single_dunning.
  ENDIF.

* Process all dunning groups
  LOOP AT i_fkkmagrp
    WHERE xlmst = space   "markierte Mahngruppen nicht beachten
      AND xmgrh = space.
* Mahnkopf fuellen
    CLEAR i_fkkmako.
    MOVE-CORRESPONDING i_fkkmagrp TO i_fkkmako.             "#EC ENHOK
    CLEAR: i_fkkmako-msalm, i_fkkmako-msalh.
    i_fkkmako-laufd = i_laufd.
    i_fkkmako-laufi = i_laufi.
    i_fkkmako-ausdt = i_ausdt.
    i_fkkmako-mazae = l_mazae.
    IF g_flex_dunn_active IS INITIAL.
*   Flexible dunning has already filled i_fkkmagrp-bonit
*   which is taken over by MOVE-CORRESPONDING
      PERFORM calculate_credit_rating    USING i_fkkmagrp-gpart
                                               i_ausdt
                                      CHANGING i_fkkmako-bonit.
    ENDIF.
    IF NOT i_fkkmagrp-mahnn IS INITIAL.
*     Take dunning level (and DL type) for dunning notice
*     from grouping structure:
*     (The value of I_FKKMAGRP-MAHNN has been set in event 0302, but
*     IS-IS-CD does not do it that way.)
      i_fkkmako-mahns = i_fkkmagrp-mahnn.
      i_fkkmako-mstyp = i_fkkmagrp-mstnn.
    ENDIF.

    ADD 1 TO l_mazae.

    REFRESH lt_maze_charge.
* offene Posten, die zur gleichen Mahngruppe gehören, suchen
    first_entry = 'X'.
    LOOP AT i_fkkmavs WHERE mgrpx = i_fkkmagrp-mgrpx
* markierte Posten nicht beachten
                     AND xlmst = space.
      CLEAR i_fkkmaze.
*     Dunning procedure (MAHNV) from DFKKOP                 " Note 1717272
*     should not been copied into FKKMAKO, FKKMAZE
*     if dunning by collection strategy is used
      IF NOT g_flex_dunn_active IS INITIAL.
        CLEAR i_fkkmavs-mahnv.
      ENDIF.                                                " Note 1717272
* Key-Felder aus dem Mahnkopf
* Felder mit gleichen Namen mit unterschiedlichen Bedeutungen
* duerfen nicht sein!
      MOVE-CORRESPONDING i_fkkmako TO i_fkkmaze.            "#EC ENHOK
* Key-Felder aus den Belegen
* Felder mit gleichen Namen mit unterschiedlichen Bedeutungen
* duerfen nicht sein!
      MOVE-CORRESPONDING i_fkkmavs TO i_fkkmaze.            "#EC ENHOK
* Speichere noch in der FKKMAZE,
* was die hoechste aktuelle Teilposition ist.
      CALL FUNCTION 'FKK_MOPUPZ_DETERMINE'
        EXPORTING
          i_opbel  = i_fkkmavs-opbel
          i_opupw  = i_fkkmavs-opupw
          i_opupk  = i_fkkmavs-opupk
          i_opupz  = i_fkkmavs-opupz
          i_xtaus  = i_fkkmavs-xtaus
        IMPORTING
          e_mopupz = i_fkkmaze-mopupz.
* Mahnbetrag
      i_fkkmaze-mbetm = i_fkkmavs-betrw.
      i_fkkmaze-mbeth = i_fkkmavs-betrh.
* Mahnsaldo FKKMAKO wird nur bei nicht informativen Posten erhöht
      IF i_fkkmavs-xinfo = space.
        IF i_fkkmavs-pdunn = 'X'.
          ADD i_fkkmaze-mbetm TO i_fkkmako-msalm.
          ADD i_fkkmaze-mbeth TO i_fkkmako-msalh.
        ENDIF.
      ENDIF.
*     Due date
      i_fkkmaze-faedn = i_fkkmavs-faedn.
*     Dunning level of item
      i_fkkmaze-mahns = i_fkkmavs-mahnn.
      i_fkkmaze-mstyp = i_fkkmavs-mstnn.
      CLEAR i_fkkmaze-mahnn.
*     Determine dunning level of new dunning notice if it has not been
*     given in the grouping structure (see above)
      IF g_flex_dunn_active IS INITIAL.
        IF i_fkkmagrp-mahnn IS INITIAL.
*         Dunning level in header should be highest dunning level of
*         all non-info items. Items with dunning lock do not contribute
*         to dunning level determination.
          IF i_fkkmako-mahns < i_fkkmaze-mahns AND
                     i_fkkmavs-xinfo = space   AND
                     i_fkkmavs-mansp IS INITIAL.
            i_fkkmako-mahns = i_fkkmaze-mahns.
            i_fkkmako-mstyp = i_fkkmaze-mstyp.
          ENDIF.
        ENDIF.
      ENDIF.
* Mahnzeile aufnehmen
      APPEND i_fkkmaze.
      IF single_dunning = space AND i_no_charge_calc = space.
*       The separate dunning line table is needed for
*       charge calculation
        APPEND i_fkkmaze TO lt_maze_charge .
*       (Header line of table was taken)
      ENDIF.
* Nicht obligatorische Gruppierungsfelder auf gemeinsame Werte prüfen
      IF first_entry = 'X'.
        mahnv = i_fkkmavs-mahnv.
        mgrup = i_fkkmavs-mgrup.
        opbuk = i_fkkmavs-opbuk. " OPBUK is always grouping field
        abwma = i_fkkmavs-abwma.
        waers = i_fkkmavs-waers.
        gsber = i_fkkmavs-gsber.
        vkont = i_fkkmavs-vkont.
        gpart = i_fkkmavs-gpart. " Cloud for Utilities: i_fkkmako is empty
        spart = i_fkkmavs-spart.
        vtref_subap(20) = i_fkkmavs-vtref.
        vtref_subap+20  = i_fkkmavs-subap.
        stakz = i_fkkmavs-stakz.
        IF NOT g_flex_dunn_active IS INITIAL.    " Note 1497366
          strat = i_fkkmavs-strat.               " Note 1497366
          step = i_fkkmavs-step_last.
        ENDIF.                                   " Note 1497366
        CLEAR first_entry.
      ELSE.
* Helper variable for VTREF/SUBAP combination:
        DATA l_vtref_subap LIKE vtref_subap.
        l_vtref_subap(20) = i_fkkmavs-vtref.
        l_vtref_subap+20  = i_fkkmavs-subap.
* Fields in the dunning header are filled if the resp. field
* is filled in at least one dunning item and there is no other
* non-initial value:
        PERFORM vergleiche_wert USING:
          mahnv i_fkkmavs-mahnv,
          mgrup i_fkkmavs-mgrup,
          opbuk i_fkkmavs-opbuk, " OPBUK should always be unique
          abwma i_fkkmavs-abwma,
          waers i_fkkmavs-waers,
          gsber i_fkkmavs-gsber,
          vkont i_fkkmavs-vkont,
          gpart i_fkkmavs-gpart, " Cloud for Utilities: i_fkkmako is empty
          spart i_fkkmavs-spart,
          vtref_subap l_vtref_subap,
          stakz i_fkkmavs-stakz.
        IF NOT g_flex_dunn_active IS INITIAL.  " Note 1497366
          PERFORM vergleiche_wert USING:
                strat i_fkkmavs-strat,
                step i_fkkmavs-step_last.
        ENDIF.                                 " Note 1497366
      ENDIF.
    ENDLOOP.
* Mahnkopf aufnehmen (erst nach Zeilen, wegen Mahnbetrag und -Stufe)
    PERFORM uebertrage_wert USING:
      gsber i_fkkmako-gsber,
      mahnv i_fkkmako-mahnv,
      mgrup i_fkkmako-mgrup,
      opbuk i_fkkmako-opbuk,
      abwma i_fkkmako-abwma,
      vkont i_fkkmako-vkont,
      gpart i_fkkmako-gpart, " Cloud for Utilities: i_fkkmako is empty
      spart i_fkkmako-spart,
      stakz i_fkkmako-stakz.
* Strategie for flexible dunning                 " Note 1497366
    IF NOT g_flex_dunn_active IS INITIAL.        " Note 1497366
      PERFORM uebertrage_wert USING:
            strat i_fkkmako-strat,
            step_last i_fkkmako-step.
    ENDIF.                                       " Note 1497366
*    IF i_fkkmako-vtref IS INITIAL.              " Note 1710888
    IF vtref_subap IS NOT INITIAL.               " Note 1710888
      i_fkkmako-vtref = vtref_subap(20).
      i_fkkmako-subap = vtref_subap+20.
    ENDIF.

*   Subtract reductions and calculate RSALM
    LOOP AT i_fkkmared WHERE mgrpx = i_fkkmagrp-mgrpx.
      CLEAR i_fkkmareduct.
      MOVE-CORRESPONDING i_fkkmako  TO i_fkkmareduct.       "#EC ENHOK
      MOVE-CORRESPONDING i_fkkmared TO i_fkkmareduct.       "#EC ENHOK
      SUBTRACT i_fkkmareduct-betrw FROM i_fkkmako-msalm.
      SUBTRACT i_fkkmareduct-betrh FROM i_fkkmako-msalh.
      ADD i_fkkmareduct-betrw TO i_fkkmako-rsalm.
      ADD i_fkkmareduct-betrh TO l_rsalh.
      APPEND i_fkkmareduct.
*     Nicht obligatorische Gruppierungsfelder auf gemeinsame Werte prüfen
      PERFORM vergleiche_wert USING waers i_fkkmared-waers.
    ENDLOOP.

* Mahnkopf aufnehmen (erst nach Zeilen, wegen Mahnbetrag und -Stufe)
    PERFORM uebertrage_wert USING waers i_fkkmako-waers.

* Wenn Waehrung innerhalb der Belege nicht eindeutig ist, wird die
* gesamte Mahnung in Hauswährung erstellt.
    IF i_fkkmako-waers IS INITIAL.
      i_fkkmako-msalm = i_fkkmako-msalh.
      i_fkkmako-rsalm = l_rsalh.
      i_fkkmako-waers = i_fkkmavs-hwaer.
    ENDIF.

* Gebühren, Statistik und Mahnaktivitäten. Eintrag nur bei Mahnlauf
    IF i_extern = space.
*     Nur Mahnungen, bei denen Mahnverfahren und -stufe klar sind:
      IF ( NOT i_fkkmako-mahnv IS INITIAL   AND
           NOT i_fkkmako-mahns IS INITIAL ) OR
           NOT i_fkkmako-step  IS INITIAL.

        IF i_no_charge_calc = space.
*       Jetzt noch die Gebühren ermitteln und in die FKKMAKO schreiben
          IF single_dunning = 'X'.
            PERFORM call_charge_exits TABLES    i_fkkmaze
                                      CHANGING  i_fkkmako.
          ELSE.
            PERFORM call_charge_exits TABLES    lt_maze_charge
                                      CHANGING  i_fkkmako.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.

*   Fill FKKMACTIVITIES
    IF NOT g_flex_dunn_active IS INITIAL.
      "Dunning by collection strategy
      CLEAR lt_tfk047v.
      CALL FUNCTION 'FKK_GET_TFK047U'
        EXPORTING
          i_step     = i_fkkmako-step
        IMPORTING
          et_tfk047v = lt_tfk047v
        EXCEPTIONS
          OTHERS     = 0.

      LOOP AT lt_tfk047v INTO wa_tfk047v.
        CLEAR i_fkkmactivities.
        MOVE-CORRESPONDING i_fkkmako TO i_fkkmactivities.   "#EC ENHOK
        MOVE: wa_tfk047v-akzae TO i_fkkmactivities-akzae,
              wa_tfk047v-ackey TO i_fkkmactivities-ackey.

        CALL FUNCTION 'FKK_GET_TFK047L'
          EXPORTING
            i_ackey   = wa_tfk047v-ackey
          IMPORTING
            e_tfk047l = wa_tfk047l
          EXCEPTIONS
            OTHERS    = 1.
*        User exit derives center, unit and agent.
        IF sy-subrc         IS INITIAL AND
           wa_tfk047l-xunit IS NOT INITIAL.
          CALL FUNCTION 'FKKCLERK_CM_GET_OBJECTIDS_DUNN'
            EXPORTING
              i_fkkmactivities = i_fkkmactivities
              i_fkkmako        = i_fkkmako
            IMPORTING
              e_center         = i_fkkmactivities-center
              e_unit           = i_fkkmactivities-unit
              e_agent          = i_fkkmactivities-agent
            EXCEPTIONS
              error_message    = 1
              OTHERS           = 0.
          IF sy-subrc <> 0.
*           Application log only for mass activities
            IF aktyp IS NOT INITIAL.                               "Note 1397266
              CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
                EXPORTING
                  i_msgty                  = 'W'
                  i_msgid                  = sy-msgid
                  i_msgno                  = sy-msgno
                  i_msgv1                  = sy-msgv1
                  i_msgv2                  = sy-msgv2
                  i_msgv3                  = sy-msgv3
                  i_msgv4                  = sy-msgv4
                  i_probclass_this_message = '4'.
            ELSE.                                                  "Note 1397266
*             Call from non Mass activity (e.g. FP40) - Warning message if required
              MOVE 'W' TO e_fimsg-msgty.
            ENDIF.                                                 "Note 1397266
          ENDIF.
*             Capacity limitation
          IF NOT sf_cap_active-first IS INITIAL.
*               First read
            CLEAR sf_cap_active-first.
*               Capacity limitation active?
            SELECT * FROM tfkcmcap INTO TABLE lt_tfkcmcap UP TO 1 ROWS.
            IF sy-subrc IS INITIAL.
              MOVE 'X' TO sf_cap_active-active.
            ENDIF.
          ENDIF.

          IF sf_cap_active-active IS NOT INITIAL AND
*                No restricted activity found for this header up to now
             i_fkkmako-limited    IS INITIAL.

            CALL FUNCTION 'FKK_GET_TFKCMCAP'
              EXPORTING
                i_ackey   = i_fkkmactivities-ackey
                i_center  = i_fkkmactivities-center
                i_unit    = i_fkkmactivities-unit
                i_agent   = i_fkkmactivities-agent
              EXCEPTIONS
                not_found = 1
                OTHERS    = 2.
            IF sy-subrc IS INITIAL.
              MOVE 'X' TO i_fkkmako-limited.
            ENDIF.
          ENDIF.
        ENDIF.

        APPEND i_fkkmactivities.
      ENDLOOP.

    ELSEIF NOT i_fkkmako-mahns IS INITIAL. "Initial dunning level possible (FS-CD). Do not read customizing with dunning level 00.
      "Dunning by dunning procedure
      CLEAR lt_tfk047m.
      CLEAR lt_tfk047m_actyp.
      CALL FUNCTION 'FKK_GET_TFK047'
        EXPORTING
          i_mahnv   = i_fkkmako-mahnv
          i_mahns   = i_fkkmako-mahns
          i_mabtr   = i_fkkmako-msalm
          i_waers   = i_fkkmako-waers
          i_bonit   = i_fkkmako-bonit
          i_actyp   = '01'
        TABLES
          t_tfk047m = lt_tfk047m_actyp
        EXCEPTIONS
          OTHERS    = 0.
      APPEND LINES OF lt_tfk047m_actyp TO lt_tfk047m.

      IF i_fkkmavs-applk EQ 'V'.
        CLEAR lt_tfk047m_actyp.
        CLEAR i_fkkmactivities. REFRESH i_fkkmactivities." note 3288846
        CALL FUNCTION 'FKK_GET_TFK047'
          EXPORTING
            i_mahnv   = i_fkkmako-mahnv
            i_mahns   = i_fkkmako-mahns
            i_mabtr   = i_fkkmako-msalm
            i_waers   = i_fkkmako-waers
            i_bonit   = i_fkkmako-bonit
            i_actyp   = '02'
          TABLES
            t_tfk047m = lt_tfk047m_actyp
          EXCEPTIONS
            OTHERS    = 0.
        APPEND LINES OF lt_tfk047m_actyp TO lt_tfk047m.
      ENDIF.

      LOOP AT lt_tfk047m INTO wa_tfk047m.
        CLEAR i_fkkmactivities.
        MOVE-CORRESPONDING i_fkkmako TO i_fkkmactivities.   "#EC ENHOK
        MOVE: wa_tfk047m-accnt TO i_fkkmactivities-akzae,
              wa_tfk047m-ackey TO i_fkkmactivities-ackey.

        APPEND i_fkkmactivities.
      ENDLOOP.
    ENDIF.

    IF i_fkkmactivities[] IS INITIAL AND                   "No dunning activity found in tfk047v/tfk047m
       i_fkkmako-xinfo <> 'X'.                             "Exception: XINFO group with initial dunning level (FS-CD) doesn't have dunning activitites.
      DELETE i_fkkmaze     WHERE mazae EQ i_fkkmako-mazae.
      DELETE i_fkkmareduct WHERE mazae EQ i_fkkmako-mazae.

*     Determination of mass activity moved to the front - note 2182222

      IF NOT g_flex_dunn_active IS INITIAL.
*       Application log only for mass activities
        IF aktyp IS NOT INITIAL.
          CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
            EXPORTING
              i_msgty                  = 'E'
              i_msgid                  = '>W'
              i_msgno                  = '013'
              i_msgv1                  = i_fkkmako-step
              i_msgv2                  = ''
              i_msgv3                  = ''
              i_msgv4                  = ''
              i_probclass_this_message = '1'.
        ELSEIF i_extern IS INITIAL AND i_fkkmako-laufi EQ space.
*         Dunning simulation
          MOVE: 'W'            TO e_fimsg-msgty,
                '>W'           TO e_fimsg-msgid,
                '013'          TO e_fimsg-msgno,
                i_fkkmako-step TO e_fimsg-msgv1.
          IF 1 = 2. MESSAGE w013(>w) WITH i_fkkmako-step. ENDIF.
        ENDIF.
      ELSE.
*       Application log only for mass activities
        IF aktyp IS NOT INITIAL.
          CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
            EXPORTING
              i_msgty                  = 'E'
              i_msgid                  = '>3'
              i_msgno                  = '237'
              i_msgv1                  = i_fkkmako-mahnv
              i_msgv2                  = i_fkkmako-mahns
              i_msgv3                  = ''
              i_msgv4                  = ''
              i_probclass_this_message = '1'.
        ELSEIF i_extern IS INITIAL AND i_fkkmako-laufi EQ space.
*         Dunning simulation
          MOVE: 'W'              TO e_fimsg-msgty,
                '>3'             TO e_fimsg-msgid,
                '237'            TO e_fimsg-msgno,
                i_fkkmako-mahnv  TO e_fimsg-msgv1,
                i_fkkmako-mahns  TO e_fimsg-msgv2.
          IF 1 = 2. MESSAGE w237(>3) WITH i_fkkmako-mahnv i_fkkmako-mahns. ENDIF.
        ENDIF.
      ENDIF.
      CONTINUE.
    ENDIF.

    IF i_extern = space.
*       Counter 99 for success
      IF i_fkkmagrp-xinfo = ' '.       "10.12.98 pv
        ADD 1 TO count_dunnings.
      ENDIF.                           "10.12.98 pv
*       Eintrag für Mahnstatistik festhalten
      CALL FUNCTION 'FKK_DUNNING_STAT_ENTRY_SET'
        EXPORTING
          i_fkkmako = i_fkkmako.
    ENDIF.

* make sure colocation group (Scale out) is set for each FKKMAKO, depending on FKKMAKO-GPART
    IF i_fkkmako-cologrp IS INITIAL.
      CALL FUNCTION 'FKK_SCALE_OUT_CALC_GRP_BP'
        EXPORTING
          i_gpart   = i_fkkmako-gpart
          i_comp    = 'FICAM'
        IMPORTING
          e_cologrp = i_fkkmako-cologrp.
    ENDIF.

    APPEND i_fkkmako.

* An der Stelle muß nochmal geprüft werden, ob das VKONT in der
* FKKMAKO sitzt, wenn nicht wird ein entsprechendes Kennzeichen
* aufgenommen
* Achtung: In der internen Tabelle können auch Mahnungen zu anderen
* Geschäftspartnern liegen!!!
* (Aber: Wenn VKONT nicht eindeutig, ist MAZAE fuer Gpart eindeutig)
    IF vkont IS INITIAL.
      LOOP AT i_fkkmaze
        WHERE gpart = i_fkkmako-gpart
          AND mazae = i_fkkmako-mazae.
        i_fkkmaze-xmvkt = 'X'.
*       clear i_fkkmaze-vkont. "Achtung: Test, muß wieder rausfliegen
        MODIFY i_fkkmaze.
      ENDLOOP.
    ENDIF.

  ENDLOOP.


ENDFUNCTION.
