*----------------------------------------------------------------------*
***INCLUDE LFKKDUTLO01 .
*----------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Module  set_cfc_control  OUTPUT
*&---------------------------------------------------------------------*
MODULE set_cfc_control OUTPUT.

  PERFORM set_cfc_control.

ENDMODULE.                 " set_cfc_control  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  get_data_from_cfc  OUTPUT
*&---------------------------------------------------------------------*
MODULE get_data_from_cfc OUTPUT.

  PERFORM get_data_from_cfc.

ENDMODULE.                 " get_data_from_cfc  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  status  OUTPUT
*&---------------------------------------------------------------------*
*       This module is not called. It serves as a where-used place
*       for Titlebar and Status
*&---------------------------------------------------------------------*
MODULE status OUTPUT. "#EC *

  SET TITLEBAR '100'.
* Status 3000 is dynamically assigned in FORM set_cfc_control!
  SET PF-STATUS '3000'.

ENDMODULE.                 " status  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  object_link  OUTPUT
*&---------------------------------------------------------------------*
MODULE object_link OUTPUT.

  PERFORM activate_object_link.

ENDMODULE.                 " object_link  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  get_descriptions  OUTPUT
*&---------------------------------------------------------------------*
MODULE get_descriptions OUTPUT.

  PERFORM get_descriptions.

ENDMODULE.                 " get_descriptions  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  deactivate_fields  OUTPUT
*&---------------------------------------------------------------------*
MODULE switch_fields OUTPUT.

  LOOP AT SCREEN.
    IF fkkdutl_displ-cotyp IS INITIAL.
*     Normal dunning
      IF screen-group1 = 'COR'.
*       Deactivate fields only relevant for correspondence dunning
        screen-active = 0.
      ELSE.
        screen-active = 1.
      ENDIF.
    ELSE.
*     Correspondence dunning
      IF screen-group1 = 'NOR'.
*       Deactivate fields only relevant for item dunning
        screen-active = 0.
      ELSE.
        screen-active = 1.
      ENDIF.
    ENDIF.
*   Show flag "Dringend" only if flag is set
    IF fkkdutl_displ-has_prio = ' ' AND
                  screen-name = 'FKKDUTL_DISPL-HAS_PRIO'.
      screen-active = 0.
    ENDIF.
*   Button to switch to change mode
    IF screen-name = 'BUTTON_CHANGE'.
      IF item_can_be_changed = yes.
        IF in_edit_mode = yes.
*         Do not show button because we are already in change mode
          screen-active = 0.
        ELSE.
*         Do nothing. Button will be shown.
        ENDIF.
      ELSE.
*       Item must not be changed. => Do not show button
        screen-active = 0.
      ENDIF.
    ENDIF.
*   Editable screen fiels
    IF screen-group2 = 'INP'.
      IF item_can_be_changed = yes AND in_edit_mode = yes.
        screen-input = 1.
      ELSE.
        screen-input = 0.
      ENDIF.
    ENDIF.
*   Dunning procedure VS Collection strategy        ">> Note 2360544
    IF screen-group1 = 'COL'.
      IF fkkdutl_displ-strat NE SPACE.
        screen-active = 1.
      ELSE.
        screen-active = 0.
      ENDIF.
    ENDIF.
    IF screen-group1 = 'PRO'.
      IF fkkdutl_displ-mahnv NE SPACE.
        screen-active = 1.
      ELSE.
        screen-active = 0.
      ENDIF.
    ENDIF.                                          "<< Note 2360544
    MODIFY SCREEN.
  ENDLOOP.

ENDMODULE.                 " deactivate_fields  OUTPUT
