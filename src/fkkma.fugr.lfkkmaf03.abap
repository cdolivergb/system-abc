*----------------------------------------------------------------------*
***INCLUDE LFKKMAF03 .
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  create_dunning_lines_new_doc
*&---------------------------------------------------------------------*
*       Append dunning lines for new charges and interest to dunning
*       history
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_dunning_lines_new_doc.

  IF NOT <fkkmako>-mibel IS INITIAL.
    PERFORM fill_dunning_line_new_doc USING <fkkmako>-mibel.
  ELSEIF i_dunning_int IS NOT INITIAL.
    LOOP AT i_dunning_int ASSIGNING FIELD-SYMBOL(<ls_dunning_int>).
      PERFORM fill_dunning_line_new_doc USING <ls_dunning_int>-fkkko-opbel.
    ENDLOOP.
  ENDIF.
  IF NOT <fkkmako>-mg1bl IS INITIAL.
    PERFORM fill_dunning_line_new_doc USING <fkkmako>-mg1bl.
  ENDIF.
  IF NOT <fkkmako>-mg2bl IS INITIAL.
    PERFORM fill_dunning_line_new_doc USING <fkkmako>-mg2bl.
  ENDIF.
  IF NOT <fkkmako>-mg3bl IS INITIAL.
    PERFORM fill_dunning_line_new_doc USING <fkkmako>-mg3bl.
  ENDIF.

ENDFORM.                    " create_dunning_lines_new_doc
*&---------------------------------------------------------------------*
*&      Form  fill_dunning_line_new_doc
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM fill_dunning_line_new_doc USING u_opbel TYPE fkkmaze-opbel.

  DATA: wa_fkkko LIKE fkkko,
        wa_fkkop LIKE fkkop.

  DATA: lt_fkkop LIKE TABLE OF fkkop.


  CALL FUNCTION 'FKK_READ_DOCUMENT_FROM_BUFFER'
    EXPORTING
      i_opbel   = u_opbel
    IMPORTING
      e_fkkko   = wa_fkkko
    TABLES
      t_fkkop   = lt_fkkop
    EXCEPTIONS
      not_found = 1
      OTHERS    = 2.

  IF sy-subrc EQ 0.
    LOOP AT lt_fkkop INTO wa_fkkop.
      CLEAR i_fkkmaze.
      MOVE-CORRESPONDING <fkkmako> TO i_fkkmaze.
      MOVE-CORRESPONDING wa_fkkko  TO i_fkkmaze.
      MOVE-CORRESPONDING wa_fkkop  TO i_fkkmaze.
*     Dunning procedure was overwritten by wa_fkkop
      MOVE <fkkmako>-mahnv         TO i_fkkmaze-mahnv.
      MOVE '000'                   TO i_fkkmaze-mopupz.
      MOVE wa_fkkop-betrw          TO i_fkkmaze-mbetm.
      MOVE wa_fkkop-betrh          TO i_fkkmaze-mbeth.
      MOVE 'X'                     TO i_fkkmaze-dalin.
*     Dunning interest of the new documents should be 0.00
*     The value should not be taken from FKKMAKO
      CLEAR i_fkkmaze-mintm.            "Note 1157623
      CLEAR i_fkkmaze-mibel.

      APPEND i_fkkmaze.

* debt management implementation *********
      DATA lo_dm_badi TYPE REF TO badi_debt_set.
      TRY.
          GET BADI lo_dm_badi.

          IF lo_dm_badi IS BOUND.

            CALL BADI lo_dm_badi->fill_dunning_line
              EXPORTING
                is_mako = <fkkmako>
                is_maze = i_fkkmaze.

          ENDIF.

        CATCH cx_badi_not_implemented.
          " Do nothing because is not switched
      ENDTRY.
*******************************************

    ENDLOOP.
  ENDIF.

ENDFORM.                    " fill_dunning_line_new_doc
