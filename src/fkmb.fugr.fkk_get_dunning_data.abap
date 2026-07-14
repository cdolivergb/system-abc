FUNCTION fkk_get_dunning_data.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(X_GPART) LIKE  FKKMAKO-GPART
*"     REFERENCE(X_LAUFD) LIKE  FKKMAKO-LAUFD
*"     REFERENCE(X_VKONT) LIKE  FKKMAKO-VKONT
*"     REFERENCE(X_MAZAE) LIKE  FKKMAKO-MAZAE
*"     REFERENCE(X_LAUFI) LIKE  FKKMAKO-LAUFI DEFAULT SPACE
*"  TABLES
*"      YT_FKKMAKO STRUCTURE  FKKMAKO OPTIONAL
*"      YT_FKKMAZE STRUCTURE  FKKMAZE OPTIONAL
*"  EXCEPTIONS
*"      NOT_FOUND
*"----------------------------------------------------------------------

  IF yt_fkkmako IS REQUESTED.
    SELECT * FROM fkkmako INTO TABLE yt_fkkmako     "#EC CI_NOORDER
      WHERE laufd = x_laufd
        AND laufi = x_laufi
        AND gpart = x_gpart
        AND vkont = x_vkont
        AND mazae = x_mazae.

    IF sy-subrc NE 0.
      RAISE not_found.
    ENDIF.
  ENDIF.

  IF yt_fkkmaze IS REQUESTED.
    IF NOT x_vkont IS INITIAL.
      SELECT * FROM fkkmaze INTO TABLE yt_fkkmaze
        WHERE laufd = x_laufd
          AND laufi = x_laufi
          AND gpart = x_gpart
          AND vkont = x_vkont
          AND mazae = x_mazae.
    ELSE.
      SELECT * FROM fkkmaze INTO TABLE yt_fkkmaze
    WHERE laufd = x_laufd
      AND laufi = x_laufi
      AND gpart = x_gpart
      AND mazae = x_mazae.
    ENDIF.

    IF sy-subrc NE 0.
      RAISE not_found.
    ENDIF.
  ENDIF.


ENDFUNCTION.
