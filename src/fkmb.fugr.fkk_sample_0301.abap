FUNCTION FKK_SAMPLE_0301.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(PARA_0300) TYPE  FKKMA_0300
*"     REFERENCE(I_SORT) TYPE  XFELD OPTIONAL
*"  EXPORTING
*"     REFERENCE(E_FLAG) LIKE  BOOLE-BOOLE
*"  TABLES
*"      I_FKKOP STRUCTURE  FKKOP
*"      I_FKKVKP STRUCTURE  FKKVKP
*"      I_FKKMAKO STRUCTURE  FKKMAKO
*"      I_FKKMAZE STRUCTURE  FKKMAZE
*"      I_PARTNER OPTIONAL
*"      E_FKKMAVS STRUCTURE  FKKMAVS
*"      E_FKKMAGRP STRUCTURE  FKKMAGRP
*"      E_FIMSG STRUCTURE  FIMSG
*"----------------------------------------------------------------------

* global data
  GL_PARA_0300 = PARA_0300.
  AKT_MAHND = PARA_0300-AUSDT.
  APPLK = PARA_0300-APPLK.

  IF GLOB_TCODE IS INITIAL AND
     NOT GL_PARA_0300-AKTYP IS INITIAL.
    CALL FUNCTION 'FKK_AKTIV_GET_TCODE_FOR_AKTYP'
         EXPORTING
              I_AKTYP   = GL_PARA_0300-AKTYP
         IMPORTING
              E_TCODE   = GLOB_TCODE
         EXCEPTIONS
              OTHERS    = 0.
  ENDIF.

* Aus der übergebenen Tabelle I_FKKOP werden zusammen mit den
* Vertragsdaten und den Mahndaten abgemischt. Das Ergebnis steht
* in der Tabelle I_FKKMAVS.
  REFRESH: T_FIMSG, E_FKKMAVS, E_FKKMAGRP.
  PERFORM MAHNHISTORIE_PRUEFEN TABLES I_FKKMAKO
* for dunning exclusion
                                      I_FKKOP
*
                               USING PARA_0300-LAUFD PARA_0300-LAUFI PARA_0300-XEXTM
                               CHANGING E_FLAG.
  IF E_FLAG NE 'X'.
    PERFORM POSTEN_ABMISCHEN TABLES I_FKKOP I_FKKVKP
                                    I_FKKMAKO I_FKKMAZE
                                    E_FKKMAVS E_FKKMAGRP
                                USING I_SORT
                             CHANGING E_FLAG.
  ENDIF.
  E_FIMSG[] = T_FIMSG[].

ENDFUNCTION.
