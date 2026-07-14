FUNCTION fkk_sample_0350_ccc.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(I_TFK047L) LIKE  TFK047L STRUCTURE  TFK047L
*"     VALUE(I_FKKMACTIVITIES) TYPE  FKKMACTIVITIES OPTIONAL
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"      T_FKKMAKT STRUCTURE  FKKMAKT
*"      T_FKKOP STRUCTURE  FKKOP
*"      T_FKKOPK STRUCTURE  FKKOPK
*"      T_FIMSG STRUCTURE  FIMSG
*"  CHANGING
*"     VALUE(C_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     VALUE(C_FKKKO) LIKE  FKKKO STRUCTURE  FKKKO
*"  EXCEPTIONS
*"      ERROR
*"----------------------------------------------------------------------

*-Dieser Funktionsbaustein beschickt den Korrespondenzcontainer
*-gemaess den im Customizing zur Korrespondenzart '0003' hinterlegten
*-Einstellungen. Diese sind neben den Standard Containerfeldern
*-GPART und VKONT die Felder FKKMAKO-LAUFD, FKKMAKO-LAUFI und
*-FKKMAKO-MAZAE. Aus diesem vollständigen FKKMAKO-Schluessel
*-koennen alle weiteren relevanten Druckinformationen beim Auslesen
*-des Containers im Rahmen des Korrespondenzdruckes zum Zeitpunkt 0704
*-zusammengesucht werden.

*-Deklaration----------------------------------------------------------
  DATA: h_tfk070a LIKE tfk070a,
        t_fbstab  LIKE tfkfbc  OCCURS 10 WITH HEADER LINE,
        applk LIKE fkkko-applk.

*-Customizing ermitteln------------------------------------------------
  CALL FUNCTION 'FKK_GET_CORR_CUSTOMIZING'
       EXPORTING
            i_cotyp       = '0003'
       IMPORTING
            e_tfk070a     = h_tfk070a
       EXCEPTIONS
            error_message = 1
            OTHERS        = 2.
  IF h_tfk070a-eve_ccc = space OR sy-subrc <> 0.
    RAISE error.
  ENDIF.

*-Determine applikation------------------------------------------------
  CALL FUNCTION 'FKK_GET_APPLICATION'
       IMPORTING
            e_applk = applk.

  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
       EXPORTING
            i_fbeve  = h_tfk070a-eve_ccc
            i_applk  = applk
       TABLES
            t_fbstab = t_fbstab
       EXCEPTIONS
            OTHERS   = 0.

  LOOP AT t_fbstab.
    CALL FUNCTION t_fbstab-funcc
         EXPORTING
              i_fkkmako = c_fkkmako
              i_tfk047l = i_tfk047l
        i_fkkmactivities = i_fkkmactivities     "2858886
      IMPORTING
              e_cokey   = c_fkkmako-cokey
* IS-U, IS-T and IS-M have got the FORMKEY in the dunning
* header. I don't know where it is filled. GD Dec 2001
* Insurance and public sector has no formkey in the header
*       e_formkey        = c_fkkmako-formkey
         TABLES
              t_fimsg   = t_fimsg
         EXCEPTIONS
              error     = 1
              OTHERS    = 2.
    IF sy-subrc <> 0. RAISE error. ENDIF.
  ENDLOOP.
* Where-used for event 0705
  SET EXTENDED CHECK OFF.
  IF 0 = 1. CALL FUNCTION 'FKK_SAMPLE_0705'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFUNCTION.
