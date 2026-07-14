*----------------------------------------------------------------------*
*   INCLUDE LFKMAI00                                                   *
*----------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0400  INPUT
*&---------------------------------------------------------------------*
MODULE user_command_0400 INPUT.

  DATA save_okcode TYPE sy-ucomm.

  save_okcode = ok-code.
  CLEAR ok-code.

  CASE save_okcode.
    WHEN 'SAVE'.
      AUTHORITY-CHECK OBJECT 'F_KKDU'
               ID 'FBTCH' FIELD '31'
               ID 'BEGRU' DUMMY.
      IF sy-subrc NE 0.
        MESSAGE e273.
        LEAVE TO SCREEN 0.
      ENDIF.
      IF g_mahnn_before_screen <> fkkmaze-mahnn.
*       Value has changed.
        PERFORM command_save_0400.
*       Success message. Changes saved.
        MESSAGE s005.
      ELSE.
*       Success message. No changes made.
        MESSAGE s304.
      ENDIF.
*     Return to the dunning history
      LEAVE TO SCREEN 0.
  ENDCASE.

ENDMODULE.                 " USER_COMMAND_0400  INPUT

*&---------------------------------------------------------------------*
*&      Module  EXIT_0400  INPUT
*&---------------------------------------------------------------------*
MODULE exit_0400 INPUT.
  LEAVE TO SCREEN 0.
ENDMODULE.                 " EXIT_0400  INPUT

*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0500  INPUT
*&---------------------------------------------------------------------*
MODULE user_command_0500 INPUT.
*   break voigtp.
  CASE ok-code.
    WHEN 'SAVE'.
      PERFORM command_save_0500.
      SET SCREEN 0.
      LEAVE SCREEN.
    WHEN 'VABR'.
      SET SCREEN 0.
      LEAVE SCREEN.
  ENDCASE.
  ok-code = space.

ENDMODULE.                 " USER_COMMAND_0500  INPUT
*
