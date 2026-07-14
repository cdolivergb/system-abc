FUNCTION fkk_sample_0367.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(T_FKKMAVS) TYPE  FKKMAVS_T
*"  CHANGING
*"     REFERENCE(C_VKNT1) TYPE  FKKMAGRP-VKNT1
*"     REFERENCE(C_STDBK) TYPE  FKKMAGRP-STDBK
*"----------------------------------------------------------------------

* Setze voraus, dass OPBUK und STDBK aus FKKVKP in FKKKMAVS
* gefüllt wurden!

  FIELD-SYMBOLS <fkkmavs> TYPE fkkmavs.
  DATA max_mahns TYPE fkkmavs-mahns.
  DATA first_vkont TYPE fkkmavs-vkont.
  DATA vkont_is_unique TYPE xfeld.
  DATA index_highest_mahns TYPE sy-tabix.

* When both values are available do nothing
  CHECK c_vknt1 IS INITIAL OR c_stdbk IS INITIAL.

  DESCRIBE TABLE t_fkkmavs.
  IF sy-tfill = 1.
*   Special case: Dunning goup with single item
    READ TABLE t_fkkmavs INDEX 1 ASSIGNING <fkkmavs>.
    c_vknt1 = <fkkmavs>-vkont.
    IF <fkkmavs>-stdbk IS INITIAL.
*     Old contract account master data resulted in no STDBK
*     Therefore the OPBUK must still be a real company code.
      c_stdbk = <fkkmavs>-opbuk.
    ELSE.
      c_stdbk = <fkkmavs>-stdbk.
    ENDIF.
  ENDIF.

* Determine maximum dunning level and whether VKONT is unique
  READ TABLE t_fkkmavs INDEX 1 ASSIGNING <fkkmavs>.

  IF c_vknt1 IS INITIAL.
    IF NOT g_flex_dunn_active IS INITIAL.
*     First line for flexible dunning. No dunning level logic.
      c_vknt1 = <fkkmavs>-vkont.
      IF c_stdbk IS INITIAL.
        IF <fkkmavs>-stdbk IS INITIAL.
          c_stdbk = <fkkmavs>-opbuk.
        ELSE.
          c_stdbk = <fkkmavs>-stdbk.
        ENDIF.
      ENDIF.
    ELSE.
      first_vkont = <fkkmavs>-vkont.
      vkont_is_unique = 'X'.
      CLEAR max_mahns.
      index_highest_mahns = 1.
      LOOP AT t_fkkmavs ASSIGNING <fkkmavs>.
        IF max_mahns < <fkkmavs>-mahns.
          index_highest_mahns = sy-tabix.
          max_mahns = <fkkmavs>-mahns.
        ENDIF.
        IF first_vkont <> <fkkmavs>-vkont.
          CLEAR vkont_is_unique.
        ENDIF.
      ENDLOOP.

      IF vkont_is_unique = 'X'.
        c_vknt1 = first_vkont.
        IF c_stdbk IS INITIAL.
*       Da das Vertragskonto eindeutig ist, ist es egal, aus
*       welcher Zeile der Buchungsreis gezogen wird.
          IF <fkkmavs>-stdbk IS INITIAL.
            c_stdbk = <fkkmavs>-opbuk.
          ELSE.
            c_stdbk = <fkkmavs>-stdbk.
          ENDIF.
        ENDIF.
      ELSE.
*     Vertragskonto ist nicht eindeutig.
        READ TABLE t_fkkmavs INDEX index_highest_mahns
                   ASSIGNING <fkkmavs>.
*     Wenn verschiedene Vertragskonten Posten mit der
*     hoechsten Mahnstufe haben, haben wir beliebiges davon.
        c_vknt1 = <fkkmavs>-vkont.
        IF c_stdbk IS INITIAL.
          IF <fkkmavs>-stdbk IS INITIAL.
            c_stdbk = <fkkmavs>-opbuk.
          ELSE.
            c_stdbk = <fkkmavs>-stdbk.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.
  ELSE.
*   We have a VKNT1. We only need to determine STDBK:
    IF c_stdbk IS INITIAL.
*     Take any line with this contract account
      IF <fkkmavs>-vkont <> c_vknt1.
*       Only read if we do not already have a suitable entry assigned.
        READ TABLE t_fkkmavs WITH KEY vkont = c_vknt1 " is not unique
                           ASSIGNING <fkkmavs>.
*       Do not check sy-subrc:
*       We didn't expect that we got a C_VKNT1 which is not in the list
      ENDIF.
      IF <fkkmavs>-stdbk IS INITIAL.
        c_stdbk = <fkkmavs>-opbuk.
      ELSE.
        c_stdbk = <fkkmavs>-stdbk.
      ENDIF.
    ENDIF.
  ENDIF.


ENDFUNCTION.
