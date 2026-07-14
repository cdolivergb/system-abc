FUNCTION fkk_0336_percentage_limit.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FKKMAGRP) TYPE  FKKMAGRP
*"     VALUE(VBGUT) LIKE  TFK047A-VBGUT
*"     REFERENCE(I_CALC_ONLY) TYPE  XFELD OPTIONAL
*"  EXPORTING
*"     REFERENCE(DO_NOT_DUN) TYPE  BOOLE-BOOLE
*"     REFERENCE(PERCENTAGE_GROUP) TYPE  OPNPZ_KK
*"     REFERENCE(PERCENTAGE_LIMIT) TYPE  MINPZ_KK
*"     REFERENCE(ET_DFKKOP) TYPE  FKK_T_DFKKOP
*"  TABLES
*"      IT_FKKMAVS STRUCTURE  FKKMAVS
*"----------------------------------------------------------------------


* TODO:
* -  use FI-CA standard function modules for reading
*     relevant DFKKOP lines
* -  encapsulate calculation of group percentage


*-VBGUT = 0 :ignore credit for dunning percentage
*-VBGUT = 1 :consider credit for dunning percentage
*-VBGUT = 2 :do not dun dunning group if credit exists

  DATA:
    lin                   TYPE i,

    lv_sum_open           TYPE betrw_kk,
    lv_sum_cleared        TYPE betrw_kk,
    lv_sum_total          TYPE betrw_kk,
*    lv_open100            type betrw_kk,
*    lv_minpz_total        type betrw_kk,

    i_dfkkop              TYPE t_dfkkop,  " table of dfkkop
    wa_dfkkop             TYPE dfkkop,
    lv_percentage_int        TYPE f.


  CLEAR: percentage_group, do_not_dun.

*-check: it_fkkmavs empty?
  DESCRIBE TABLE it_fkkmavs LINES lin.
  CHECK lin > 0.

*-check: percentage limit is maintained?
 IF i_calc_only IS INITIAL.
  PERFORM get_percentage_limit
        USING    i_fkkmagrp
                 it_fkkmavs[]
        CHANGING percentage_limit.
  CHECK percentage_limit > 0.
 ENDIF.

*-actual work-------------------------------------------------------

*-get all open and cleared items that fit to mavs lines
*-this is a spot where customers could apply changes
  PERFORM get_all_relevant_items
    USING i_fkkmagrp it_fkkmavs[]
    CHANGING i_dfkkop.

*-check:
* VBGUT = 2 (do not dun if credit exists) and credit item present?
  LOOP AT i_dfkkop
      INTO wa_dfkkop
      WHERE betrw < 0.
    EXIT.
  ENDLOOP.

  IF sy-subrc = 0 AND vbgut = '2'.
    do_not_dun = 'X'.
    EXIT.
  ENDIF.

*-apply filter to reduce amount of items if needed.
*-this is a spot where customers could apply changes
  PERFORM apply_filter USING vbgut CHANGING i_dfkkop.

*-check: any items left?
  DESCRIBE TABLE i_dfkkop LINES lin.
  CHECK lin > 0.



*-now to the question:
* IS THE EVALUATED PERCENTAGE LESS THAN THE PERCENTAGE LIMIT?

* one way: (sum_open * 100) / sum_total <? percentage_limit
  CALL FUNCTION 'FKK_OPEN_AMOUNT_OF_GROUP'
    EXPORTING
      it_dfkkop    = i_dfkkop
      iv_waers     = i_fkkmagrp-hwaer
    IMPORTING
      amount_open  = lv_sum_open
      amount_total = lv_sum_total.
*-(last) check: avoid division by zero
* should not happen!!
  CHECK lv_sum_total <> 0.

* workaround for percentage group field (only one decimal):
* store the result in a temporary variable
  COMPUTE lv_percentage_int = 100 * lv_sum_open / lv_sum_total.

* last safety check
  IF lv_percentage_int >= '99.95'.
    lv_percentage_int = '99.9'.
  ENDIF.

* value should fit now
  MOVE lv_percentage_int TO percentage_group.

  IF i_calc_only IS INITIAL.
    IF percentage_group < percentage_limit.
      do_not_dun = 'X'.
    ENDIF.
  ENDIF.

  IF et_dfkkop IS REQUESTED.
    MOVE i_dfkkop TO et_dfkkop.
  ENDIF.

** alternative (due to rounding issues):
**          sum_open * 100 <? percentage_limit * sum_total
*
*
*  perform calculate_sums using     i_dfkkop
*                         changing  lv_sum_open
*                                   lv_sum_cleared.
*
*  compute lv_sum_total   = lv_sum_open + lv_sum_cleared.
*  compute lv_open100     = lv_sum_open * 100.
*  compute lv_minpz_total = percentage_limit * lv_sum_total.
*
*  if lv_open100 < lv_minpz_total.
*    do_not_dun = 'X'.
*  endif.


ENDFUNCTION.



*-------------------- subroutines ----------------------------



*&--------------------------------------------------------------------*
*&      Form  get_percentage_limit
*&--------------------------------------------------------------------*
*       text
*---------------------------------------------------------------------*
*      -->P_I_FKKMAGRtext
*      -->P_PERCENTAGtextMIT
*---------------------------------------------------------------------*
FORM get_percentage_limit  USING    p_i_fkkmagrp TYPE fkkmagrp
                                    p_it_fkkmavs TYPE t_fkkmavs
                           CHANGING p_percentage_limit TYPE minpz_kk.

  DATA: wa_tfk047b TYPE tfk047b,
        it_fkkmavs2 TYPE t_fkkmavs,
        wa_fkkmavs2 LIKE LINE OF it_fkkmavs2.

  CLEAR p_percentage_limit.

  IF NOT p_i_fkkmagrp-mahnn IS INITIAL.
    CALL FUNCTION 'FKK_GET_TFK047'
      EXPORTING
        i_mahnv     = p_i_fkkmagrp-mahnv
        i_mahns     = p_i_fkkmagrp-mahnn
      IMPORTING
        e_tfk047b   = wa_tfk047b
      EXCEPTIONS
        no_tfk047b  = 1
        param_error = 2
        OTHERS      = 3.

  ELSE.
*  -get the dunning proposal line with highest future dunning level
    it_fkkmavs2[] = p_it_fkkmavs[].
    SORT it_fkkmavs2 BY mahnn DESCENDING.
    LOOP AT it_fkkmavs2 INTO wa_fkkmavs2.
      EXIT.
    ENDLOOP.

*  -read appropriate customizing line
    CALL FUNCTION 'FKK_GET_TFK047'
      EXPORTING
        i_mahnv     = wa_fkkmavs2-mahnv
        i_mahns     = wa_fkkmavs2-mahnn
      IMPORTING
        e_tfk047b   = wa_tfk047b
      EXCEPTIONS
        no_tfk047b  = 1
        param_error = 2
        OTHERS      = 3.
  ENDIF.

  CHECK sy-subrc = 0.

  p_percentage_limit = wa_tfk047b-minpz.

ENDFORM.                    " get_percentage_limit



*&--------------------------------------------------------------------*
*&      Form  get_all_relevant_items
*&--------------------------------------------------------------------*
*       text
*---------------------------------------------------------------------*
*      -->P_I_FKKMAGRtext
*      -->P_I_FKKMAVStext
*      -->P_I_DFKKOP text
*---------------------------------------------------------------------*
FORM get_all_relevant_items  USING    p_i_fkkmagrp TYPE fkkmagrp
                                      p_it_fkkmavs TYPE t_fkkmavs
                             CHANGING p_i_dfkkop   TYPE t_dfkkop.

  DATA: it_fkkmavs_reduced TYPE t_fkkmavs,
        it_fkkop           TYPE TABLE OF fkkop,

        wa_fkkmavs         TYPE fkkmavs,
        wa_dfkkop          TYPE dfkkop,
        wa_fkkop           TYPE fkkop.

*-do not change original table
  it_fkkmavs_reduced[] = p_it_fkkmavs[].

*-find out if OPBEL or OPBEL+OPUPK are the delimiters
*- by determining if OPUPK is filled or not
  IF NOT p_i_fkkmagrp-opupk IS INITIAL.

*-  item is entity
*-  remove duplicates => OPBEL+OPUPK only once in table
    DELETE ADJACENT DUPLICATES
      FROM it_fkkmavs_reduced
      COMPARING opbel opupk.

*-  determine all subitems to given OPBEL/OPUPK lines
    LOOP AT it_fkkmavs_reduced INTO wa_fkkmavs.
      CALL FUNCTION 'FKK_BP_LINE_ITEMS_SELECT'
        EXPORTING
          i_opbel       = wa_fkkmavs-opbel
          i_opupk       = wa_fkkmavs-opupk
          i_clear_table = 'X'
        TABLES
          pt_fkkop      = it_fkkop.

      LOOP AT it_fkkop INTO wa_fkkop.
        MOVE-CORRESPONDING wa_fkkop TO wa_dfkkop.
        APPEND wa_dfkkop TO p_i_dfkkop.
      ENDLOOP.
    ENDLOOP.

  ELSE.
*   document is entity
*-  remove duplicates => OPBEL only once in table
    DELETE ADJACENT DUPLICATES
      FROM it_fkkmavs_reduced
      COMPARING opbel.

*-determine all open/cleared items to given documents
    LOOP AT it_fkkmavs_reduced INTO wa_fkkmavs.
      CALL FUNCTION 'FKK_BP_LINE_ITEMS_SELECT'
        EXPORTING
          i_opbel       = wa_fkkmavs-opbel
          i_clear_table = 'X'
        TABLES
          pt_fkkop      = it_fkkop.

      LOOP AT it_fkkop INTO wa_fkkop.
        MOVE-CORRESPONDING wa_fkkop TO wa_dfkkop.
        APPEND wa_dfkkop TO p_i_dfkkop.
      ENDLOOP.
    ENDLOOP.
  ENDIF.

ENDFORM.                    " get_all_relevant_items

*&--------------------------------------------------------------------

*&      Form  apply_filter
*&--------------------------------------------------------------------

*       text
*---------------------------------------------------------------------

*      -->VBGUT      text
*      -->P_I_DFKKOP_text
*---------------------------------------------------------------------

FORM apply_filter  USING vbgut LIKE tfk047a-vbgut
                   CHANGING p_i_dfkkop_all TYPE t_dfkkop.

  DATA: i_dfkkop_red TYPE t_dfkkop,
        wa_dfkkop TYPE dfkkop.

  CLEAR i_dfkkop_red.

*-apply filters that reduce the table
  LOOP AT p_i_dfkkop_all INTO wa_dfkkop.

*   filter for VBGUT
    CASE vbgut.
      WHEN 0. " ignore credit
        IF wa_dfkkop-betrw < 0.
          CONTINUE.
        ENDIF.
      WHEN 1. " consider credit -- do nothing
      WHEN 2. " do not dun -- this case has already been processed.
    ENDCASE.

*   filter for cleared payments (are not taken into account)
    IF wa_dfkkop-betrh < 0 AND wa_dfkkop-augst = '9'.
      CONTINUE.
    ENDIF.

**1st filter (sample)
*  if wa_dfkkop-[field1] is initial. "or similar
*    continue.
*  endif.
*
**2nd filter (sample)
*  if wa_dfkkop-[field2] > other_field. "or similar
*    continue.
*  endif.

* after all filters were processed successfully:
    APPEND wa_dfkkop TO i_dfkkop_red.
  ENDLOOP.

*-write back result
  p_i_dfkkop_all[] = i_dfkkop_red[].
ENDFORM.                    " apply_filter

*&--------------------------------------------------------------------*
*&      Form  calculate_sums
*&--------------------------------------------------------------------*
FORM calculate_sums USING    lt_dfkkop      TYPE t_dfkkop
                    CHANGING lv_sum_open    TYPE betrw_kk
                             lv_sum_cleared TYPE betrw_kk.

  DATA:
    wa_dfkkop             TYPE dfkkop.

  CLEAR: lv_sum_open, lv_sum_cleared.

  LOOP AT lt_dfkkop INTO wa_dfkkop.
    IF wa_dfkkop-augst = '9'.
*     do not consider cleared payments! (already done by filter)
      ADD wa_dfkkop-betrw TO lv_sum_cleared.
    ELSE.
      ADD wa_dfkkop-betrw TO lv_sum_open.

*     with open payments present: simulate clearing...
      IF wa_dfkkop-betrw < 0.
        SUBTRACT wa_dfkkop-betrw FROM lv_sum_cleared.
      ENDIF.
    ENDIF.
  ENDLOOP.

ENDFORM.                    "calculate_sums
