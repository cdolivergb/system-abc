*-------------------------------------------------------------------
***INCLUDE LFKMAFF0 .
*-------------------------------------------------------------------

*&---------------------------------------------------------------------*
*&      Form  FILL_EXCLUDE_TABLE_0400
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM FILL_EXCLUDE_TABLE_0400.
  REFRESH EXCLTAB.
* 4.1.99 StGr >>>>>
  IF XDISPLAY_0400 = 'X'.
* if not fkkmako-mdrkd is initial or xdisplay_0400 = 'X'.
* 4.1.99 StGr <<<<<
    EXCLTAB-OKCODE = 'EDIT'. APPEND EXCLTAB.
  ENDIF.
  IF H_DISPLAY_0400 = 'X'.
    EXCLTAB-OKCODE = 'SAVE'. APPEND EXCLTAB.
  ENDIF.
ENDFORM.                               " FILL_EXCLUDE_TABLE_0400
