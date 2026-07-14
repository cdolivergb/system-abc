FUNCTION fkk_update_dunning_data_inv.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  CHANGING
*"     REFERENCE(CT_FKKMAKO) TYPE  FKKMAKO_T
*"     REFERENCE(CT_FKKMAZE) TYPE  FKKMAZE_T
*"  EXCEPTIONS
*"      ERROR_UPDATE_CREDIT_RATING
*"----------------------------------------------------------------------
  DATA: wa_fkkmako TYPE fkkmako,
        wa_fkkmaze TYPE fkkmaze,
        applk      TYPE applk_kk.


* Set dunning execution date MDRKD
  wa_fkkmako-mdrkd = wa_fkkmaze-mdrkd = sy-datlo.
  MODIFY ct_fkkmako FROM  wa_fkkmako TRANSPORTING mdrkd
                    WHERE mdrkd IS INITIAL.
  MODIFY ct_fkkmaze FROM  wa_fkkmaze TRANSPORTING mdrkd
                    WHERE mdrkd IS INITIAL.

* Write dunning history
  CALL FUNCTION 'FKK_WRITE_DUNNING_HISTORY'
    TABLES
      i_fkkmako = ct_fkkmako
      i_fkkmaze = ct_fkkmaze.

* Set dunning indicator OPSTA in open items
  READ TABLE ct_fkkmako INTO wa_fkkmako INDEX 1.
  CALL FUNCTION 'FKK_SET_OPSTA_FROM_FKKMAZE'
    EXPORTING
      i_fkkmako  = wa_fkkmako
    TABLES
      xt_fkkmaze = ct_fkkmaze.

* Update credit rating
  CALL FUNCTION 'FKK_GET_APPLICATION'
    IMPORTING
      e_applk = applk.

  CALL FUNCTION 'FKK_WRITE_CREDIT_RATING_ENTRY'
    EXPORTING
      i_applk              = applk
      i_fkkmako            = wa_fkkmako
    EXCEPTIONS
      error_insert_dfkkcrh = 1
      error_insert_dfkkcrp = 2
      error_update_dfkkcrh = 3
      no_fm_0401           = 4
      value_less_zero      = 5
      key_exists           = 6
      OTHERS               = 7.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno
                        WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
                        RAISING error_update_credit_rating.
  ENDIF.

* update trigger KPIs for credit management
  CALL METHOD cl_fkk_cr_kpi_trigger=>write_trigger
    EXPORTING
      iv_gpart = wa_fkkmako-gpart.

ENDFUNCTION.
