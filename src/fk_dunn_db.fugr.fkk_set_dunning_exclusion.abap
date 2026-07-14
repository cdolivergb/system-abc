FUNCTION FKK_SET_DUNNING_EXCLUSION.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FKKMAEX) TYPE  FKKMAEX OPTIONAL
*"     REFERENCE(IT_FKKOP) TYPE  FKKOP_T OPTIONAL
*"     REFERENCE(IT_FKKMAVS) TYPE  FKKMAVS_T OPTIONAL
*"----------------------------------------------------------------------

  DATA: ls_poken   TYPE tfkpkdunc,
        ls_fkkop   TYPE fkkop,
        ls_fkkmavs TYPE fkkmavs,
        ls_fkkmaex TYPE fkkmaex,
        lx_no_excl TYPE boolean,
        ls_tfk000c TYPE tfk000c.

  CHECK i_fkkmaex IS NOT INITIAL AND
        ( it_fkkop[] IS NOT INITIAL OR
          it_fkkmavs[] IS NOT INITIAL ).

  CALL FUNCTION 'FKK_DB_TFK000C_SINGLE'
    IMPORTING
      E_TFK000C       = ls_tfk000c.

  CHECK ls_tfk000c-xmaex IS NOT INITIAL.

  SELECT SINGLE * FROM tfkpkdunc INTO ls_poken
    WHERE poken = i_fkkmaex-poken.

  IF sy-subrc <> 0.

    IF i_fkkmaex-poken = '016'.
* in case of provider contract we already have a specific exclusion in gt_fkkmaex
      READ TABLE it_fkkop INDEX 1 INTO ls_fkkop.
      LOOP AT gt_fkkmaex INTO ls_fkkmaex where poken = '049' OR poken = '050' OR poken = '051' OR poken = '052'.
        IF ls_fkkmaex-laufd = i_fkkmaex-laufd AND
           ls_fkkmaex-laufi = i_fkkmaex-laufi AND
           ls_fkkmaex-gpart = ls_fkkop-gpart AND
           ls_fkkmaex-vkont = ls_fkkop-vkont AND
           ls_fkkmaex-opbel = ls_fkkop-opbel AND
           ls_fkkmaex-opupw = ls_fkkop-opupw AND
           ls_fkkmaex-opupk = ls_fkkop-opupk AND
           ls_fkkmaex-opupz = ls_fkkop-opupz.
          lx_no_excl = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.
    ENDIF.

    CHECK lx_no_excl = abap_false.

    MOVE-CORRESPONDING i_fkkmaex TO ls_fkkmaex.
    IF it_fkkop[] IS NOT INITIAL.
      LOOP AT it_fkkop INTO ls_fkkop.
        MOVE-CORRESPONDING ls_fkkop TO ls_fkkmaex.
        APPEND ls_fkkmaex TO gt_fkkmaex.
      ENDLOOP.
    ENDIF.

    IF it_fkkmavs[] IS NOT INITIAL.
      LOOP AT it_fkkmavs INTO ls_fkkmavs.
        MOVE-CORRESPONDING ls_fkkmavs TO ls_fkkmaex.
        APPEND ls_fkkmaex TO gt_fkkmaex.
      ENDLOOP.
    ENDIF.

  ENDIF.

ENDFUNCTION.
