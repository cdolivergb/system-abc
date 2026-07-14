FUNCTION FKK_DB_FKKMAKO_FOR_GPART.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(X_LAUFD) LIKE  FKKMAKO-LAUFD
*"     REFERENCE(X_LAUFI) LIKE  FKKMAKO-LAUFI
*"     REFERENCE(X_GPART) LIKE  FKKMAKO-GPART
*"  TABLES
*"      YT_FKKMAKO STRUCTURE  FKKMAKO
*"  EXCEPTIONS
*"      NOT_FOUND
*"----------------------------------------------------------------------

  SELECT * FROM FKKMAKO INTO TABLE YT_FKKMAKO
    WHERE LAUFD = X_LAUFD
      AND LAUFI = X_LAUFI
      AND GPART = X_GPART.
  IF SY-SUBRC NE 0.
    RAISE NOT_FOUND.
  ENDIF.




ENDFUNCTION.
