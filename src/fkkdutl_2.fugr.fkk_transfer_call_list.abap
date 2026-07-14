FUNCTION fkk_transfer_call_list.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_BASICS) TYPE  FKK_MAD_BASICS
*"----------------------------------------------------------------------

  DATA     h_addons TYPE fkk_mad_mahn.

  IF i_basics-runkey-aktyp = 'MAKT'.
*   Normal (open item) dunning
    CALL FUNCTION 'FKK_DUNNING_GET_PARA_ADDONS'
      EXPORTING
        i_aktyp  = i_basics-runkey-aktyp
        i_laufd  = i_basics-runkey-laufd
        i_laufi  = i_basics-runkey-laufi
      IMPORTING
        e_addons = h_addons
      EXCEPTIONS
        OTHERS   = 1.
    IF sy-subrc = 0 AND NOT h_addons-laufd IS INITIAL
                    AND NOT h_addons-laufi IS INITIAL.
      SUBMIT rfkkmadutltranf WITH p_laufd = h_addons-laufd
                             WITH p_laufi = h_addons-laufi
                             WITH p_output = space
                             WITH p_pr1799 = 'X'
                             WITH p_probcl = i_basics-appllog-probclass.
    ELSE.
* Keine Addons gekriegt. Nehme an, dass ich einen Aktivitätenlauf habe,
* bei dem die Kennung mit dem Vorschlagslauf übereinstimmt.
      SUBMIT rfkkmadutltranf WITH p_laufd = i_basics-runkey-laufd
                             WITH p_laufi = i_basics-runkey-laufi
                             WITH p_output = space
                             WITH p_pr1799 = 'X'
                             WITH p_probcl = i_basics-appllog-probclass.
    ENDIF.
  ELSEIF i_basics-runkey-aktyp = 'CODU'.
*   Correspondence dunning
    SUBMIT rfkkmadutltranf WITH p_laufd = i_basics-runkey-laufd
                           WITH p_laufi = i_basics-runkey-laufi
                           WITH p_output = space
                           WITH p_pr1799 = 'X'
                           WITH p_probcl = i_basics-appllog-probclass
                           WITH p_codu   = 'X'.

  ENDIF.

ENDFUNCTION.
