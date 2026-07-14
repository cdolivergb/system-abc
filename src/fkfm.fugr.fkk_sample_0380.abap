FUNCTION fkk_sample_0380.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"      T_FIMSG STRUCTURE  FIMSG
*"      T_FKKIA STRUCTURE  FKKIA OPTIONAL
*"      T_FKKIH STRUCTURE  FKKIH OPTIONAL
*"----------------------------------------------------------------------

  FIELD-SYMBOLS <fkkmaze> TYPE fkkmaze.
  DATA lt_dunning_int TYPE fkk_dunning_interest_t.
  DATA lt_fkkia TYPE fkkia_tab.
  DATA lt_fkkih TYPE fkkih_tab.

  CALL FUNCTION 'FKK_INTEREST_DOC_GET'
  IMPORTING
    et_dunning_int  = lt_dunning_int.


* check if interest was posted
  IF i_fkkmako-mibel IS INITIAL AND lt_dunning_int IS INITIAL.
    EXIT.
  ENDIF.


  IF lt_dunning_int IS INITIAL.
*-Message--------------------------------------------------------------
* confirm posting of interst
  CALL FUNCTION 'FKK_INTEREST_DOC_CONFIRM'
    EXPORTING
      i_opbel            = i_fkkmako-mibel
      i_from_outer_space = 'X'
    TABLES
      i_fkkia            = t_fkkia
      i_fkkih            = t_fkkih
      EXCEPTIONS
        serious_error      = 1
        OTHERS             = 2.
    IF sy-subrc <> 0.
      PERFORM log_symsg USING space CHANGING t_fimsg.
      APPEND t_fimsg.
      EXIT.
    ENDIF.
  ELSE.
    REFRESH t_fkkia.
    LOOP AT lt_dunning_int ASSIGNING FIELD-SYMBOL(<ls_dunning_int>).
      CALL FUNCTION 'FKK_INTEREST_DOC_CONFIRM'
        EXPORTING
          i_opbel            = <ls_dunning_int>-fkkko-opbel
          i_from_outer_space = 'X'
        TABLES
          i_fkkia            = <ls_dunning_int>-fkkia
          i_fkkih            = <ls_dunning_int>-fkkih
        EXCEPTIONS
          serious_error      = 1
          OTHERS             = 2.
      IF sy-subrc <> 0.
        PERFORM log_symsg USING space CHANGING t_fimsg.
        APPEND t_fimsg.
        EXIT.
      ENDIF.
*-- We fill the buffer t_fkkia so that the coding below to fill FKKMAZE-MINTM can handle single and multiple interest docs
      APPEND LINES OF <ls_dunning_int>-fkkia TO t_fkkia.
    ENDLOOP.
  ENDIF.

* complete fkkmaze with aditional values
  LOOP AT t_fkkmaze ASSIGNING <fkkmaze>.
    CLEAR <fkkmaze>-mintm.
*   "OPUPZ of T_FKKIA is always 000 because of the merge
*   "in FKK_DUNNING_OPEN_ITEMS
    LOOP AT t_fkkia WHERE opbel  = <fkkmaze>-opbel AND
                          opupw  = <fkkmaze>-opupw AND
                          opupk  = <fkkmaze>-opupk.
*     " The dunning interest is always inserted into the FKKMAZE with lowest OPUPZ
*     " The reason is the merge in  FKK_DUNNING_OPEN_ITEMS
      IF <fkkmaze>-opupz = '000'.
        <fkkmaze>-mintm = <fkkmaze>-mintm + t_fkkia-ibtrg.
      ELSE.
*       Check if this is the line with the lowest OPUPZ
        LOOP AT t_fkkmaze WHERE opbel = <fkkmaze>-opbel AND
                                opupw = <fkkmaze>-opupw AND
                                opupk = <fkkmaze>-opupk AND
                                opupz < <fkkmaze>-opupz.
          EXIT.
        ENDLOOP.
*       " If this is the lowest OPUPZ, than take the interest amount
        IF SY-SUBRC <> 0.
          <fkkmaze>-mintm = <fkkmaze>-mintm + t_fkkia-ibtrg.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDLOOP.

ENDFUNCTION.
