FUNCTION fkk_edit_dunning_history.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(I_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     REFERENCE(I_FKKMAZE) LIKE  FKKMAZE STRUCTURE  FKKMAZE
*"     VALUE(I_XDISPLAY) TYPE  C DEFAULT SPACE
*"     REFERENCE(I_XNOPUPUP) TYPE  C DEFAULT SPACE
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"----------------------------------------------------------------------

  FIELD-SYMBOLS: <l_f_dfkkop> LIKE dfkkop.
  DATA: l_augst LIKE dfkkop-augst,
        l_whgrp LIKE dfkkop-whgrp,
        l_augbl LIKE dfkkopw-augbl,
        l_betrw LIKE dfkkop-betrw,
        l_mbetm LIKE fkkmaze-mbetm.
  DATA: l_f_fkkmaze LIKE fkkmaze.

  fkkmako        = i_fkkmako.
  fkkmaze        = i_fkkmaze.

* Fill global table
* (The content of GT_FKKMAZE may be changed during
* screen processing (namely SAVE function))
  gt_fkkmaze[] = t_fkkmaze[].

* Checks if it is useful to set the next dunning level
* Look if item is in a cancelled dunning notice:
  IF fkkmaze-xmsto = 'X'.
*   Dunning notice is cancelled.
    MESSAGE i420(>3).
    EXIT.
  ELSEIF i_fkkmako-step IS NOT INITIAL.
    MESSAGE i040(>w).
    EXIT.
  ELSE.
*   Dunning notice is not cancelled. Further checks neccessary.
*   Look if item is cleared:
    SELECT SINGLE augst betrw FROM dfkkop INTO (l_augst, l_betrw) WHERE
           opbel = fkkmaze-opbel AND opupw = fkkmaze-opupw AND
           opupk = fkkmaze-opupk AND opupz = fkkmaze-opupz.
    IF sy-subrc <> 0.
*     "/ Check repetition as well
      SELECT SINGLE whgrp FROM dfkkop INTO l_whgrp WHERE
                opbel = fkkmaze-opbel AND opupw = '000' AND
                opupk = fkkmaze-opupk AND opupz = fkkmaze-opupz.
      IF sy-subrc = 0.
        SELECT SINGLE augbl FROM dfkkopw INTO l_augbl WHERE
                opbel = fkkmaze-opbel AND whgrp = l_whgrp AND
                opupw = fkkmaze-opupw.
        IF NOT l_augbl IS INITIAL.
*       For a cleared item new dunning level can not be set:
          MESSAGE i421(>3).
          EXIT.
        ENDIF.
      ENDIF.
    ENDIF.
    IF l_augst = '9'.
      IF fkkmaze-mbetm = l_betrw.
*       For a cleared item new dunning level can not be set:
        MESSAGE i421(>3).
        EXIT.
      ELSE.
*       Dunned position has been splitted - check, if there is
*       any other open position.
        SELECT SINGLE augst FROM dfkkop INTO l_augst WHERE
           opbel = fkkmaze-opbel AND opupw = fkkmaze-opupw AND
           opupk = fkkmaze-opupk AND augst <> '9'.
        IF sy-subrc <> 0.
*         For a cleared item new dunning level can not be set:
          MESSAGE i421(>3).
          EXIT.
        ENDIF.
      ENDIF.
    ELSE.
*     Look if item is included in a newer dunning notice:
      SELECT SINGLE * FROM fkkmaze INTO l_f_fkkmaze WHERE
        ( laufd <> fkkmaze-laufd OR  laufi <> fkkmaze-laufi ) AND
            gpart =  fkkmaze-gpart AND vkont =  fkkmaze-vkont AND
            opbel =  fkkmaze-opbel AND opupw =  fkkmaze-opupw AND
            opupk =  fkkmaze-opupk AND opupz =  fkkmaze-opupz AND
            xmsto =  ' '           AND xinfo = space          AND  "Note 1806887
            ausdt > fkkmaze-ausdt. "EC *
      IF sy-subrc = 4.
*       No newer dunning notice available.
*       Look if there is a dunning notice which is not older and
*       has a higher dunning level:
        SELECT SINGLE * FROM fkkmaze INTO l_f_fkkmaze WHERE
        ( laufd <> fkkmaze-laufd OR  laufi <> fkkmaze-laufi ) AND
            gpart =  fkkmaze-gpart AND vkont =  fkkmaze-vkont AND
            opbel =  fkkmaze-opbel AND opupw =  fkkmaze-opupw AND
            opupk =  fkkmaze-opupk AND opupz =  fkkmaze-opupz AND
            xmsto =  ' '           AND ausdt >= fkkmaze-ausdt AND
            xinfo = space          AND mahns > fkkmaze-mahns.  "EC * "Note 1806887
        IF sy-subrc = 0.
*         Check the partial positions
          SELECT * FROM fkkmaze INTO l_f_fkkmaze WHERE
            ( laufd <> fkkmaze-laufd OR  laufi <> fkkmaze-laufi ) AND
                gpart =  fkkmaze-gpart AND vkont =  fkkmaze-vkont AND
                opbel =  fkkmaze-opbel AND opupw =  fkkmaze-opupw AND
                opupk =  fkkmaze-opupk AND mopupz > fkkmaze-mopupz AND
                xmsto =  ' '           AND ausdt >= fkkmaze-ausdt AND
                xinfo = space          AND mahns > fkkmaze-mahns.  "EC * "Note 1806887
            l_mbetm = l_mbetm + l_f_fkkmaze-mbetm.
          ENDSELECT.
          IF sy-subrc = 4 OR l_mbetm = fkkmaze-mbetm.
*           There is a dunning notice of this item with a higher
*           dunning level. Therefore new dunning level can
*           not be set:
            MESSAGE i422(>3).
            EXIT.
          ELSE.
*           The position has been splitted and not all partial positions
*           have been dunned. New dunning level can be set.
          ENDIF.
        ELSE.
*         Yes, we may set the next dunning level!
*         Call the rescpective screen below.
        ENDIF.
      ELSE.
*       Check, if all partial positions have been dunned again
        SELECT * FROM fkkmaze INTO l_f_fkkmaze WHERE
          ( laufd <> fkkmaze-laufd OR  laufi <> fkkmaze-laufi ) AND
              gpart =  fkkmaze-gpart AND vkont =  fkkmaze-vkont AND
              opbel =  fkkmaze-opbel AND opupw =  fkkmaze-opupw AND
              opupk =  fkkmaze-opupk AND mopupz > fkkmaze-mopupz AND
              xmsto =  ' '           AND xinfo = space          AND  "Note 1806887
              ausdt > fkkmaze-ausdt. "EC *
          l_mbetm = l_mbetm + l_f_fkkmaze-mbetm.
        ENDSELECT.
        IF sy-subrc = 4 OR l_mbetm = fkkmaze-mbetm.
*         All items from dunning line is included in a dunning notice
*         with a higher date of issue.
*         Therefore new dunning level can not be set:
          MESSAGE i422(>3).
          EXIT.
        ELSE.
*         The position has been splitted and not all partial positions
*         have been dunned. New dunning level can be set.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.

  IF i_xnopupup IS INITIAL.

    xdisplay_0400  = i_xdisplay.
    h_display_0400 = xdisplay_0400.
    IF NOT fkkmako IS INITIAL AND NOT fkkmaze IS INITIAL.
      g_mahnn_before_screen = i_fkkmaze-mahnn.
      CALL SCREEN 400 STARTING AT 06 15 ENDING AT 60 16.
    ENDIF.
* Return the newer content of the lines table
    t_fkkmaze[] = gt_fkkmaze[].

  ENDIF.

ENDFUNCTION.
