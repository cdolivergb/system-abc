*----------------------------------------------------------------------*
***INCLUDE RFKKMA02_USER_COMMAND_0200I01 .
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Module  user_command_0200  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_0200 INPUT.

  SET LOCALE LANGUAGE sy-langu.
  TRANSLATE fkkmako-relgroup TO UPPER CASE.

  CASE ok-code.
    WHEN 'SAVE'.
      MOVE fkkmako-relgroup TO g_relgroup.
      LEAVE TO SCREEN 0.
    WHEN OTHERS.
      MOVE 'X' TO g_exit_command.
      LEAVE TO SCREEN 0.
  ENDCASE.

ENDMODULE.                 " user_command_0200  INPUT
*&---------------------------------------------------------------------*
*&      Module  exit_0200  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE exit_0200 INPUT.
  MOVE 'X' TO g_exit_command.
  LEAVE TO SCREEN 0.
ENDMODULE.                 " exit_0200  INPUT
*&---------------------------------------------------------------------*
*&      Module  status_0200  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE status_0200 OUTPUT.
  SET PF-STATUS '0200'.
  SET TITLEBAR '200'.
ENDMODULE.                 " status_0200  OUTPUT
*&---------------------------------------------------------------------*
*&      Module  init_0200  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE init_0200 OUTPUT.
  CLEAR: ok-code, g_exit_command.
ENDMODULE.                 " init_0200  OUTPUT
