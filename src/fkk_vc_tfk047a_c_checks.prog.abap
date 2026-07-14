*&---------------------------------------------------------------------*
*& Report  FKK_VC_TFK047A_C_CHECKS                                     *
*&                                                                     *
*&---------------------------------------------------------------------*
*&                                                                     *
*&                                                                     *
*&---------------------------------------------------------------------*

REPORT  fkk_vc_tfk047a_c_checks       .

INCLUDE lsvcmcod.


*---------------------------------------------------------------------*
*       FORM check_vertg_and_eritg                                    *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
FORM check_vertg_and_eritg.

  CONSTANTS: c_objname_047a_c TYPE vclstruc-object VALUE 'V_TFK047A_C',
             c_objname_047b_c TYPE vclstruc-object VALUE 'V_TFK047B_C'.
  DATA: l_error_flag047a_c TYPE vcl_flag_type,
        l_error_flag047b_c TYPE vcl_flag_type.
  DATA: l_v_tfk047a_c LIKE v_tfk047a_c,
        l_v_tfk047b_c LIKE v_tfk047b_c.
  DATA: lt_v_tfk047a_c LIKE v_tfk047a_c OCCURS 0,
        lt_v_tfk047b_c LIKE v_tfk047b_c OCCURS 0.
  DATA: l_mahnv047x LIKE tfk047b-mahnv,
        l_mahns047x LIKE tfk047b-mahns,
        l_mahnv047y LIKE tfk047b-mahnv,
        l_mahns047y LIKE tfk047b-mahns,
        l_mahne047y LIKE tfk047b-eritg.
  DATA: l_x_both_fields_filled TYPE xfeld,
        l_x_wrong_eritg TYPE xfeld.


* Get data table for all dunning procedures...
  PERFORM vcl_set_table_access_for_obj
          USING c_objname_047a_c
          CHANGING l_error_flag047a_c.
* ...and put it into a local table.
  IF l_error_flag047a_c IS INITIAL.
    lt_v_tfk047a_c[] = <vcl_total>[].
  ENDIF.
* Get data table for all dunning levels...
  PERFORM vcl_set_table_access_for_obj
          USING c_objname_047b_c
          CHANGING l_error_flag047b_c.
* ...and put it into a local table.
  IF l_error_flag047b_c IS INITIAL.
    lt_v_tfk047b_c[] = <vcl_total>[].
  ENDIF.

  CLEAR: l_x_both_fields_filled,
         l_x_wrong_eritg,
         l_mahne047y.

* Look at all dunning procedures for correspondence dunning
* (We do not consider item dunning here.)
  LOOP AT lt_v_tfk047a_c INTO l_v_tfk047a_c WHERE mvtyp = '05'.
*   (Fix value 05 is for corresp. dunning)
*   Look at every dunning level in this dunning procedure:
    SORT lt_v_tfk047b_c BY mahns.
    LOOP AT lt_v_tfk047b_c INTO l_v_tfk047b_c
                         WHERE mahnv = l_v_tfk047a_c-mahnv.
      IF l_v_tfk047b_c-vertg > 0 AND l_v_tfk047b_c-eritg > 0.
*       For this dunn. procedure/dunn. level both fields are filled.
        l_mahnv047x = l_v_tfk047b_c-mahnv.
        l_mahns047x = l_v_tfk047b_c-mahns.
        l_x_both_fields_filled = 'X'.
      ENDIF.
      IF l_v_tfk047b_c-eritg > 0.
*       eritg from this level has to be smaller or equal
*       than the level before
        IF NOT ( l_mahne047y IS INITIAL ) AND
          l_v_tfk047b_c-eritg > l_mahne047y.
          l_mahnv047y = l_v_tfk047b_c-mahnv.
          l_mahns047y = l_v_tfk047b_c-mahns.
          l_x_wrong_eritg = 'X'.
        ELSE.
          l_mahne047y = l_v_tfk047b_c-eritg.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDLOOP.

  IF l_x_both_fields_filled = 'X'.
*   Inform User via pop-up.
*   Sowohl Verzugs- als auch Erinnerungstage wurden hinterlegt
*   (MS &2/MV &1)
    MESSAGE i387(>3) WITH l_mahnv047x l_mahns047x.
  ENDIF.

  IF l_x_wrong_eritg = 'X'.
*   Inform User via pop-up.
*   Fehlerhafte Erinnerungstage wurden hinterlegt.
*   (MS &2/MV &1)
    MESSAGE i390(>3) WITH l_mahnv047y l_mahns047y.
  ENDIF.

ENDFORM.
