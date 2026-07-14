FUNCTION fkk_set_opsta_from_fkkmaze.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FKKMAKO) TYPE  FKKMAKO OPTIONAL
*"     VALUE(I_WITHOUT_UPDATE) TYPE  XFELD OPTIONAL
*"  TABLES
*"      XT_FKKMAZE STRUCTURE  FKKMAZE
*"      XT_FKKCL STRUCTURE  FKKCL OPTIONAL
*"----------------------------------------------------------------------

* Logic of patial positions changed by GD July 2003
* See note 644054

  DATA t_fkkmaze LIKE fkkmaze OCCURS 0 WITH HEADER LINE.
  DATA: BEGIN OF u_dfkkop OCCURS 0,
          opbel LIKE fkkop-opbel,
          opupw LIKE fkkop-opupw,
          opupk LIKE fkkop-opupk,
          opupz LIKE fkkop-opupz,
          opsta LIKE fkkop-opsta,
          stakz LIKE fkkop-stakz,
        END OF u_dfkkop.

  DATA: max_opupw LIKE fkkop-opupw,
        hu_dfkkop LIKE u_dfkkop,
        loc_xbw       TYPE xfeld, "data for BW trigger update
        loct_bw_upd   LIKE dfkkkobw OCCURS 0 WITH HEADER LINE.


*------- BW trigger needed ?
  CALL FUNCTION 'FKK_BW_TRIGGER_ACTIVE_CHECK'
    IMPORTING
      ev_active = loc_xbw.

* Bei Wiederholungsgruppen wird die OPUPW verwendet, sonst 001
  IF i_fkkmako-step IS INITIAL.
    LOOP AT xt_fkkmaze WHERE mahns > 0 AND
                          ( xinfo = ' ' OR xmsus = 'X' )."instpl.orig.item
      u_dfkkop-opbel = xt_fkkmaze-opbel.
      u_dfkkop-opupw = xt_fkkmaze-opupw.
      u_dfkkop-opupk = xt_fkkmaze-opupk.
      u_dfkkop-opupz = xt_fkkmaze-opupz.
      IF u_dfkkop-opupw > 0.
        u_dfkkop-opsta = u_dfkkop-opupw.
      ELSE.
        u_dfkkop-opsta = '001'.
      ENDIF.
      APPEND u_dfkkop.
    ENDLOOP.
  ELSE.
    LOOP AT xt_fkkmaze WHERE xinfo = ' ' OR xmsus = 'X'.
      u_dfkkop-opbel = xt_fkkmaze-opbel.
      u_dfkkop-opupw = xt_fkkmaze-opupw.
      u_dfkkop-opupk = xt_fkkmaze-opupk.
      u_dfkkop-opupz = xt_fkkmaze-opupz.
      u_dfkkop-stakz = xt_fkkmaze-stakz.
      IF u_dfkkop-opupw > 0.
        u_dfkkop-opsta = u_dfkkop-opupw.
      ELSE.
        u_dfkkop-opsta = '001'.
      ENDIF.
      APPEND u_dfkkop.
    ENDLOOP.
  ENDIF.

* Es müssen bei Wiederholungsgruppen die Muster-OPs angepasst werden.
  SORT u_dfkkop BY opbel opupk opupw DESCENDING.

  CLEAR hu_dfkkop.
  LOOP AT u_dfkkop
    WHERE opupw > 0.
    IF u_dfkkop-opbel NE hu_dfkkop-opbel OR
       u_dfkkop-opupk NE hu_dfkkop-opupk.
      hu_dfkkop = u_dfkkop.
      CLEAR hu_dfkkop-opupw.
      APPEND hu_dfkkop TO u_dfkkop.
    ENDIF.
  ENDLOOP.

* update the items in dfkkop
  LOOP AT u_dfkkop.
    IF NOT I_WITHOUT_UPDATE IS INITIAL.
      IF u_dfkkop-stakz NE 'K'.
        READ TABLE xt_fkkcl WITH KEY
                            opbel = u_dfkkop-opbel
                            opupw = u_dfkkop-opupw
                            opupk = u_dfkkop-opupk
                            opupz = u_dfkkop-opupz.
        IF SY-SUBRC = 0 AND xt_fkkcl-opsta < u_dfkkop-opsta.
          xt_fkkcl-opsta = u_dfkkop-opsta.
        ELSE.
          READ TABLE xt_fkkcl WITH KEY
                              opbel = u_dfkkop-opbel
                              opupw = '0'
                              opupk = u_dfkkop-opupk
                              opupz = u_dfkkop-opupz.
          IF SY-SUBRC = 0 AND xt_fkkcl-opsta < u_dfkkop-opsta.
            xt_fkkcl-opsta = u_dfkkop-opsta.
          ENDIF.
        ENDIF.
      ENDIF.
*   Update of the database tables
    ELSE.
      IF u_dfkkop-stakz NE 'K'.
      UPDATE dfkkop SET   opsta = u_dfkkop-opsta
                    WHERE opbel = u_dfkkop-opbel AND
                          opupw = u_dfkkop-opupw AND
                          opupk = u_dfkkop-opupk AND
                          opupz = u_dfkkop-opupz AND
                          opsta < u_dfkkop-opsta.
      IF sy-subrc <> 0 AND u_dfkkop-opupw > 0.
        UPDATE dfkkop SET   opsta = u_dfkkop-opsta
                      WHERE opbel = u_dfkkop-opbel AND
                            opupw = '0'            AND
                            opupk = u_dfkkop-opupk AND
                            opupz = u_dfkkop-opupz AND
                            opsta < u_dfkkop-opsta.
      ENDIF.
      "*------- collect trigger for BW
      IF loc_xbw = 'X'.
        loct_bw_upd-opbel = u_dfkkop-opbel.
        COLLECT loct_bw_upd.
      ENDIF.
    ELSE.
*     Sample document for invoice correspondence (only dunning with collection strategy)
      UPDATE dfkkmop SET  opsta = u_dfkkop-opsta
                    WHERE opbel = u_dfkkop-opbel AND
                          opupw = u_dfkkop-opupw AND
                          opupk = u_dfkkop-opupk AND
                          opupz = u_dfkkop-opupz AND
                          opsta < u_dfkkop-opsta.
      ENDIF.
    ENDIF.
  ENDLOOP.
  REFRESH u_dfkkop.

  IF loc_xbw = 'X' AND loct_bw_upd[] IS NOT INITIAL.
    CALL FUNCTION 'FKK_DFKKKOBW_UPDATE'
      CHANGING
        ct_dfkkkobw_update = loct_bw_upd[]
      EXCEPTIONS
        OTHERS             = 0.
  ENDIF.
ENDFUNCTION.
