FUNCTION CFCSMK_CFC_EVENT_SEL_SCRN.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       IMPORTING
*"             VALUE(I_APPL_OBJ) LIKE  CFC_APPLOBJ
*"                             STRUCTURE  CFC_APPLOBJ
*"             VALUE(IX_ADMIN_CALLING) LIKE  BOOLE-BOOLE OPTIONAL
*"       TABLES
*"              FIELDS_TAB STRUCTURE  RSDSFIELDS
*"       CHANGING
*"             VALUE(EXPRESSIONS) TYPE  RSDS_TEXPR
*"             VALUE(SEL_SCREEN_TITLE) LIKE  SY-TITLE
*"             VALUE(SEL_SCREEN_FRAME_TEXT) LIKE  SY-TITLE
*"----------------------------------------------------------------------

*break voigtp.

DATA: L_STATE_NOT_CLARF_EXPR TYPE RSDS_EXPR_TAB WITH HEADER LINE,
      L_EXPRESSIONS TYPE RSDS_TEXPR WITH HEADER LINE.

*  check if call is in admin mode
   CHECK IX_ADMIN_CALLING = FALSE.

*  set initial expression: state <> '03'
   L_STATE_NOT_CLARF_EXPR-FIELDNAME = 'STATE'.
   L_STATE_NOT_CLARF_EXPR-OPTION    = 'NE'.
   L_STATE_NOT_CLARF_EXPR-LOW       = '03'.
   CLEAR L_STATE_NOT_CLARF_EXPR-HIGH.
   APPEND L_STATE_NOT_CLARF_EXPR.

   L_EXPRESSIONS-TABLENAME = 'DFKKMACFCSMK'.
   L_EXPRESSIONS-EXPR_TAB[]  = L_STATE_NOT_CLARF_EXPR[].

   APPEND L_EXPRESSIONS TO EXPRESSIONS.

ENDFUNCTION.
