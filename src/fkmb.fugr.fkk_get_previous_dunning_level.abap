FUNCTION fkk_get_previous_dunning_level.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FKKMAVS) TYPE  FKKMAVS OPTIONAL
*"     REFERENCE(I_FKKOP) TYPE  FKKOP OPTIONAL
*"     REFERENCE(I_SORTED) TYPE  XFELD OPTIONAL
*"     REFERENCE(I_CHECK_OPSTA) TYPE  BOOLE-BOOLE DEFAULT SPACE
*"     REFERENCE(T_FKKMAZE_SORT) TYPE  FKKMAZE_SORT OPTIONAL
*"  EXPORTING
*"     REFERENCE(E_MAHNS) TYPE  FKKMAZE-MAHNS
*"     REFERENCE(E_MAHNN) TYPE  FKKMAZE-MAHNN
*"     REFERENCE(E_MSTYP) TYPE  FKKMAZE-MSTYP
*"     REFERENCE(E_MAHND) TYPE  FKKMAZE-AUSDT
*"     REFERENCE(E_ITEM_FOUND) TYPE  XFELD
*"     REFERENCE(E_STEP_LAST) TYPE  STEP_CM_KK
*"     REFERENCE(E_STRAT_LAST) TYPE  STRAT_CM_KK
*"     REFERENCE(E_ITEMGRP_LAST) TYPE  ITEMGRP_CM_KK
*"     REFERENCE(E_GRPFIELD_LAST) TYPE  GRPFIELD_CM_KK
*"     REFERENCE(E_DEBT_SET_LAST) TYPE  DCM_DEBT_SET_NUMBER_KK
*"  TABLES
*"      XT_FKKMAZE STRUCTURE  FKKMAZE
*"      XT_FKKMAKO STRUCTURE  FKKMAKO OPTIONAL
*"  EXCEPTIONS
*"      PARAMETER_MISSING
*"----------------------------------------------------------------------

  FIELD-SYMBOLS: <xt_fkkmaze> LIKE LINE OF xt_fkkmaze.    " Note 1590874
  DATA r_mahnv TYPE fkkr_mahnv.
  DATA rt_mahnv TYPE fkk_rt_mahnv.

  DATA: l_f_fkkop TYPE fkkop_struc.
  DATA: l_sav_fkkmaze TYPE fkkmaze.                       " Note 2129902

  IF NOT i_fkkmavs IS INITIAL.
    MOVE-CORRESPONDING i_fkkmavs TO l_f_fkkop.              "#EC ENHOK
* check, whether the dunning procedure allows to get dunning level
* depending on dunnings from other dunning procedure
    IF g_flex_dunn_active IS INITIAL.
      PERFORM read_tfk047a USING i_fkkmavs-mahnv.
      REFRESH rt_mahnv.
      CLEAR rt_mahnv.   " No selections for dunning procedure
      IF tfk047a-xdlod = 'X'.
        CLEAR r_mahnv.
        r_mahnv-sign = 'I'.
        r_mahnv-option = 'EQ'.
        r_mahnv-low = i_fkkmavs-mahnv.
        APPEND r_mahnv TO rt_mahnv.
      ENDIF.
    ENDIF.

  ELSEIF NOT i_fkkop IS INITIAL.
    IF NOT i_check_opsta IS INITIAL AND
           i_fkkop-opupz IS INITIAL AND
           i_fkkop-opsta IS INITIAL AND
           i_fkkop-betrw > 0.                   " Note 1053083
      EXIT.
    ENDIF.
    MOVE-CORRESPONDING i_fkkop   TO l_f_fkkop.              "#EC ENHOK

  ELSE.
    MESSAGE e017(>3) WITH 'I_FKKMAVS' 'I_FKKOP' '' '' RAISING parameter_missing.
  ENDIF.


  IF NOT l_f_fkkop-orupz IS INITIAL.
* New documents (as of 4.72) and OPUPZ <> 000
*   Read subitems hierarchy for dunning level determination.
    PERFORM dunning_level_by_hierarchy TABLES    xt_fkkmaze
                                                 xt_fkkmako
                                                 rt_mahnv
                                       USING     l_f_fkkop
                                       CHANGING  e_mahns
                                                 e_mahnn
                                                 e_mstyp
                                                 e_mahnd
                                                 e_item_found
                                                 e_step_last
                                                 e_strat_last
                                                 e_itemgrp_last
                                                 e_grpfield_last
                                                 e_debt_set_last.
  ELSE.
    IF I_SORTED = 'X' AND T_FKKMAZE_SORT[] IS NOT INITIAL.
* ORUPZ not filled => use only MOPUPZ (old logic if MOPUPZ is initial).
    IF l_f_fkkop-augbl IS INITIAL.
*     ersten Eintrag in der Mahnhistorie fuer diesen Posten suchen.
*     Da Historie absteigend nach Mahndat sortiert ist, erhält man
*     den Satz der letzten Mahnung.
*     (Nehme hier einen LOOP statt READ, weil ich sonst keine Ranges
*     und keine Ungleichheitszeichen verwenden kann.)
        LOOP AT T_FKKMAZE_SORT ASSIGNING <xt_fkkmaze>                      " >> Note 2129902
                           WHERE opbel =  l_f_fkkop-opbel AND
                                 opupw =  l_f_fkkop-opupw AND
                                 opupk =  l_f_fkkop-opupk AND
                                 xinfo = space .
          IF ( <xt_fkkmaze>-mahnv IN rt_mahnv AND
              <xt_fkkmaze>-opupz =  l_f_fkkop-opupz ) OR
* MOPUPZ not SPACE: sub-item was created after dunning => considered as dunned
            ( <xt_fkkmaze>-mahnv IN rt_mahnv AND
              <xt_fkkmaze>-mopupz <  l_f_fkkop-opupz AND
              <xt_fkkmaze>-mopupz NE space ) OR
* Same currency: check amount (amount check only for old dunning notice (MOPUPZ = SPACE)
            ( <xt_fkkmaze>-mahnv IN rt_mahnv AND
              <xt_fkkmaze>-opupz  < l_f_fkkop-opupz AND
              <xt_fkkmaze>-mopupz = space AND
              <xt_fkkmaze>-waers  = l_f_fkkop-waers AND
              <xt_fkkmaze>-mbetm >  l_f_fkkop-betrw ) OR
* Special case: items have been converted to other currency
* (with FUNCTION 'EWU_FICA_ITEMS_CONVERT_CURR')
            ( <xt_fkkmaze>-mahnv IN rt_mahnv AND
              <xt_fkkmaze>-opupz  < l_f_fkkop-opupz AND
              <xt_fkkmaze>-mopupz = space AND
              <xt_fkkmaze>-waers <> l_f_fkkop-waers ).
* The internal table is not sorted by AUSDT now - we have to find the newest AUSDT
            IF <xt_fkkmaze>-ausdt  > l_sav_fkkmaze-ausdt.
              l_sav_fkkmaze =  <xt_fkkmaze>.
            ELSEIF <xt_fkkmaze>-ausdt  = l_sav_fkkmaze-ausdt AND
              <xt_fkkmaze>-ausdt IS NOT INITIAL.
              IF <xt_fkkmaze>-mahns > l_sav_fkkmaze-mahns.
                l_sav_fkkmaze =  <xt_fkkmaze>.
              ENDIF.
            ENDIF.
          ENDIF.
        ENDLOOP.

* Additional receivables: amount '0' if not considered for balance
* Check is only possible if i_fkkmavs is used (field PDUNN)
        IF NOT sy-subrc        IS INITIAL AND
           NOT i_fkkmavs       IS INITIAL AND
               i_fkkmavs-pdunn IS INITIAL.
          LOOP AT t_fkkmaze_sort ASSIGNING <xt_fkkmaze>
                             WHERE opbel =  i_fkkmavs-opbel AND
                                   opupw =  i_fkkmavs-opupw AND
                                   opupk =  i_fkkmavs-opupk AND
                                   opupz <  i_fkkmavs-opupz AND
                                   mopupz = space           AND
                                   mahnv IN rt_mahnv        AND
                                   xinfo =  space           AND
                                   mbetm IS INITIAL            .
* The internal table is not sorted by AUSDT now - we have to find the newest AUSDT
            IF <xt_fkkmaze>-ausdt  > l_sav_fkkmaze-ausdt.
              l_sav_fkkmaze =  <xt_fkkmaze>.
            ELSEIF <xt_fkkmaze>-ausdt  = l_sav_fkkmaze-ausdt AND
              <xt_fkkmaze>-ausdt IS NOT INITIAL.
              IF <xt_fkkmaze>-mahns > l_sav_fkkmaze-mahns.
                l_sav_fkkmaze =  <xt_fkkmaze>.
              ENDIF.
            ENDIF.
          ENDLOOP.
        ENDIF.

      ELSE.
* Document cleared => calculate dunning level only if it's certain
* that the sub-item was dunned.
        LOOP AT t_fkkmaze_sort ASSIGNING <xt_fkkmaze>
                           WHERE   opbel =  l_f_fkkop-opbel AND
                                   opupw =  l_f_fkkop-opupw AND
                                   opupk =  l_f_fkkop-opupk AND
                                   xinfo = space.
          IF ( <xt_fkkmaze>-mahnv IN rt_mahnv AND
              <xt_fkkmaze>-opupz =  l_f_fkkop-opupz ) OR
* MOPUPZ not SPACE: sub-item was created after dunning => considered as dunned
            ( <xt_fkkmaze>-mahnv IN rt_mahnv AND
              <xt_fkkmaze>-mopupz <  l_f_fkkop-opupz AND
              <xt_fkkmaze>-mopupz NE space ).
* The internal table is not sorted by AUSDT now - we have to find the newest AUSDT
            IF <xt_fkkmaze>-ausdt  > l_sav_fkkmaze-ausdt.
              l_sav_fkkmaze =  <xt_fkkmaze>.
            ELSEIF <xt_fkkmaze>-ausdt  = l_sav_fkkmaze-ausdt AND
              <xt_fkkmaze>-ausdt IS NOT INITIAL.
              IF <xt_fkkmaze>-mahns > l_sav_fkkmaze-mahns.
                l_sav_fkkmaze =  <xt_fkkmaze>.
              ENDIF.
            ENDIF.
          ENDIF.
        ENDLOOP.
      ENDIF.
    ELSE.                                                                  " << Note 2129902
*   Loop at non-sorted table
* ORUPZ not filled => use only MOPUPZ (old logic if MOPUPZ is initial).
      IF l_f_fkkop-augbl IS INITIAL.
*     ersten Eintrag in der Mahnhistorie fuer diesen Posten suchen.
*     Da Historie absteigend nach Mahndat sortiert ist, erhält man
*     den Satz der letzten Mahnung.
*     (Nehme hier einen LOOP statt READ, weil ich sonst keine Ranges
*     und keine Ungleichheitszeichen verwenden kann.)
        LOOP AT xt_fkkmaze INTO l_sav_fkkmaze
                           WHERE ( opbel =  l_f_fkkop-opbel AND
                                 opupw =  l_f_fkkop-opupw AND
                                 opupk =  l_f_fkkop-opupk AND
                                 opupz =  l_f_fkkop-opupz AND
                                 mahnv IN rt_mahnv        AND
                                 xinfo = space                ) OR
* MOPUPZ not SPACE: sub-item was created after dunning => considered as dunned
                               ( opbel =  l_f_fkkop-opbel AND
                                 opupw =  l_f_fkkop-opupw AND
                                 opupk =  l_f_fkkop-opupk AND
                                mopupz <  l_f_fkkop-opupz AND
                                mopupz NE space           AND
                                mahnv  IN rt_mahnv        AND
                                xinfo  =  space               ) OR
* Same currency: check amount (amount check only for old dunning notice (MOPUPZ = SPACE)
                               ( opbel =  l_f_fkkop-opbel AND
                                 opupw =  l_f_fkkop-opupw AND
                                 opupk =  l_f_fkkop-opupk AND
                                 opupz <  l_f_fkkop-opupz AND
                                 mopupz =  space          AND
                                 mahnv IN rt_mahnv        AND
                                 xinfo =  space           AND
                                 waers =  l_f_fkkop-waers AND
                                 mbetm >  l_f_fkkop-betrw     ) OR
* Special case: items have been converted to other currency
* (with FUNCTION 'EWU_FICA_ITEMS_CONVERT_CURR')
                               ( opbel =  l_f_fkkop-opbel AND
                                 opupw =  l_f_fkkop-opupw AND
                                 opupk =  l_f_fkkop-opupk AND
                                 opupz <  l_f_fkkop-opupz AND
                                 mopupz =  space          AND
                                 mahnv IN rt_mahnv        AND
                                 xinfo =  space           AND
                                 waers <> l_f_fkkop-waers    ).
          EXIT.   " Take first entry. Exit immediately from LOOP.
      ENDLOOP.

* Additional receivables: amount '0' if not considered for balance
* Check is only possible if i_fkkmavs is used (field PDUNN)
      IF NOT sy-subrc        IS INITIAL AND
         NOT i_fkkmavs       IS INITIAL AND
             i_fkkmavs-pdunn IS INITIAL.
          LOOP AT xt_fkkmaze INTO l_sav_fkkmaze
                           WHERE opbel =  i_fkkmavs-opbel AND
                                 opupw =  i_fkkmavs-opupw AND
                                 opupk =  i_fkkmavs-opupk AND
                                 opupz <  i_fkkmavs-opupz AND
                                 mopupz = space           AND
                                 mahnv IN rt_mahnv        AND
                                 xinfo =  space           AND
                                 mbetm IS INITIAL            .
            EXIT.
        ENDLOOP.
      ENDIF.

    ELSE.
* Document cleared => calculate dunning level only if it's certain
* that the sub-item was dunned.
        LOOP AT xt_fkkmaze INTO l_sav_fkkmaze
                         WHERE ( opbel =  l_f_fkkop-opbel AND
                                 opupw =  l_f_fkkop-opupw AND
                                 opupk =  l_f_fkkop-opupk AND
                                 opupz =  l_f_fkkop-opupz AND
                                 mahnv IN rt_mahnv        AND
                                 xinfo = space                ) OR
* MOPUPZ not SPACE: sub-item was created after dunning => considered as dunned
                               ( opbel =  l_f_fkkop-opbel AND
                                 opupw =  l_f_fkkop-opupw AND
                                 opupk =  l_f_fkkop-opupk AND
                                mopupz <  l_f_fkkop-opupz AND
                                mopupz NE space           AND
                                mahnv  IN rt_mahnv        AND
                                xinfo  =  space               ).
          EXIT.
        ENDLOOP.
      ENDIF.
    ENDIF.

    CHECK sy-subrc = 0 AND l_sav_fkkmaze IS NOT INITIAL.              " Note 2129902

    IF l_sav_fkkmaze-mahnv IS INITIAL.
*   Dunned item from flexible dunning. Get collection step.
      READ TABLE xt_fkkmako WITH KEY laufd = l_sav_fkkmaze-laufd
                                     laufi = l_sav_fkkmaze-laufi
                                     gpart = l_sav_fkkmaze-gpart
                                     vkont = l_sav_fkkmaze-vkont   " Note 3363198
                                     mazae = l_sav_fkkmaze-mazae.
      IF sy-subrc IS INITIAL.
        MOVE: xt_fkkmako-step     TO e_step_last,
              xt_fkkmako-strat    TO e_strat_last,
              xt_fkkmako-itemgrp  TO e_itemgrp_last,
              xt_fkkmako-grpfield TO e_grpfield_last,
              xt_fkkmako-debt_set_number TO e_debt_set_last.
      ENDIF.
    ENDIF.
    e_mahns = l_sav_fkkmaze-mahns.                                     " Note 2129902
    e_mahnn = l_sav_fkkmaze-mahnn.
    e_mstyp = l_sav_fkkmaze-mstyp.
    e_mahnd = l_sav_fkkmaze-ausdt.
    xt_fkkmaze = l_sav_fkkmaze.                "Note 1648945           " Note 2129902
    e_item_found = 'X'.

  ENDIF.

ENDFUNCTION.
