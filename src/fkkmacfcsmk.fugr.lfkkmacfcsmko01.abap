*----------------------------------------------------------------------*
***INCLUDE LFKKMACFCSMKO01 .
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Module  GET_DATA_FROM_CFC  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE GET_DATA_FROM_CFC OUTPUT.
   CALL FUNCTION 'CFC_INFO_POPUP_ITEM_GET'
        IMPORTING
             E_APPL_ITEM = FKKMACFCSMK_DISPL.

ENDMODULE.                 " GET_DATA_FROM_CFC  OUTPUT
