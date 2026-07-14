FUNCTION fkk_get_last_dunn_hist_items.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(X_GPART) LIKE  FKKMAKO-GPART
*"     VALUE(X_VKONT) LIKE  FKKMAKO-VKONT OPTIONAL
*"     VALUE(X_VTREF) LIKE  FKKMAKO-VTREF OPTIONAL
*"     VALUE(X_NUMBER) TYPE  P DEFAULT 5
*"  TABLES
*"      YT_FKKMAKO STRUCTURE  FKKMAKO
*"----------------------------------------------------------------------

  DATA zaehler TYPE p.
  DATA i_count TYPE i.


  REFRESH yt_fkkmako.

  IF x_vkont IS INITIAL.
    SELECT * FROM fkkmako INTO TABLE yt_fkkmako
      WHERE gpart = x_gpart
        AND xmsto = space
        AND mdrkd NE '00000000'
      ORDER BY ausdt DESCENDING.
    IF sy-dbcnt > x_number.
      ADD 1 TO x_number.
      DELETE yt_fkkmako FROM x_number TO sy-dbcnt.
    ENDIF.

  ELSE.
    IF x_vtref IS INITIAL.
      SELECT * FROM fkkmako INTO TABLE yt_fkkmako
        WHERE gpart = x_gpart
          AND ( vkont = x_vkont
           OR   vkont = space )
          AND xmsto = space
          AND mdrkd NE '00000000'
        ORDER BY ausdt DESCENDING.
    ELSE.
      SELECT * FROM fkkmako INTO TABLE yt_fkkmako
        WHERE gpart = x_gpart
          AND ( vkont = x_vkont
           OR   vkont = space )
          AND ( vtref = x_vtref
           OR   vtref = space )
          AND xmsto = space
          AND mdrkd NE '00000000'
         ORDER BY ausdt DESCENDING.
    ENDIF.

    zaehler = 0.
    LOOP AT yt_fkkmako.
      IF yt_fkkmako-vkont IS INITIAL.
        SELECT COUNT( * ) FROM fkkmaze INTO i_count
          WHERE laufd = yt_fkkmako-laufd
            AND laufi = yt_fkkmako-laufi
            AND gpart = yt_fkkmako-gpart
            AND vkont = x_vkont
            AND mazae = yt_fkkmako-mazae.
        IF i_count = 0.
          DELETE yt_fkkmako.
          CONTINUE.
        ENDIF.
      ENDIF.
      IF NOT x_vtref IS INITIAL AND yt_fkkmako-vtref IS INITIAL.
        SELECT COUNT( * ) FROM fkkmaze INTO i_count
          WHERE laufd = yt_fkkmako-laufd
            AND laufi = yt_fkkmako-laufi
            AND gpart = yt_fkkmako-gpart
            AND vkont = x_vkont
            AND vtref = x_vtref
            AND mazae = yt_fkkmako-mazae.
        IF i_count = 0.
          DELETE yt_fkkmako.
          CONTINUE.
        ENDIF.
      ENDIF.

      ADD 1 TO zaehler.
      IF zaehler GE x_number.
        EXIT.
      ENDIF.
    ENDLOOP.
    DESCRIBE TABLE yt_fkkmako.
    IF sy-tfill > x_number.
      ADD 1 TO x_number.
      DELETE yt_fkkmako FROM x_number TO sy-tfill.
    ENDIF.

  ENDIF.   "VKONT initial






ENDFUNCTION.
