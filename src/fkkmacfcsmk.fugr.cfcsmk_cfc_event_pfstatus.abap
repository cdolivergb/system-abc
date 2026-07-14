FUNCTION CFCSMK_CFC_EVENT_PFSTATUS.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       IMPORTING
*"             VALUE(I_APPL_OBJ) LIKE  CFC_APPLOBJ
*"                             STRUCTURE  CFC_APPLOBJ
*"       CHANGING
*"             VALUE(RT_EXTAB) TYPE  SLIS_T_EXTAB
*"----------------------------------------------------------------------

*break voigtp.

DATA: L_TITLE LIKE SY-TITLE,
      R_EXTAB TYPE SLIS_EXTAB.

*  if caller calls with table of items: Don't allow FCODE:
*  'Refresh from DB':
   IF GX_USE_ITEMTABLE = TRUE.
      R_EXTAB-FCODE = 'REFRSHDB'.
      APPEND R_EXTAB TO RT_EXTAB.
   ENDIF.

*  Set pf-status
   SET PF-STATUS GC_PF_STATUS EXCLUDING RT_EXTAB.

*  Get title information
   CALL FUNCTION 'CFC_FIELDSTAB_FOR_OBJAP'
        EXPORTING
             I_APPL_OBJ            = I_APPL_OBJ
        IMPORTING
             ALV_SCREEN_TITLE      = L_TITLE.

*  set title
   SY-TITLE = L_TITLE.

ENDFUNCTION.
