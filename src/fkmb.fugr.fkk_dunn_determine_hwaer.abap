FUNCTION fkk_dunn_determine_hwaer.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  CHANGING
*"     REFERENCE(CT_FKKMAGRP) TYPE  FKKMAGRP_T
*"     REFERENCE(CT_FKKMAVS) TYPE  FKKMAVS_T
*"----------------------------------------------------------------------
  DATA: l_mgrpx            TYPE mgrpx_kk,
        l_hwaer            TYPE waers_kk.

  DATA: wa_fkkmagrp TYPE fkkmagrp,
        wa_fkkmavs  TYPE fkkmavs.

  DATA: lt_fbstab_0313 TYPE TABLE OF tfkfbc WITH HEADER LINE.

  DATA: t_fkkmavs_grp TYPE TABLE OF fkkmavs.

  FIELD-SYMBOLS <fkkmavs>  TYPE fkkmavs.


  MOVE 0 TO l_mgrpx.

  LOOP AT ct_fkkmagrp INTO wa_fkkmagrp.
    CLEAR: t_fkkmavs_grp, wa_fkkmavs.
    ADD 1 TO l_mgrpx.

    LOOP AT ct_fkkmavs ASSIGNING <fkkmavs> WHERE mgrpx = l_mgrpx.
      APPEND <fkkmavs> TO t_fkkmavs_grp.
    ENDLOOP.

    READ TABLE t_fkkmavs_grp INTO wa_fkkmavs INDEX 1.
    MOVE wa_fkkmavs-hwaer TO l_hwaer.
    LOOP AT t_fkkmavs_grp TRANSPORTING NO FIELDS WHERE NOT hwaer EQ l_hwaer.
*     HWAER not unique
      CLEAR l_hwaer.
      EXIT.
    ENDLOOP.

    IF l_hwaer IS INITIAL.
*     Event determines HWAER (default from first open item)
      READ TABLE lt_fbstab_0313 INDEX 1.
      IF sy-subrc NE 0.
        CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
          EXPORTING
            i_fbeve       = '0313'
            i_applk       = gl_para_0300-applk
          TABLES
            t_fbstab      = lt_fbstab_0313
          EXCEPTIONS
            error_message = 0.
      ENDIF.
      LOOP AT lt_fbstab_0313.
        CALL FUNCTION lt_fbstab_0313-funcc
          EXPORTING
            it_fkkmavs = t_fkkmavs_grp
          IMPORTING
            e_hwaer    = l_hwaer.
      ENDLOOP.
      SET EXTENDED CHECK OFF.
      IF 1 = 2. CALL FUNCTION 'FKK_SAMPLE_0313'. ENDIF.
      SET EXTENDED CHECK ON.

      LOOP AT ct_fkkmavs INTO wa_fkkmavs WHERE mgrpx EQ l_mgrpx AND
                                           NOT hwaer EQ l_hwaer.
        MOVE l_hwaer TO wa_fkkmavs-hwaer.
        CALL FUNCTION 'CONVERT_TO_FOREIGN_CURRENCY'
          EXPORTING
            date             = sy-datlo
            foreign_currency = wa_fkkmavs-hwaer
            local_amount     = wa_fkkmavs-betrw
            local_currency   = wa_fkkmavs-waers
          IMPORTING
            foreign_amount   = wa_fkkmavs-betrh.

        MODIFY ct_fkkmavs FROM wa_fkkmavs.
      ENDLOOP.
    ENDIF.

    MOVE l_hwaer TO wa_fkkmagrp-hwaer.
    MODIFY ct_fkkmagrp FROM wa_fkkmagrp.
  ENDLOOP.


ENDFUNCTION.
