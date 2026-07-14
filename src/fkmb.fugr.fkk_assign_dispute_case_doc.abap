FUNCTION fkk_assign_dispute_case_doc.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  TABLES
*"      I_FKKMAVS STRUCTURE  FKKMAVS
*"      I_FKKMAGRP STRUCTURE  FKKMAGRP
*"      C_DISPUTES_DOC STRUCTURE  FKK_DM_DATA
*"      C_DOCUMENTS STRUCTURE  FKK_DM_DOCS
*"      C_FKKMARED STRUCTURE  FKKMARED
*"      E_DISP_NOT_ASSIGNED STRUCTURE  FKK_DM_DATA
*"----------------------------------------------------------------------
  TYPES:
    BEGIN OF tys_amount,
      opbel      TYPE opbel_kk,
      opupw      TYPE opupw_kk,
      opupk      TYPE opupk_kk,
      opupz      TYPE opupz_kk,
      mgrpx      TYPE mgrpx_kk,
      waers_disp TYPE waers,
      betrw_disp TYPE betrw_kk,
      waers_dunn TYPE waers,
      betrw_dunn TYPE betrw_kk,
      hwaer_dunn TYPE hwaer,
      betrh_dunn TYPE betrh_kk,
    END OF tys_amount,
    tyt_amount TYPE SORTED TABLE OF tys_amount WITH UNIQUE KEY opbel opupw opupk opupz.
  DATA:
    l_fkkmared_betrh TYPE betrh_kk,
    l_fkkmared_betrw TYPE betrw_kk,
    l_assigned       TYPE boolean,
    l_betrw          TYPE betrw_kk,
    l_dummy_bukrs    TYPE bukrs,
    ls_amount        TYPE tys_amount,
    lt_amount        TYPE tyt_amount.
  FIELD-SYMBOLS:
    <fs_fkkmavs_case> TYPE fkkmavs,
    <fs_documents>    TYPE fkk_dm_docs,
    <fs_disputes>     TYPE fkk_dm_data,
    <fs_amount>       TYPE tys_amount.


  LOOP AT c_disputes_doc ASSIGNING <fs_disputes>.
    CLEAR l_assigned.
    LOOP AT c_documents ASSIGNING <fs_documents> WHERE guid = <fs_disputes>-case_guid.
      READ TABLE i_fkkmavs WITH KEY opbel = <fs_documents>-opbel.
*     Document in dunning found?
      IF sy-subrc IS INITIAL.
        l_assigned = 'X'.
      ELSE.
*       Document not in dunning
        DELETE c_documents.
      ENDIF.
    ENDLOOP.
    CHECK l_assigned IS INITIAL.
    APPEND <fs_disputes> TO e_disp_not_assigned.
    DELETE c_disputes_doc.
  ENDLOOP.

  LOOP AT c_disputes_doc ASSIGNING <fs_disputes>.
    REFRESH lt_amount.
    CLEAR l_betrw.

    LOOP AT c_documents ASSIGNING <fs_documents> WHERE guid = <fs_disputes>-case_guid.
      LOOP AT i_fkkmavs ASSIGNING <fs_fkkmavs_case> WHERE opbel = <fs_documents>-opbel.
        CLEAR ls_amount.

        MOVE-CORRESPONDING <fs_fkkmavs_case> TO ls_amount.
        ls_amount-waers_disp = <fs_disputes>-fin_dispute_curr.

        ls_amount-waers_dunn = <fs_fkkmavs_case>-waers.
        ls_amount-betrw_dunn = <fs_fkkmavs_case>-betrw.

        READ TABLE i_fkkmagrp INDEX <fs_fkkmavs_case>-mgrpx.
        IF sy-subrc = 0.
          IF NOT i_fkkmagrp-hwaer IS INITIAL.
            IF i_fkkmagrp-hwaer =  <fs_fkkmavs_case>-hwaer.
              ls_amount-hwaer_dunn = <fs_fkkmavs_case>-hwaer.
              ls_amount-betrh_dunn = <fs_fkkmavs_case>-betrh.
            ELSE.
              ls_amount-hwaer_dunn = i_fkkmagrp-hwaer.
        CALL FUNCTION 'CONVERT_TO_FOREIGN_CURRENCY'
          EXPORTING
            date             = sy-datlo
                  foreign_currency = i_fkkmagrp-hwaer
                  local_amount     = <fs_fkkmavs_case>-betrh
                  local_currency   = <fs_fkkmavs_case>-hwaer
                IMPORTING
                  foreign_amount   = ls_amount-betrh_dunn.
            ENDIF.
          ELSE.
            ls_amount-hwaer_dunn = <fs_fkkmavs_case>-hwaer.
            ls_amount-betrh_dunn = <fs_fkkmavs_case>-betrh.
          ENDIF.
        ELSE.
          ls_amount-hwaer_dunn = <fs_fkkmavs_case>-hwaer.
          ls_amount-betrh_dunn = <fs_fkkmavs_case>-betrh.
        ENDIF.

        IF ls_amount-waers_dunn = ls_amount-waers_disp.
          ls_amount-betrw_disp = <fs_fkkmavs_case>-betrw.
        ELSE.
          CALL FUNCTION 'CONVERT_TO_FOREIGN_CURRENCY'
            EXPORTING
              date             = sy-datlo
              foreign_currency = ls_amount-waers_disp
              local_amount     = ls_amount-betrh_dunn
              local_currency   = ls_amount-hwaer_dunn
            IMPORTING
              foreign_amount   = ls_amount-betrw_disp.
        ENDIF.
        INSERT ls_amount INTO TABLE lt_amount.
      ENDLOOP.
    ENDLOOP.

    CHECK lines( lt_amount ) > 0.
    l_betrw = <fs_disputes>-fica_disputed_am - <fs_disputes>-fica_totalcor_am.

    LOOP AT lt_amount ASSIGNING <fs_amount>.
      CHECK l_betrw > 0.
      CLEAR: l_fkkmared_betrw, l_fkkmared_betrh.

      IF <fs_amount>-betrw_disp GE l_betrw.
        " Dunning reduction
        l_fkkmared_betrw = l_betrw / <fs_amount>-betrw_disp * <fs_amount>-betrw_dunn.
        l_fkkmared_betrh = l_betrw / <fs_amount>-betrw_disp * <fs_amount>-betrh_dunn.

        " Residual amount
        CLEAR l_betrw.
      ELSE.
        " Dunning reduction
        l_fkkmared_betrw = <fs_amount>-betrw_dunn.
        l_fkkmared_betrh = <fs_amount>-betrh_dunn.

        " Residual amount
        l_betrw = l_betrw - <fs_amount>-betrw_disp.
      ENDIF.

      PERFORM fill_dunning_reductions
        TABLES  c_fkkmared
         USING  <fs_disputes>
                l_fkkmared_betrh
                l_fkkmared_betrw
                <fs_amount>-hwaer_dunn
                <fs_amount>-waers_dunn
                <fs_amount>-mgrpx.
    ENDLOOP.
  ENDLOOP.
ENDFUNCTION.
