FUNCTION fkk_get_dispute_data.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_GPART) TYPE  GPART_KK
*"     REFERENCE(I_VKONT) TYPE  VKONT_KK OPTIONAL
*"  TABLES
*"      E_DISPUTES STRUCTURE  FKK_DM_DATA
*"      E_DISPUTES_DOC STRUCTURE  FKK_DM_DATA
*"      E_DOCUMENTS STRUCTURE  FKK_DM_DOCS
*"  EXCEPTIONS
*"      NOT_FOUND
*"----------------------------------------------------------------------

  DATA:  wa_disputes  LIKE fkk_dm_data.


  CALL FUNCTION 'FKK_DISPUTE_GET_ALL_FOR_GPART'
    EXPORTING
      i_gpart           = i_gpart
      i_vkont           = i_vkont
      i_wrong_invoice   = 'X'
      i_missing_payment = 'X'
      i_missing_credit  = 'X'
    TABLES
      t_documents       = e_documents
      t_dispute_data    = e_disputes.


  LOOP AT e_disputes INTO wa_disputes.
    READ TABLE e_documents WITH KEY guid = wa_disputes-case_guid
                            TRANSPORTING NO FIELDS.
    IF sy-subrc IS INITIAL.
      APPEND wa_disputes TO e_disputes_doc.
      DELETE e_disputes.
    ENDIF.
  ENDLOOP.




ENDFUNCTION.
