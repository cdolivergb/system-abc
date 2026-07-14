FUNCTION fkk_write_dunning_history.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_WITHOUT_UPDATE) TYPE  XFELD OPTIONAL
*"  TABLES
*"      I_FKKMAKO STRUCTURE  FKKMAKO
*"      I_FKKMAZE STRUCTURE  FKKMAZE
*"      I_FKKMAREDUCT STRUCTURE  FKKMAREDUCT OPTIONAL
*"      I_FKKMACTIVITIES STRUCTURE  FKKMACTIVITIES OPTIONAL
*"----------------------------------------------------------------------

* The present function module writes the dunning headers and lines
* to the data base. But first the event 0308 is processed to
* add content to the fields of the customer includes.

  DATA lt_fkkmako TYPE fkkmako OCCURS 0 WITH HEADER LINE.
  DATA lt_fkkmaze TYPE fkkmaze OCCURS 0 WITH HEADER LINE.
  DATA: l_ci_fkkmako TYPE fkk_ci_fkkmako.
  DATA: l_ci_fkkmaze TYPE fkk_ci_fkkmaze.
  STATICS t_fbstab_0308 LIKE tfkfbc OCCURS 0 WITH HEADER LINE.
  STATICS t_fbstab_0399 LIKE tfkfbc OCCURS 0 WITH HEADER LINE.
  DATA l_applk TYPE applk_kk.
  DATA line TYPE sy-tabix.
  DATA l_sucdt TYPE sucdt_kk.

* make sure colocation group (Scale out) is set for each FKKMAKO, depending on FKKMAKO-GPART
  FIELD-SYMBOLS: <F_MAKO> TYPE FKKMAKO.
  LOOP AT I_FKKMAKO ASSIGNING <F_MAKO>.
    IF <F_MAKO>-COLOGRP IS INITIAL.
      CALL FUNCTION 'FKK_SCALE_OUT_CALC_GRP_BP'
        EXPORTING
          I_GPART   = <F_MAKO>-GPART
          I_COMP    = 'FICAM'
        IMPORTING
          E_COLOGRP = <F_MAKO>-COLOGRP.
    ENDIF.
  ENDLOOP.

* Copy full table content into local tables
  lt_fkkmako[] = i_fkkmako[].
  lt_fkkmaze[] = i_fkkmaze[].
* Call event 0308
  READ TABLE t_fbstab_0308 INDEX 1.
  IF sy-subrc NE 0.
    CALL FUNCTION 'FKK_GET_APPLICATION'
      IMPORTING
        e_applk = l_applk
      EXCEPTIONS
        OTHERS  = 0.
    IF NOT l_applk IS INITIAL.
      CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
        EXPORTING
          i_fbeve  = '0308'
          i_applk  = l_applk
        TABLES
          t_fbstab = t_fbstab_0308
        EXCEPTIONS
          OTHERS   = 0.
    ENDIF.
  ENDIF.
  LOOP AT t_fbstab_0308.
    CALL FUNCTION t_fbstab_0308-funcc
      TABLES
        ct_fkkmako = lt_fkkmako
        ct_fkkmaze = lt_fkkmaze
      EXCEPTIONS
        OTHERS     = 0.
*   Where-used list
    SET EXTENDED CHECK OFF.
    IF 1 = 0.  CALL FUNCTION 'FKK_SAMPLE_0308'. ENDIF.
    SET EXTENDED CHECK ON.
*   Anything changed in dunning headers?
    IF lt_fkkmako[] <> i_fkkmako[].
*     Move the contents of the customer includes into the headers:
      LOOP AT lt_fkkmako.
        READ TABLE i_fkkmako WITH KEY
             laufd = lt_fkkmako-laufd  laufi = lt_fkkmako-laufi
             gpart = lt_fkkmako-gpart  vkont = lt_fkkmako-vkont
             mazae = lt_fkkmako-mazae.
        line = sy-tabix.
        IF lt_fkkmako-sucdt <> i_fkkmako-sucdt.
          l_sucdt = i_fkkmako-sucdt + 90.
          IF lt_fkkmako-sucdt < lt_fkkmako-ausdt OR
             lt_fkkmako-sucdt > l_sucdt.
*           Change back to original value
            MOVE i_fkkmako-sucdt TO lt_fkkmako-sucdt.
            CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
              EXPORTING
                i_msgty                  = 'I'
                i_msgid                  = '>W'
                i_msgno                  = '036'
                i_msgv1                  = space
                i_msgv2                  = space
                i_msgv3                  = space
                i_msgv4                  = space
                i_probclass_this_message = '2'.
            IF 0 = 1. MESSAGE i036(>w). ENDIF.
          ENDIF.
        ENDIF.
        MOVE-CORRESPONDING lt_fkkmako TO l_ci_fkkmako.
        MOVE-CORRESPONDING l_ci_fkkmako TO i_fkkmako.
        MODIFY i_fkkmako INDEX line.
      ENDLOOP.        " loop at lt_fkkmako
    ENDIF.
*   Anything changed in dunning lines?
    IF lt_fkkmaze[] <> i_fkkmaze[].
*     Move the contents of the customer includes into the lines:
      LOOP AT lt_fkkmaze.
        READ TABLE i_fkkmaze WITH KEY
             laufd = lt_fkkmaze-laufd  laufi = lt_fkkmaze-laufi
             gpart = lt_fkkmaze-gpart  vkont = lt_fkkmaze-vkont
             mazae = lt_fkkmaze-mazae  opbel = lt_fkkmaze-opbel
             opupw = lt_fkkmaze-opupw  opupk = lt_fkkmaze-opupk
             opupz = lt_fkkmaze-opupz.
        line = sy-tabix.
        MOVE-CORRESPONDING lt_fkkmaze TO l_ci_fkkmaze.
        MOVE-CORRESPONDING l_ci_fkkmaze TO i_fkkmaze.
        MODIFY i_fkkmaze INDEX line.
      ENDLOOP.       " loop at lt_fkkmaze
    ENDIF.
  ENDLOOP.         " loop at t_fbstab_0308

* Call the event 0399 for customer specific change documents for the
* dunning history
  READ TABLE t_fbstab_0399 INDEX 1.
  IF sy-subrc NE 0.
    IF l_applk IS INITIAL.
      CALL FUNCTION 'FKK_GET_APPLICATION'
        IMPORTING
          e_applk = l_applk
        EXCEPTIONS
          OTHERS  = 0.
    ENDIF.
    CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
      EXPORTING
        i_fbeve  = '0399'
        i_applk  = l_applk
      TABLES
        t_fbstab = t_fbstab_0399
      EXCEPTIONS
        OTHERS   = 0.
  ENDIF.
  LOOP AT t_fbstab_0399.
    CALL FUNCTION t_fbstab_0399-funcc
      TABLES
        t_fkkmako_insert = i_fkkmako
        t_fkkmaze_insert = i_fkkmaze.
*   Where-used list
    SET EXTENDED CHECK OFF.
    IF 1 = 0.  CALL FUNCTION 'FKK_SAMPLE_0399'. ENDIF.
    SET EXTENDED CHECK ON.
  ENDLOOP.

* Store final versions of dunning header and lines in data base
  IF I_WITHOUT_UPDATE IS INITIAL.
    INSERT fkkmako     FROM TABLE i_fkkmako.
    INSERT fkkmaze     FROM TABLE i_fkkmaze.
    INSERT fkkmareduct FROM TABLE i_fkkmareduct.
    INSERT fkkmactivities FROM TABLE i_fkkmactivities.
  ENDIF.

ENDFUNCTION.
