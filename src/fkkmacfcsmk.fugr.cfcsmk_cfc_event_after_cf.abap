FUNCTION CFCSMK_CFC_EVENT_AFTER_CF.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       IMPORTING
*"             VALUE(I_APPL_OBJ) LIKE  CFC_APPLOBJ-OBJAP
*"             VALUE(I_APPLICATION_ITEM) LIKE  FKKVKP
*"                             STRUCTURE  FKKVKP
*"----------------------------------------------------------------------

*  break voigtp.

*-Initialisierung
  DATA: L_ITEMS LIKE FKKMACFCSMK_DISPL OCCURS 1 WITH HEADER LINE,
       L_FKKMACFCSMK_DISPL LIKE FKKMACFCSMK_DISPL OCCURS 1 WITH HEADER
                                                                  LINE,
       L_DFKKMACFCSMK LIKE DFKKMACFCSMK OCCURS 1 WITH HEADER LINE,
       L_STATE LIKE CFC_STATE_TABINCL-STATE.

*-alten Stand des CFCS nachlesen (Daten sind in FKKVKP
*-bereits modifiziert)
  SELECT * FROM DFKKMACFCSMK
         INTO CORRESPONDING FIELDS OF L_FKKMACFCSMK_DISPL
                      WHERE GPART = I_APPLICATION_ITEM-GPART
                        AND VKONT = I_APPLICATION_ITEM-VKONT.
    L_FKKMACFCSMK_DISPL-STATE = '02'.
    APPEND L_FKKMACFCSMK_DISPL.
  ENDSELECT.

*-nur Eintraege, die im Klaerungsbestand sind, koennen auch geklaert
*-werden
  CHECK SY-SUBRC = 0.

*-wurde Konto auch wirklich geklaert?
  IF  I_APPLICATION_ITEM-MANSP <> L_FKKMACFCSMK_DISPL-MANSP
   OR I_APPLICATION_ITEM-STOPG <> L_FKKMACFCSMK_DISPL-STOPG
   OR I_APPLICATION_ITEM-STOPD <> L_FKKMACFCSMK_DISPL-STOPD.
    L_STATE = GC_STATE_CLEARED.
  ELSE.
*-Konto wurde nicht geklaert: don't change the state
    L_STATE = L_FKKMACFCSMK_DISPL-STATE.
  ENDIF.

*-Daten in FKKVKP sind bereits modifiziert und in i_application_item
*-vorhanden: neue Informationen uebergeben an l_fkkmacfcsmkdispl
  IF L_STATE = GC_STATE_CLEARED.
    LOOP AT L_FKKMACFCSMK_DISPL.
      MOVE-CORRESPONDING I_APPLICATION_ITEM TO L_FKKMACFCSMK_DISPL.
      MODIFY L_FKKMACFCSMK_DISPL.
    ENDLOOP.
  ENDIF.

  IF SY-SUBRC <> 0.
* -- Clarify-item not in Application-object-table
    CALL FUNCTION 'CFC_MESSAGE_STORE'
         EXPORTING
              I_MSGID = GC_MSGID_CFC
              I_MSGTY = GC_MSG_ABORT
              I_MSGNO = '080'
              I_MSGV1 = I_APPLICATION_ITEM-GPART
              I_MSGV2 = I_APPLICATION_ITEM-VKONT.
    EXIT.
    IF 1 = 2. MESSAGE A080(>CFC). ENDIF.
  ENDIF.

*-Store items in itab to call STATE-UPDATE function
  LOOP AT L_FKKMACFCSMK_DISPL.
    APPEND L_FKKMACFCSMK_DISPL TO L_ITEMS.
  ENDLOOP.

*  Get application object data
  DATA: L_APPL_OBJ_DATA LIKE CFC_V_APPLOBJ,
        L_CFC_APPLOBJ LIKE CFC_APPLOBJ.

  CALL FUNCTION 'CFC_APPLOBJ_GET'
       EXPORTING
            I_APPL_OBJ      = I_APPL_OBJ
       IMPORTING
            E_APPL_OBJ_DATA = L_APPL_OBJ_DATA.

  MOVE-CORRESPONDING L_APPL_OBJ_DATA TO L_CFC_APPLOBJ.

*  set state, but no DB update, because update will be done here
  CALL FUNCTION 'CFC_STATE_SET'
       EXPORTING
            I_APPLOBJ    = L_CFC_APPLOBJ
            I_STATE      = L_STATE
*            I_LOCKUSER   = SY-UNAME
            IX_UPDATE_DB = FALSE
            IX_ADMIN_CALLING = GX_ADMIN_CALLING
       TABLES
            T_APPL_TAB   = L_ITEMS.

*-Update auf dfkkmacfcsmk vorbereiten
  LOOP AT L_ITEMS.
    MOVE-CORRESPONDING L_ITEMS TO L_DFKKMACFCSMK.
    APPEND L_DFKKMACFCSMK.
  ENDLOOP.

*  save item at local mem and on DB at commit
  PERFORM SAVE_CF_AT_LOCAL_MEM_AND_DB TABLES GT_DFKKMACFCSMK_ITEMS
                                             L_DFKKMACFCSMK
                                      USING  FALSE.

ENDFUNCTION.
