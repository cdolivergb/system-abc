FUNCTION fkk_db_fkkmaze_forall_fkkmako.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(X_LAUFD) LIKE  FKKMAZE-LAUFD
*"     REFERENCE(X_LAUFI) LIKE  FKKMAZE-LAUFI
*"     REFERENCE(X_GPART) LIKE  FKKMAZE-GPART
*"     REFERENCE(X_VKONT) LIKE  FKKMAZE-VKONT
*"     REFERENCE(X_MAZAE) LIKE  FKKMAZE-MAZAE
*"     REFERENCE(X_XINFO) LIKE  FKKMAZE-XINFO OPTIONAL
*"  TABLES
*"      YT_FKKMAZE STRUCTURE  FKKMAZE OPTIONAL
*"      YT_FKKMAREDUCT STRUCTURE  FKKMAREDUCT OPTIONAL
*"  EXCEPTIONS
*"      NOT_FOUND
*"----------------------------------------------------------------------

* wenn im Kopfsatz des Mahnvorschlags kein Vertragskonto angegeben
* wird, kann damit nicht die FKKMAZE gelesen werden, da es dort
* auf jeden Fall gesetzt ist.
  IF yt_fkkmaze IS REQUESTED.
    IF x_vkont IS INITIAL.
      SELECT * FROM fkkmaze INTO TABLE yt_fkkmaze
        WHERE laufd = x_laufd
          AND laufi = x_laufi
          AND gpart = x_gpart
          AND mazae = x_mazae
          AND ( xinfo = space   OR
                xinfo = x_xinfo OR
                xinfo IS NULL      ).
    ELSE.
      SELECT * FROM fkkmaze INTO TABLE yt_fkkmaze
        WHERE laufd = x_laufd
          AND laufi = x_laufi
          AND gpart = x_gpart
          AND vkont = x_vkont
          AND mazae = x_mazae
          AND ( xinfo = space   OR
                xinfo = x_xinfo OR
                xinfo IS NULL      ).
    ENDIF.
    IF sy-subrc NE 0.
      RAISE not_found.
    ENDIF.
  ENDIF.

  IF yt_fkkmareduct IS REQUESTED.
    SELECT * FROM fkkmareduct INTO TABLE yt_fkkmareduct
             WHERE  laufd  = x_laufd
             AND    laufi  = x_laufi
             AND    gpart  = x_gpart
             AND    vkont  = x_vkont
             AND    mazae  = x_mazae.
  ENDIF.

ENDFUNCTION.
