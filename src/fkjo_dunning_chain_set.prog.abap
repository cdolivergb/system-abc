*&---------------------------------------------------------------------*
*& Report  FKJO_DUNNING_CHAIN_SET
*&
*&---------------------------------------------------------------------*
*&
*&
*&---------------------------------------------------------------------*

REPORT  FKJO_DUNNING_CHAIN_SET.

PARAMETERS:
  incl_run RADIOBUTTON GROUP drun USER-COMMAND drun,
  excl_run RADIOBUTTON GROUP drun.

TABLES:
  sscrfields.
DATA:
  excl TYPE c.

INITIALIZATION.

  CLEAR excl.
  IMPORT excl TO excl FROM DATABASE indx(jc) ID 'FKJO_DUNNING_RUN'.

  IF excl IS INITIAL.
    incl_run = 'X'.
  ELSE.
    excl_run = 'X'.
  ENDIF.

AT SELECTION-SCREEN.
  CASE sscrfields-ucomm.
    WHEN 'DRUN'.
      PERFORM switch_excl.
  ENDCASE.

START-OF-SELECTION.
  PERFORM switch_excl.

*&---------------------------------------------------------------------*
*&      Form  switch_excl
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM switch_excl.
  IF NOT incl_run IS INITIAL.
    excl = ' '.
  ELSE.
    excl = 'X'.
  ENDIF.

  EXPORT excl FROM excl TO DATABASE indx(jc) ID 'FKJO_DUNNING_RUN'.
ENDFORM.                    "switch_excl
