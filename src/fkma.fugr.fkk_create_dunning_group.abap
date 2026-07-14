FUNCTION fkk_create_dunning_group.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FKKMAVS) TYPE  FKKMAVS
*"     REFERENCE(I_PARA_0300) TYPE  FKKMA_0300 OPTIONAL
*"     REFERENCE(I_ONLY_ONE_ITEM) TYPE  XFELD DEFAULT SPACE
*"  EXPORTING
*"     REFERENCE(E_FKKMAGRP) LIKE  FKKMAGRP STRUCTURE  FKKMAGRP
*"     REFERENCE(E_MSTNN) TYPE  MSTNN_KK
*"     REFERENCE(E_XLMST) TYPE  XLMST_KK
*"  CHANGING
*"     REFERENCE(C_MAHNN) TYPE  MAHNN_KK OPTIONAL
*"----------------------------------------------------------------------

* declaration
  DATA: h_source(60)   TYPE c,
        h_dest(60)     TYPE c,
        l_fkkmavs      TYPE fkkmavs,
        l_fkkmagrp     TYPE fkkmagrp,
        t_tfk047n LIKE tfk047n OCCURS 10 WITH HEADER LINE.

  FIELD-SYMBOLS: <source>, <dest>.

  IF i_para_0300 <> g_para_0300.
    g_para_0300 = i_para_0300.
  ENDIF.
* Initialize output field for new dunning level type:
* (New dunning level may have been set manually in dunning history.)
  CLEAR e_mstnn.
* init the work areas for assign
  CLEAR e_fkkmagrp.
  CLEAR l_fkkmagrp.
  l_fkkmavs  = i_fkkmavs.

* determine the group
  CALL FUNCTION 'FKK_GET_TFK047N'
    EXPORTING
      i_mgrup   = i_fkkmavs-mgrup
    TABLES
      t_tfk047n = t_tfk047n
    EXCEPTIONS
      OTHERS    = 0.
* add at least the GPART
  t_tfk047n-mandt = sy-mandt.
  t_tfk047n-mgrup = i_fkkmavs-mgrup.
  t_tfk047n-fname = 'GPART'.
  COLLECT t_tfk047n.
* and company code group
  t_tfk047n-mandt = sy-mandt.
  t_tfk047n-mgrup = i_fkkmavs-mgrup.
  t_tfk047n-fname = 'OPBUK'.
  COLLECT t_tfk047n.

* We want to have a currency as grouping
* When user did not specify WAERS in the grouping type
* we take the company code currency HWAER as forced grouping:
* (The field FKKMAVS-HWAER had to be filled with T001-WAERS
*  by the calling program!)
  READ TABLE t_tfk047n WITH KEY fname = 'WAERS'.
  IF sy-subrc <> 0.
    t_tfk047n-mandt = sy-mandt.
    t_tfk047n-mgrup = i_fkkmavs-mgrup.
    t_tfk047n-fname = 'HWAER'.
    COLLECT t_tfk047n.
  ENDIF.

* create the e_fkkmagrp
  LOOP AT t_tfk047n.
    CASE t_tfk047n-fname.
      WHEN 'MAHNN'.
*       Special case for new dunning level as grouping field
        PERFORM get_new_dunning_level USING l_fkkmavs
                CHANGING c_mahnn e_mstnn e_xlmst.
*       Put the new value into the respective field
        l_fkkmagrp-mahnn = c_mahnn.
      WHEN 'MSTNN'.
*       Special case for new dunning level Type as grouping field
        PERFORM get_new_dunning_level USING l_fkkmavs
                CHANGING c_mahnn e_mstnn e_xlmst.
*       Put the new value into the respective field
        l_fkkmagrp-mstnn = e_mstnn.
      WHEN OTHERS.
*       General case for fields of FKKMAVS
*       Transfer field values using field symbols
        IF NOT t_tfk047n-fname IS INITIAL. " do not use an empty field
*         Create the strings
          CONCATENATE 'L_FKKMAVS-' t_tfk047n-fname INTO h_source.
          CONCATENATE 'L_FKKMAGRP-' t_tfk047n-fname INTO h_dest.
*         assign the fields
          ASSIGN (h_source) TO <source>.
          ASSIGN (h_dest) TO <dest>.
*         shift values
          <dest> = <source>.
        ENDIF.
    ENDCASE.
  ENDLOOP.

* Fill the export structure
  e_fkkmagrp = l_fkkmagrp.

* Further grouping stuff is not relevant if we have only one item
  IF i_only_one_item IS INITIAL.

* It is possible to have different VKONT and/or different VTREF
* in one dunning letter ('convergent dunning')
* if the receivers are the same.
* In two cases we don't need to look for the receivers:
* 1. If fields ABWMA and ADRMA are used (for grouping)
*    then it is assumed that
*    the dunning receivers are not determined from the table control
*    in the master data (FKKVK_CORR for contract accounts).
* 2. If both fields VKONT and VTREF are used for grouping we don't need
*    to think about the convergent dunning.

* Look whether we need convergent dunning:
    DATA: l_rc1 LIKE sy-subrc, l_rc2 LIKE sy-subrc.
    READ TABLE t_tfk047n WITH KEY  mandt = sy-mandt
                                   mgrup = i_fkkmavs-mgrup
                                   fname = 'VKONT'.
    l_rc1 = sy-subrc.
    READ TABLE t_tfk047n WITH KEY  mandt = sy-mandt
                                   mgrup = i_fkkmavs-mgrup
                                   fname = 'VTREF'.
    l_rc1 = l_rc1 + sy-subrc.
    READ TABLE t_tfk047n WITH KEY  mandt = sy-mandt
                                   mgrup = i_fkkmavs-mgrup
                                   fname = 'ABWMA'.
    l_rc2 = sy-subrc.
    READ TABLE t_tfk047n WITH KEY  mandt = sy-mandt
                                   mgrup = i_fkkmavs-mgrup
                                   fname = 'ADRMA'.
    l_rc2 = l_rc2 + sy-subrc.

    IF l_rc1 <> 0 AND l_rc2 <> 0.
*     Now we have to look for the additional receivers.
*     We want to get all the receivers and their addresses
*     sorted into the field FKKMAVS-GRPTXT.
*     We have to use event 0770.

*     Build correspondence header (only neccessary fields)
*     in order to be able to use event 0770
      DATA: l_dfkkcoh TYPE dfkkcoh.
      DATA: t_dfkkcoh LIKE dfkkcoh OCCURS 1 WITH HEADER LINE.
      l_dfkkcoh-cotyp = '0003'.
      l_dfkkcoh-org_gpart = i_fkkmavs-gpart.
      l_dfkkcoh-gpart = i_fkkmavs-gpart.
      l_dfkkcoh-vkont = i_fkkmavs-vkont.
      l_dfkkcoh-vtref = i_fkkmavs-vtref.
      l_dfkkcoh-subap = i_fkkmavs-subap.

      READ TABLE t_fbstab_0770 INDEX 1.
      IF sy-subrc <> 0.
        PERFORM function_module_determine
                TABLES t_fbstab_0770
                USING  g_applk '0770'.
      ENDIF.
*   Execute event
      LOOP AT t_fbstab_0770.
        CALL FUNCTION t_fbstab_0770-funcc
          EXPORTING
            i_dfkkcoh = l_dfkkcoh
          TABLES
            t_dfkkcoh = t_dfkkcoh.
      ENDLOOP.
*     Where-used-list
      SET EXTENDED CHECK OFF.
      IF 1 = 0. CALL FUNCTION 'FKK_SAMPLE_0770'. ENDIF.
*     Call of FKK_SAMPLE_0770 not for all dunning grouping types
      SET EXTENDED CHECK ON.

*     For whole table determine receiver adress:
      LOOP AT t_dfkkcoh.
        CALL FUNCTION 'FKK_CORR_REC_ADR_DETERMINE'
          CHANGING
            c_dfkkcoh = t_dfkkcoh.
        MODIFY t_dfkkcoh.
      ENDLOOP.

      SORT t_dfkkcoh BY gpart adrnr.
      l_fkkmagrp-grptxt = ''.
      LOOP AT t_dfkkcoh.
        CONCATENATE l_fkkmagrp-grptxt t_dfkkcoh-gpart t_dfkkcoh-adrnr
                    INTO l_fkkmagrp-grptxt.
*       At least five receivers and their respective addresses
*       can be stored in the addtional gouping text. If the
*       GPART and ADRNR are shorter than full length 10,
*       more than five fit into GRPTXT.
*       It will probably not occur that we have so many receivers
*       that they do not fit into GRPTXT
        IF sy-subrc = 4. EXIT. ENDIF.    " exit from LOOP
      ENDLOOP.
    ENDIF.
  ENDIF.

* Event 0309 for changing the grouping fields
  PERFORM event_0309 USING i_fkkmavs
                           i_para_0300
                     CHANGING l_fkkmagrp.
* Fill the export structure
  e_fkkmagrp = l_fkkmagrp.

ENDFUNCTION.


*---------------------------------------------------------------------*
*      Form  EVENT_0306
*---------------------------------------------------------------------*
FORM event_0309 USING    p_fkkmavs    TYPE fkkmavs
                         p_para_0300  TYPE fkkma_0300
                CHANGING p_fkkmagrp   TYPE fkkmagrp.

  DATA l_applk TYPE fkkko-applk.
  STATICS lt_fbstab_0309 TYPE tfkfbc OCCURS 0 WITH HEADER LINE.
  STATICS s_func_modules_determined TYPE xfeld VALUE IS INITIAL.

  IF s_func_modules_determined IS INITIAL.
    IF p_para_0300-applk IS INITIAL.
      CALL FUNCTION 'FKK_GET_APPLICATION'
        IMPORTING
          e_applk = l_applk.
    ELSE.
      l_applk = p_para_0300-applk.
    ENDIF.
    CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
      EXPORTING
        i_fbeve  = '0309'
        i_applk  = l_applk
      TABLES
        t_fbstab = lt_fbstab_0309
      EXCEPTIONS
        OTHERS   = 0.
    s_func_modules_determined = 'X'.
  ENDIF.
  LOOP AT lt_fbstab_0309.
    CALL FUNCTION lt_fbstab_0309-funcc
      EXPORTING
        i_fkkmavs   = p_fkkmavs
        i_para_0300 = p_para_0300
      CHANGING
        c_fkkmagrp  = p_fkkmagrp.
  ENDLOOP.
* Verwendungsnachweis
  SET EXTENDED CHECK OFF.
  IF 1 = 0.  CALL FUNCTION 'FKK_SAMPLE_0309'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                               " EVENT_0309
