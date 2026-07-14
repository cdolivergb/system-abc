FUNCTION fkk_create_dunning_data.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(X_GPART) LIKE  DFKKCRH-GPART
*"     REFERENCE(X_BONMA) LIKE  DFKKCRH-BONMA OPTIONAL
*"     REFERENCE(X_BONVH) LIKE  DFKKCRH-BONVH OPTIONAL
*"     REFERENCE(X_BMADT) LIKE  DFKKCRH-BMADT OPTIONAL
*"     REFERENCE(X_DATUM) LIKE  FKKMAKO-AUSDT DEFAULT SY-DATUM
*"     REFERENCE(X_MDRKD) LIKE  FKKMAKO-MDRKD DEFAULT SY-DATUM
*"     REFERENCE(X_CALLID) TYPE  C OPTIONAL
*"     REFERENCE(X_FRDAT) LIKE  FKKMAKO-FRDAT OPTIONAL
*"     REFERENCE(X_MG1BL) TYPE  FKKMAKO-MG1BL OPTIONAL
*"     REFERENCE(X_MGE1M) TYPE  FKKMAKO-MGE1M OPTIONAL
*"     REFERENCE(X_MG2BL) TYPE  FKKMAKO-MG2BL OPTIONAL
*"     REFERENCE(X_MGE2M) TYPE  FKKMAKO-MGE2M OPTIONAL
*"     REFERENCE(X_MG3BL) TYPE  FKKMAKO-MG3BL OPTIONAL
*"     REFERENCE(X_MGE3M) TYPE  FKKMAKO-MGE3M OPTIONAL
*"     REFERENCE(X_MIBEL) TYPE  FKKMAKO-MIBEL OPTIONAL
*"     REFERENCE(X_MINTM) TYPE  FKKMAKO-MINTM OPTIONAL
*"     REFERENCE(X_STEP) TYPE  FKKMAKO-STEP OPTIONAL
*"     REFERENCE(X_NEXDT) TYPE  FKKMAKO-NEXDT OPTIONAL
*"     VALUE(X_WITHOUT_UPDATE) TYPE  XFELD OPTIONAL
*"  TABLES
*"      XT_FKKMAKO STRUCTURE  FKKMAKO OPTIONAL
*"      XT_FKKMAZE STRUCTURE  FKKMAZE OPTIONAL
*"      XT_FKKMAVS STRUCTURE  FKKMAVS
*"      YT_FKKMAKO STRUCTURE  FKKMAKO
*"      YT_FKKMAZE STRUCTURE  FKKMAZE
*"----------------------------------------------------------------------

  DATA: h_kjahr LIKE dfkkcrh-kjahr.
  DATA: h_fkkcrh LIKE dfkkcrh.
  DATA: lt_dfkkcrh TYPE dfkkcrh_t.
  DATA: h_insupd(1).

  DATA: t_fkkmagrp LIKE fkkmagrp OCCURS 0 WITH HEADER LINE.
  DATA: t_fkkmako  LIKE fkkmako  OCCURS 0 WITH HEADER LINE.

  DATA: l_tfk047b TYPE tfk047b,
        l_tfk047u TYPE tfk047u.

  DATA: l_waers TYPE waers_kk,
        l_days  TYPE i,
        l_mgrpx LIKE fkkmagrp-mgrpx VALUE 1.

  DATA: xt_fkkmavs_orig TYPE TABLE OF fkkmavs.
  " Note 2418997
  FIELD-SYMBOLS: <f_fkkmaze> LIKE LINE OF yt_fkkmaze,
                 <f_fkkmako> LIKE LINE OF yt_fkkmako,
                 <f_fkkmavs> LIKE LINE OF xt_fkkmavs.        " Note 2418997

*27.07.00 >>>>
*------------------------------------------------------------*
* In parallel runs it could happen that one business partner *
* is processed two times. To avoid duplicate key errors, we  *
* define a unique LAUFI for each run. We chose small letters *
* which cannot be produced by the standard dunning run and   *
* add a unique number for each job.                          *
*------------------------------------------------------------*

  STATICS h_laufi LIKE fkkmako-laufi.
  DATA h_laufi_counter(3) TYPE n.

  IF h_laufi IS INITIAL.
    CASE x_callid.
      WHEN space.
        h_laufi = '&MI001'. "migration
      WHEN '1'.
        h_laufi = '&TR001'. "transfer items
      WHEN OTHERS.
        h_laufi = '&UN001'. "undefined caller
    ENDCASE.
    h_laufi_counter = '001'.
    DO.
      CALL FUNCTION 'ENQUEUE_EFKKMAKO2'
        EXPORTING
          mode_fkkmako   = 'E'
          mandt          = sy-mandt
          laufd          = x_datum
          laufi          = h_laufi
          gpart          = space
          vkont          = space
          mazae          = '000001'
        EXCEPTIONS
          foreign_lock   = 1
          system_failure = 2
          OTHERS         = 3.
      IF sy-subrc = 0.
        EXIT.
      ENDIF.
      ADD 1 TO h_laufi_counter.
      h_laufi+3 = h_laufi_counter.
    ENDDO.
  ENDIF.
*27.07.00 <<<<


* Übernahme der Bonitätswerte
  IF NOT x_bonma IS INITIAL.
    h_kjahr = sy-datum(4).

    CALL FUNCTION 'FKK_DB_DFKKCRH_FOR_GPART'
      EXPORTING
        i_gpart   = x_gpart
        i_kjahr   = h_kjahr
        i_xsingle = 'X'
      IMPORTING
        e_fkkcrh  = h_fkkcrh
      EXCEPTIONS
        not_found = 1
        OTHERS    = 2.
    IF sy-subrc = 0.
      h_insupd = 'U'.
    ELSE.
      h_insupd = 'I'.
      CLEAR h_fkkcrh.
      h_fkkcrh-gpart = x_gpart.
      h_fkkcrh-kjahr = h_kjahr.
    ENDIF.
    h_fkkcrh-bonma = x_bonma.
    h_fkkcrh-bonvh = x_bonvh.
    IF x_bmadt IS INITIAL.
      h_fkkcrh-bmadt = x_datum.
    ELSE.
      h_fkkcrh-bmadt = x_bmadt.
    ENDIF.
    IF x_without_update IS INITIAL.
      APPEND h_fkkcrh TO lt_dfkkcrh.
      IF h_insupd = 'I'.
        CALL FUNCTION 'FKK_DB_DFKKCRH_INSERT'
          TABLES
            t_dfkkcrh = lt_dfkkcrh[].
      ELSE.
        CALL FUNCTION 'FKK_DB_DFKKCRH_UPD'
          TABLES
            t_dfkkcrh = lt_dfkkcrh[].
      ENDIF.
    ENDIF.
  ENDIF.

* Es wird genau eine Mahngruppe erzeugt, in der alle Mahnzeilen
* Platz finden
  DESCRIBE TABLE xt_fkkmavs.
  IF sy-tfill > 0.

    REFRESH t_fkkmagrp.
    CLEAR t_fkkmagrp.

    IF lines( xt_fkkmako ) NE 0.                                   ">> Note 2418997
      MOVE xt_fkkmavs[] TO xt_fkkmavs_orig[].
      REFRESH xt_fkkmavs.
      LOOP AT xt_fkkmako ASSIGNING <f_fkkmako>.
        CLEAR t_fkkmagrp.
        MOVE-CORRESPONDING <f_fkkmako> TO t_fkkmagrp.
        t_fkkmagrp-gpart = x_gpart.
        t_fkkmagrp-mgrpx = l_mgrpx.
*        COLLECT t_fkkmagrp.
        APPEND t_fkkmagrp.                             "Note 2634625

        LOOP AT xt_fkkmaze ASSIGNING <f_fkkmaze>
             WHERE laufd = <f_fkkmako>-laufd
               AND laufi = <f_fkkmako>-laufi
               AND gpart = <f_fkkmako>-gpart
               AND mazae = <f_fkkmako>-mazae.
          READ TABLE xt_fkkmavs_orig INTO xt_fkkmavs
              WITH KEY opbel   = <f_fkkmaze>-opbel
                       opupw   = <f_fkkmaze>-opupw
                       opupk   = <f_fkkmaze>-opupk
                       opupz   = <f_fkkmaze>-opupz.
          IF sy-subrc EQ 0.
            MOVE-CORRESPONDING <f_fkkmaze> TO xt_fkkmavs.
            xt_fkkmavs-mgrpx = l_mgrpx.
            APPEND xt_fkkmavs.
          ENDIF.
        ENDLOOP.
        l_mgrpx = l_mgrpx + 1.
      ENDLOOP.
    ELSE.
      "<< Note 2418997
      LOOP AT xt_fkkmavs ASSIGNING <f_fkkmavs>.

        IF <f_fkkmavs>-gpart IS INITIAL.
          <f_fkkmavs>-gpart = x_gpart.
        ENDIF.

*        t_fkkmagrp-gpart = x_gpart.
        MOVE: <f_fkkmavs>-gpart TO t_fkkmagrp-gpart,
              <f_fkkmavs>-vkontgrp TO t_fkkmagrp-vkontgrp,
              <f_fkkmavs>-vtrefgrp TO t_fkkmagrp-vtrefgrp,
              <f_fkkmavs>-grpfield TO t_fkkmagrp-grpfield,
              <f_fkkmavs>-itemgrp  TO t_fkkmagrp-itemgrp,
*       Strategy is unique within one master data group.
*       Fill fkkmagrp-strat for BRF.
              <f_fkkmavs>-strat   TO t_fkkmagrp-strat,
              <f_fkkmavs>-step_last TO t_fkkmagrp-step.

*       "/ Company code and main account
        PERFORM determine_vknt1_stdbk TABLES   xt_fkkmavs
                                      CHANGING t_fkkmagrp-vknt1
                                               t_fkkmagrp-stdbk.

        <f_fkkmavs>-mgrpx = t_fkkmagrp-mgrpx.

        IF <f_fkkmavs>-mahnn = '00'.
          <f_fkkmavs>-mahnn = <f_fkkmavs>-mahns.
        ENDIF.

        IF NOT <f_fkkmavs>-mahnv IS INITIAL. " Dunning with dunning procedure

          PERFORM read_tfk047b USING <f_fkkmavs>-mahnv
                                     <f_fkkmavs>-mahnn
                            CHANGING l_tfk047b.
          IF sy-subrc = 0.
            <f_fkkmavs>-mstnn = l_tfk047b-mstyp.
          ENDIF.

        ELSEIF NOT <f_fkkmavs>-strat IS INITIAL. " Dunning with collections strategy

          MOVE 'X' TO g_flex_dunn_active.

          CALL FUNCTION 'FKK_GET_TFK047U'
            EXPORTING
              i_step          = <f_fkkmavs>-step_last
            IMPORTING
              e_tfk047u       = l_tfk047u
            EXCEPTIONS
              not_found       = 1
              parameter_error = 2
              OTHERS          = 3.

          IF sy-subrc EQ 0.

            IF l_tfk047u-xmfac = 'X' AND NOT l_tfk047u-intrv IS INITIAL.
              MOVE l_tfk047u-intrv TO l_days.

              CALL FUNCTION 'FKK_ADD_WORKINGDAY'
                EXPORTING
                  i_date      = x_datum
                  i_days      = l_days
                  i_calendar1 = l_tfk047u-mfcid
                IMPORTING
                  e_date      = t_fkkmagrp-nexdt.
            ELSE.
              t_fkkmagrp-nexdt = x_datum + l_tfk047u-intrv.
            ENDIF.

            IF l_tfk047u-frist > 0.
              CALL FUNCTION 'FKK_DUNN_GET_DUE_DATE'
                EXPORTING
                  x_ausdt         = x_datum
                  if_tfk047u      = l_tfk047u
                IMPORTING
                  y_frdat         = t_fkkmagrp-frdat
                EXCEPTIONS
                  no_fac_id       = 1
                  no_fac_date     = 2
                  parameter_error = 3
                  error_message   = 4
                  OTHERS          = 5.
              IF sy-subrc <> 0.
                CLEAR t_fkkmagrp-frdat.
              ENDIF.
            ENDIF.

* Collection success
            IF NOT l_tfk047u-xdsuc IS INITIAL.
              t_fkkmagrp-scdst = '1'.
              IF NOT t_fkkmagrp-frdat IS INITIAL.
                t_fkkmagrp-sucdt = t_fkkmagrp-frdat + 7.
              ELSE.
                t_fkkmagrp-sucdt = x_datum + 14.
              ENDIF.
            ENDIF.

          ENDIF.

        ENDIF.

        READ TABLE t_fkkmagrp WITH KEY gpart = t_fkkmagrp-gpart
                            vkontgrp = t_fkkmagrp-vkontgrp
                            vtrefgrp = t_fkkmagrp-vtrefgrp
                            grpfield = t_fkkmagrp-grpfield
                            itemgrp = t_fkkmagrp-itemgrp.

        IF NOT sy-subrc IS INITIAL.

          APPEND t_fkkmagrp.
          MOVE sy-tabix TO i_fkkmagrp-mgrpx.
          MODIFY i_fkkmagrp INDEX sy-tabix.

        ENDIF.

        CLEAR <f_fkkmavs>-xinfo.

      ENDLOOP.

    ENDIF.

    REFRESH t_fkkmako.                 "!!!
    CALL FUNCTION 'FKK_DB_FKKMAKO_FOR_GPART'
      EXPORTING
        x_laufd    = x_datum
        x_laufi    = h_laufi
        x_gpart    = x_gpart
      TABLES
        yt_fkkmako = t_fkkmako
      EXCEPTIONS
        OTHERS     = 0.


    CALL FUNCTION 'FKK_DETERMINE_DUNNING_HISTORY'
      EXPORTING
        i_laufd       = x_datum
        i_laufi       = h_laufi
        i_ausdt       = x_datum
        i_extern      = 'X'
      TABLES
        i_fkkmako_old = t_fkkmako
        i_fkkmavs     = xt_fkkmavs
        i_fkkmagrp    = t_fkkmagrp
        i_fkkmako     = yt_fkkmako
        i_fkkmaze     = yt_fkkmaze
      EXCEPTIONS
        OTHERS        = 0.

*   Determine currency
    LOOP AT yt_fkkmaze WHERE NOT waers IS INITIAL.
      IF l_waers IS INITIAL.
        MOVE yt_fkkmaze-waers TO l_waers.
      ENDIF.
      IF yt_fkkmaze-waers NE l_waers.
        CLEAR l_waers.
*       Currency not unique -> OPBUK currency should be determined
        EXIT.
      ENDIF.
    ENDLOOP.

* Bei Übernahme von Mahnstufen wird gleich das Druckdatum gesetzt
* Das Zahlungsziel wird auch übernommen.
    LOOP AT yt_fkkmako ASSIGNING <f_fkkmako>.                   ">> Note 2418997
      IF x_callid EQ '1'.
        <f_fkkmako>-mdrkd = x_mdrkd.
      ELSE.
        <f_fkkmako>-mdrkd = x_datum.
      ENDIF.
      <f_fkkmako>-waers = l_waers.
*     If onlz one FKKMAKO is provided, take over the values from
*     single parameters. Otherwise are the charges and interests
*     not transferred
      IF lines( xt_fkkmako ) < 2.
        <f_fkkmako>-frdat = x_frdat.
        <f_fkkmako>-mg1bl = x_mg1bl.
        <f_fkkmako>-mge1m = x_mge1m.
        <f_fkkmako>-mg2bl = x_mg2bl.
        <f_fkkmako>-mge2m = x_mge2m.
        <f_fkkmako>-mg3bl = x_mg3bl.
        <f_fkkmako>-mge3m = x_mge3m.
        <f_fkkmako>-mibel = x_mibel.
        <f_fkkmako>-mintm = x_mintm.
      ENDIF.                                                    "<< Note 2418997
    ENDLOOP.

    LOOP AT yt_fkkmaze ASSIGNING <f_fkkmaze>.                   " Note 2418997
* falls ein transferierter Posten erneut transferiert wird, wird
* auch ein Druckdatum auf Position benötigt
      IF x_callid EQ '1'.
        <f_fkkmaze>-mdrkd = x_mdrkd.                            " Note 2418997
      ELSE.
        <f_fkkmaze>-mdrkd = x_datum.                            " Note 2418997
      ENDIF.
    ENDLOOP.

  ENDIF.

ENDFUNCTION.
