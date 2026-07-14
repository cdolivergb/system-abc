FUNCTION fkk_sample_0335_dispute.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(PARA_0300) TYPE  FKKMA_0300
*"     REFERENCE(I_GPART) TYPE  GPART_KK
*"     REFERENCE(I_VKONT) TYPE  VKONT_KK OPTIONAL
*"  TABLES
*"      I_FKKMAVS STRUCTURE  FKKMAVS
*"      I_FKKMAGRP STRUCTURE  FKKMAGRP
*"      C_FKKMARED STRUCTURE  FKKMARED
*"      E_FIMSG STRUCTURE  FIMSG
*"----------------------------------------------------------------------

  DATA: lt_documents    LIKE TABLE OF fkk_dm_docs,
        lt_disputes     LIKE TABLE OF fkk_dm_data,
*       Dispute cases related to documents
        lt_disputes_doc LIKE TABLE OF fkk_dm_data.

  DATA: lt_disp_not_assigned LIKE TABLE OF fkk_dm_data,
        lt_documents_save    LIKE TABLE OF fkk_dm_docs.

  DATA: lt_fkkmavs  LIKE TABLE OF fkkmavs,
        lt_fkkmagrp LIKE TABLE OF fkkmagrp.

  DATA: l_activ     TYPE BOOLEAN.

* Dispute management active (centrally)?           " Note 1635487
  CALL FUNCTION 'FKK_DM_CUST_CHECK_ACTIVE'         " Note 1635487
    IMPORTING                                      " Note 1635487
      E_ACTIV = l_activ.                           " Note 1635487
  CHECK NOT l_activ IS INITIAL.                    " Note 1635487

* Function module reads dispute cases of a business partner
  CALL FUNCTION 'FKK_GET_DISPUTE_DATA'
    EXPORTING
      i_gpart        = i_gpart
*     i_vkont        = i_vkont
    TABLES
      e_disputes     = lt_disputes
      e_disputes_doc = lt_disputes_doc
      e_documents    = lt_documents
    EXCEPTIONS
      not_found      = 1
      OTHERS         = 2.

  IF i_vkont IS NOT INITIAL.
    "Disputes without document assignment and different VKONT not taken into account
    DELETE lt_disputes WHERE NOT fica_vkont = i_vkont.
  ENDIF.

  lt_documents_save = lt_documents.
* Function module assigns document related dispute cases
* Exporting not assigned dispute cases and documents
  CALL FUNCTION 'FKK_ASSIGN_DISPUTE_CASE_DOC'
    TABLES
      i_fkkmavs           = i_fkkmavs
      i_fkkmagrp          = i_fkkmagrp
      c_disputes_doc      = lt_disputes_doc
      c_documents         = lt_documents
      c_fkkmared          = c_fkkmared
      e_disp_not_assigned = lt_disp_not_assigned.

  IF i_vkont IS NOT INITIAL.
    "Disputes document assignment and different VKONT not taken into account
    DELETE lt_disp_not_assigned WHERE NOT fica_vkont = i_vkont.
  ENDIF.

* Move to local tables, because dunning groups which are reduced to 0 in
* the next step will be eliminated from c_fkkmavs and c_fkkmagrp
  MOVE: i_fkkmavs[]  TO lt_fkkmavs,
        i_fkkmagrp[] TO lt_fkkmagrp.
* Function module assigns dispute cases which are not related to
* a document
  CALL FUNCTION 'FKK_ASSIGN_DISPUTE_CASE'
    TABLES
      c_fkkmavs  = lt_fkkmavs
      c_fkkmagrp = lt_fkkmagrp
      c_disputes = lt_disputes
      c_fkkmared = c_fkkmared.


  IF NOT lt_disp_not_assigned IS INITIAL AND
     NOT lt_fkkmagrp IS INITIAL.
*   Function module assigns unassigned document related dispute cases
    CALL FUNCTION 'FKK_ASSIGN_DISPUTE_CLEARED'
      TABLES
        c_fkkmavs   = lt_fkkmavs
        c_fkkmagrp  = lt_fkkmagrp
        c_disputes  = lt_disp_not_assigned
        i_documents = lt_documents_save
        c_fkkmared  = c_fkkmared.
  ENDIF.


* Fill application log
  SORT c_fkkmared BY obj1r mgrpx.
  LOOP AT c_fkkmared.
    e_fimsg-msgpr = '4'.
    e_fimsg-msgid = '>W'.
    e_fimsg-msgty = 'S'.
    e_fimsg-msgno = '009'.
    WRITE c_fkkmared-int_ref TO e_fimsg-msgv1 LEFT-JUSTIFIED.
    WRITE c_fkkmared-mgrpx   TO e_fimsg-msgv2 LEFT-JUSTIFIED.
    APPEND e_fimsg.
  ENDLOOP.

ENDFUNCTION.
