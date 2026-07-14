*----------------------------------------------------------------------*
***INCLUDE LFKKMACFCSMKF01 .
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  LOCK_UNLOCK_ITEM
*&---------------------------------------------------------------------*
*       Changes a state from LOCK to UNLOCK or vise versa
*----------------------------------------------------------------------*
*      <-->T_APPL_ITEM_ITAB  Listtable of all items in list
*      -->I_APPLOBJ          Application object, for CFC-Toolbox-calls
*      -->OLD_STATE     old state
*      -->NEW_STATE     new state
*----------------------------------------------------------------------*
FORM LOCK_UNLOCK_ITEM TABLES
               T_APPL_ITEM_ITAB STRUCTURE FKKMACFCSMK_DISPL
               LT_MARKED_ITEMS STRUCTURE FKKMACFCSMK_DISPL
         USING I_APPLOBJ LIKE CFC_APPLOBJ
               OLD_STATE LIKE CFC_STATE_TABINCL-STATE
               NEW_STATE LIKE CFC_STATE_TABINCL-STATE.

*-Initialisierung
  REFRESH LT_MARKED_ITEMS.

*-Ueber alle Posten: Unterscheidung in markierte und nicht
*-markierte Posten; fuer t_appl_item_itab wird der Ursprungszustand
*-wiederhergestellt
  LOOP AT T_APPL_ITEM_ITAB.

* -- check which entries are marked
    IF T_APPL_ITEM_ITAB-MARK = TRUE AND
       T_APPL_ITEM_ITAB-STATE = OLD_STATE.
* ---- lock all the free items
      APPEND T_APPL_ITEM_ITAB TO LT_MARKED_ITEMS.
* ---- clear markfield at table line
    ENDIF.

    T_APPL_ITEM_ITAB-MARK = FALSE.
    MODIFY T_APPL_ITEM_ITAB.

  ENDLOOP.

*-Berechtigungspruefung fuer Sperren/Entsperren fuer markierte Posten
  PERFORM CHECK_AUTHORITY TABLES LT_MARKED_ITEMS
                               USING I_APPLOBJ
                                     GC_ACTVT_LOCK.

*-Neuen Status aus Toolbox ermitteln
  CALL FUNCTION 'CFC_STATE_SET'
              EXPORTING
                   I_APPLOBJ        = I_APPLOBJ
                   I_STATE          = NEW_STATE
*                  I_LOCKUSER       = sy-uname
*                  IX_UPDATE_DB     = 'X'
                   IX_ADMIN_CALLING = GX_ADMIN_CALLING
              TABLES
                   T_APPL_TAB       = LT_MARKED_ITEMS.

*-veraenderte Zeilen (neuer Status) zurueckspielen
  LOOP AT LT_MARKED_ITEMS.
    MODIFY T_APPL_ITEM_ITAB FROM LT_MARKED_ITEMS
           TRANSPORTING STATE ICON LOCK_USER LOCK_LIMIT
           WHERE VKONT = LT_MARKED_ITEMS-VKONT AND
                 GPART = LT_MARKED_ITEMS-GPART.
  ENDLOOP.

ENDFORM.                               " LOCK_SELECTED_ITEMS
*&---------------------------------------------------------------------*
*&      Form  GET_ONE_MARKED_ITEM
*&---------------------------------------------------------------------*
*       search one marked item. If there are more or none
*       get the item cursor line
*----------------------------------------------------------------------*
*      -->P_T_APPL_ITEM_ITAB  text                                     *
*      <--e_MARKED_ITEM  text                                       *
*----------------------------------------------------------------------*
FORM GET_ONE_MARKED_ITEM TABLES T_APPL_ITEM_ITAB
                                   STRUCTURE FKKMACFCSMK_DISPL
                            USING  L_CURSOR_INDEX LIKE SY-TABIX
                         CHANGING E_MARKED_ITEM LIKE SY-TABIX.

  CLEAR E_MARKED_ITEM.

  LOOP AT T_APPL_ITEM_ITAB WHERE MARK = TRUE.

    IF NOT E_MARKED_ITEM IS INITIAL.
* ----- more than one item marked -> exit.
      CLEAR E_MARKED_ITEM.
      EXIT.
    ELSE.
      E_MARKED_ITEM = SY-TABIX.
    ENDIF.

  ENDLOOP.

*  delete all markfields
  LOOP AT T_APPL_ITEM_ITAB WHERE MARK = TRUE.
    T_APPL_ITEM_ITAB-MARK = FALSE.
    MODIFY T_APPL_ITEM_ITAB.
  ENDLOOP.


  IF E_MARKED_ITEM IS INITIAL.
* -- more than one or none is marked
*    read table t_appl_item_itab index l_cursor_index
*               into e_marked_item.
        CALL FUNCTION 'CFC_MESSAGE_STORE'
             EXPORTING
                  I_MSGID = GC_MSGID_CFC
                  I_MSGTY = GC_MSG_SUCCESS
                  I_MSGNO = '081'.
        IF 1 = 2.
          MESSAGE I081(>CFC).
        ENDIF.
        EXIT.



  ENDIF.



ENDFORM.                               " GET_ONE_MARKED_ITEM
*&---------------------------------------------------------------------*
*&      Form  GET_MARKED_ITEMS
*&---------------------------------------------------------------------*
*        get marked items
*----------------------------------------------------------------------*
*      -->T_APPL_ITEM_ITAB  all items
*      -->T_MARKED_ITEMS    free items
*----------------------------------------------------------------------*
FORM GET_MARKED_ITEMS TABLES
                      T_APPL_ITEM_ITAB  STRUCTURE FKKMACFCSMK_DISPL
                      T_MARKED_ITEMS STRUCTURE FKKMACFCSMK_DISPL.

  REFRESH T_MARKED_ITEMS.
  LOOP AT T_APPL_ITEM_ITAB.

* -- check which entries are marked
    IF T_APPL_ITEM_ITAB-MARK = TRUE.
      APPEND T_APPL_ITEM_ITAB TO T_MARKED_ITEMS.
    ENDIF.
  ENDLOOP.

ENDFORM.                               " GET_MARKED_ITEMS
*&---------------------------------------------------------------------*
*&      Form  CLARIFY_ITEMS
*&---------------------------------------------------------------------*
*       Call clarify function for Payment-Lot
*----------------------------------------------------------------------*
*      -->LT_ITEMS   items to clarify (only marked)
*----------------------------------------------------------------------*
FORM CLARIFY_ITEMS TABLES PT_ITEMS STRUCTURE FKKMACFCSMK_DISPL
                   USING I_APPLOBJ LIKE CFC_APPLOBJ
                CHANGING EX_EXIT_DIALOG LIKE BOOLE-BOOLE.

 DATA: PT_MARKED_ITEMS LIKE FKKMACFCSMK_DISPL OCCURS 0 WITH HEADER LINE,
       LT_LOCKED_ITEMS LIKE FKKMACFCSMK_DISPL OCCURS 0 WITH HEADER LINE,
       L_DETAIL_OKCODE LIKE SY-UCOMM.

*-ersten markierten Eintrag lesen (pt_items = alle Eintraege des ALV,
*-pt_marked_items = markierte Eintraege) und alle Eintraege mit
*-identischer GPART VKONT Kombination ebenfalls markieren
  PERFORM GET_FIRST_MARKED_ITEM TABLES PT_ITEMS
                                  PT_MARKED_ITEMS.

*-falls kein Posten markiert: Infomeldung
  IF PT_MARKED_ITEMS[] IS INITIAL.
    CALL FUNCTION 'CFC_MESSAGE_STORE'
         EXPORTING
              I_MSGID = GC_MSGID_CFC
              I_MSGTY = GC_MSG_SUCCESS
              I_MSGNO = '081'.
    IF 1 = 2.
      MESSAGE I081(>CFC).
    ENDIF.
    EXIT.
  ENDIF.

*-Posten, die bearbeitet werden sollen SPERREN
  PERFORM LOCK_UNLOCK_ITEM TABLES PT_MARKED_ITEMS
                                  LT_LOCKED_ITEMS
                            USING I_APPLOBJ
                                  GC_STATE_FREE
                                  GC_STATE_IN_WORK.

*  check authority for posting
  PERFORM CHECK_AUTHORITY TABLES PT_MARKED_ITEMS
                               USING I_APPLOBJ
                                     GC_ACTVT_POST.

*  Refresh state from DB
  CALL FUNCTION 'CFC_STATE_REFRESH_FROM_DB'
       EXPORTING
            I_APPLOBJ       = I_APPLOBJ
            I_NO_ITEM_STATE = GC_STATE_CLEARED
       TABLES
            T_APPL_TAB      = PT_MARKED_ITEMS.

*  set icon dependending on state and lock-user
  CALL FUNCTION 'CFC_SET_ICON_FOR_DISPLAY'
       EXPORTING
            I_APPLOBJ  = I_APPLOBJ
       TABLES
            T_APPL_TAB = PT_MARKED_ITEMS.

*  update state in orginal table
  LOOP AT PT_MARKED_ITEMS.
    MODIFY PT_ITEMS FROM PT_MARKED_ITEMS
           TRANSPORTING STATE ICON LOCK_USER LOCK_LIMIT
           WHERE VKONT = PT_MARKED_ITEMS-VKONT AND
                 GPART = PT_MARKED_ITEMS-GPART.
  ENDLOOP.

*  Now check if state is ok for clarification
  CALL FUNCTION 'CFC_CHECK_ITEM_STATE'
       EXPORTING
            I_APPLOBJ    = I_APPLOBJ
       TABLES
            T_APPL_TAB   = PT_MARKED_ITEMS
       EXCEPTIONS
            LOCKED_ITEMS = 1.

  IF SY-SUBRC <> 0.
* -- Only clarify if all the items are ok
    CALL FUNCTION 'CFC_MESSAGE_STORE'
         EXPORTING
              I_MSGID = GC_MSGID_CFC
              I_MSGTY = GC_MSG_INFO
              I_MSGNO = '065'.
    IF 1 = 2.
      MESSAGE I065(>CFC).
    ENDIF.
    EXIT.
  ENDIF.

*  If no error occured to this point -> all marked items are locked
*   by current user, so all items can cleared

*  Now set a ENQUEUE-Lock to provide the item from changing by a
*  super-user at the same time
  DATA L_LOCKKEY LIKE CFC_LOCKS-ITEMKEY.

  READ TABLE PT_MARKED_ITEMS INDEX 1.

  CALL FUNCTION 'CFC_ENQUEUE_ITEM'
       EXPORTING
            I_APPLOBJ    = I_APPLOBJ
            I_APPL_ITEM  = PT_MARKED_ITEMS
       IMPORTING
            E_LOCKKEY    = L_LOCKKEY
       EXCEPTIONS
            FOREIGN_LOCK = 1
            OTHERS       = 2.

  IF SY-SUBRC <> 0.
* -- Item is locked by another user
    CALL FUNCTION 'CFC_MESSAGE_STORE'
         EXPORTING
              I_MSGID = GC_MSGID_CFC
              I_MSGTY = GC_MSG_INFO
              I_MSGNO = '065'.
    IF 1 = 2.
      MESSAGE I065(>CFC).
    ENDIF.
    EXIT.
  ENDIF.

*  At hhis point: Item is locked by state and by ENQUEUE -> Item can
*  clarified
  DATA: L_TEXT(50), L_ANSWER(10).
  DATA: L_DOC_NUMBER LIKE FKKOP-OPBEL.

  READ TABLE PT_MARKED_ITEMS INDEX 1.

*  Call detail function for clarification of one item
*   call function 'FKK_PAYMENT_BATCH_CLARIFY_ITEM'
*        exporting
*             i_vkont = pt_marked_items-vkont                        " ?
*             i_posza = pt_marked_items-posza                         ?
*        importing
*             e_okcod = l_detail_okcode
*        exceptions
*             others = 1.
  SET PARAMETER ID 'KTO' FIELD PT_MARKED_ITEMS-VKONT.
  SET PARAMETER ID 'BPA' FIELD PT_MARKED_ITEMS-GPART.
  CALL TRANSACTION 'CAA2' AND SKIP FIRST SCREEN.

  SELECT SINGLE * FROM FKKVKP WHERE GPART = PT_MARKED_ITEMS-GPART
                              AND   VKONT = PT_MARKED_ITEMS-VKONT.

  CALL FUNCTION 'CFC_PROCESS_EVENT_AFTER_CF'
       EXPORTING
            I_OBJAP            = 'MKON'
            I_APPLICATION_ITEM = FKKVKP.


  IF SY-SUBRC <> 0.
    CALL FUNCTION 'CFC_MESSAGE_STORE'
         EXPORTING
              I_MSGID = SY-MSGID
              I_MSGTY = SY-MSGTY
              I_MSGNO = SY-MSGNO
              I_MSGV1 = SY-MSGV1
              I_MSGV2 = SY-MSGV2
              I_MSGV3 = SY-MSGV3
              I_MSGV4 = SY-MSGV4.
  ENDIF.

  IF L_DETAIL_OKCODE = 'END'.
    EX_EXIT_DIALOG = TRUE.
  ELSE.
    EX_EXIT_DIALOG = FALSE.
  ENDIF.

  TABLES: DFKKMACFCSMK.
  REFRESH PT_MARKED_ITEMS.
* update item from database
  SELECT * FROM DFKKMACFCSMK
         WHERE VKONT = PT_MARKED_ITEMS-VKONT AND
               GPART = PT_MARKED_ITEMS-GPART.
    MOVE-CORRESPONDING DFKKMACFCSMK TO PT_MARKED_ITEMS.
    APPEND PT_MARKED_ITEMS.
  ENDSELECT.

*   L_TEXT = PT_MARKED_ITEMS.
*   CALL FUNCTION 'POPUP_TO_CONFIRM_STEP'
*        EXPORTING
**            DEFAULTOPTION  = 'Y'
*             TEXTLINE1      = L_TEXT
**            TEXTLINE2      = ' '
*             TITEL          = 'Hallo'
**            START_COLUMN   = 25
**            START_ROW      = 6
**            CANCEL_DISPLAY = 'X'
*        IMPORTING
*             ANSWER         = L_ANSWER.
*
*   IF L_ANSWER = 'J'.
** --- item clarified: -> set document number <> 0
*      L_DOC_NUMBER = '1111'.
*   ELSE.
*      CLEAR L_DOC_NUMBER.
*   ENDIF.

*  unmark item
*  pt_marked_items-mark = false.
*  modify pt_marked_items index 1.

*  Now DEQUEUE Item
  CALL FUNCTION 'CFC_DEQUEUE_ITEM'
       EXPORTING
            I_APPLOBJ   = I_APPLOBJ
            I_APPL_ITEM = PT_MARKED_ITEMS
            I_LOCKKEY   = L_LOCKKEY.

*  Now update the item state from DB
  CALL FUNCTION 'CFC_STATE_REFRESH_FROM_DB'
       EXPORTING
            I_APPLOBJ  = I_APPLOBJ
       TABLES
            T_APPL_TAB = PT_MARKED_ITEMS[].

*  set icon dependending on state and lock-user
  CALL FUNCTION 'CFC_SET_ICON_FOR_DISPLAY'
       EXPORTING
            I_APPLOBJ  = I_APPLOBJ
       TABLES
            T_APPL_TAB = PT_MARKED_ITEMS.

*  modify original table (pt_items) with cleared items (pt_marked_items)
  LOOP AT PT_MARKED_ITEMS.
    LOOP AT PT_ITEMS WHERE VKONT = PT_MARKED_ITEMS-VKONT
                     AND   GPART = PT_MARKED_ITEMS-GPART
                     AND   LAUFI = PT_MARKED_ITEMS-LAUFI
                     AND   LAUFD = PT_MARKED_ITEMS-LAUFD.
      MODIFY PT_ITEMS FROM PT_MARKED_ITEMS.
    ENDLOOP.
  ENDLOOP.
ENDFORM.                               " CLARIFY_ITEMS
*&---------------------------------------------------------------------*
*&      Form  MARK_CLICKED_ITEM
*&---------------------------------------------------------------------*
*       mark the item at cursor position and unmark all others
*----------------------------------------------------------------------*
*      -->T_APPL_ITEM_ITAB  text                                     *
*----------------------------------------------------------------------*
FORM MARK_CLICKED_ITEM TABLES T_APPL_ITEM_ITAB
                                  STRUCTURE FKKMACFCSMK_DISPL
                        USING P_INDEX LIKE SY-TABIX.

*   first unmark all marked items
  LOOP AT T_APPL_ITEM_ITAB WHERE MARK = TRUE.
    T_APPL_ITEM_ITAB-MARK = FALSE.
    MODIFY T_APPL_ITEM_ITAB.
  ENDLOOP.

* - PICK/F2/Double-click at cursor position
  READ TABLE T_APPL_ITEM_ITAB INDEX P_INDEX.
  T_APPL_ITEM_ITAB-MARK = TRUE.
  MODIFY T_APPL_ITEM_ITAB INDEX P_INDEX.

ENDFORM.                               " MARK_CLICKED_ITEM
*&---------------------------------------------------------------------*
*&      Form  CHECK_LOCK_AUTHORITY
*&---------------------------------------------------------------------*
*       check lock/unlock authority
*----------------------------------------------------------------------*
*      -->IT_MARKED_ITEMS  marked application items
*----------------------------------------------------------------------*
FORM CHECK_AUTHORITY TABLES IT_MARKED_ITEMS
                                STRUCTURE FKKMACFCSMK_DISPL
                          USING I_APPLOBJ LIKE CFC_APPLOBJ
                                I_ACTVT LIKE TACT-ACTVT.

  CALL FUNCTION 'CFC_AUTHORITY_CHECK'
          EXPORTING
               I_APPLOBJ           = I_APPLOBJ
*               I_APPL_ITEM         =
               I_ACTVT             = I_ACTVT
               IX_SIMPLE_CHECK     = TRUE
          TABLES
               T_APPL_TAB          = IT_MARKED_ITEMS
          EXCEPTIONS
               NOT_AUTHORIZED      = 1.

  IF SY-SUBRC = 1.
* -- Not authorized for this activity
    CALL FUNCTION 'CFC_MESSAGE_STORE'
         EXPORTING
              I_MSGID = GC_MSGID_CFC
              I_MSGTY = GC_MSG_ERROR
              I_MSGNO = '075'
              I_MSGV1 = GC_ACTVT_DISPLAY.
  ENDIF.

ENDFORM.                               " CHECK_LOCK_AUTHORITY

*&---------------------------------------------------------------------*
*&      Form  GET_first_MARKED_ITEMS
*&---------------------------------------------------------------------*
*        get marked items
*----------------------------------------------------------------------*
*      -->T_APPL_ITEM_ITAB  all items
*      -->T_MARKED_ITEMS    free items
*----------------------------------------------------------------------*
FORM GET_FIRST_MARKED_ITEM TABLES
                      T_APPL_ITEM_ITAB  STRUCTURE FKKMACFCSMK_DISPL
                      T_MARKED_ITEMS STRUCTURE FKKMACFCSMK_DISPL.

*-Deklaration
  DATA: GPART LIKE FKKMACFCSMK_DISPL-GPART,
        VKONT LIKE FKKMACFCSMK_DISPL-VKONT.

*-Intialisierung
  REFRESH: T_MARKED_ITEMS.

*-ersten markierten Eintrag lesen
  READ TABLE T_APPL_ITEM_ITAB WITH KEY MARK = TRUE.
  IF SY-SUBRC = 0.

*-alle Klaerungsfaelle mit selber Gpart Vkont Kombination markieren
    GPART = T_APPL_ITEM_ITAB-GPART.
    VKONT = T_APPL_ITEM_ITAB-VKONT.
    LOOP AT T_APPL_ITEM_ITAB WHERE GPART = GPART
                             AND   VKONT = VKONT.
      T_APPL_ITEM_ITAB-MARK = 'X'.
      APPEND T_APPL_ITEM_ITAB TO T_MARKED_ITEMS.
    ENDLOOP.
  ENDIF.

ENDFORM.                               " GET_MARKED_ITEMS
*&---------------------------------------------------------------------*
*&      Form  UPDATE_CLARIFY_LOT_ON_DB
*&---------------------------------------------------------------------*
*       Stores all items for Clarification Lot at DB
*----------------------------------------------------------------------*
FORM UPDATE_CLARIFY_LOT_ON_DB.

*  Insert new Lines for Clarification
*   INSERT (GC_CLARIFY_TABNAME) FROM TABLE GT_Dfkkmacfcsmk_ITEMS
*          ACCEPTING DUPLICATE KEYS.

*  INSERT Dfkkmacfcsmk FROM TABLE GT_Dfkkmacfcsmk_ITEMS
*         ACCEPTING DUPLICATE KEYS.

* check if some table lines should be updated
*   IF SY-SUBRC = 4.
* -- modify instead of insert to allow changing of items
  LOOP AT GT_DFKKMACFCSMK_ITEMS.
*    MODIFY (GC_CLARIFY_TABNAME) FROM TABLE GT_DFKKMACFCSMK_ITEMS.
     modify DFKKMACFCSMK from table gt_dfkkmacfcsmk_items.
  ENDLOOP.
*   ENDIF.

* refresh local memory for next storing
  REFRESH GT_DFKKMACFCSMK_ITEMS.
  G_PERFORM_ON_COMMIT_CALLED = FALSE.

ENDFORM.                               " UPDATE_CLARIFY_LOT_ON_DB
*&---------------------------------------------------------------------*
*&      Form  SAVE_Dfkkmacfcsmk_AT_LOCAL_MEM
*&---------------------------------------------------------------------*
*       Store entry in local mem for save at DB at commit
*----------------------------------------------------------------------*
*      -->C_LOCAL_MEM     Local memory for collecting items
*      -->I_DFfkkmacfcsmk    item to append at DB or update
*      -->IX_APPEND       append item without checking existence
*----------------------------------------------------------------------*
FORM SAVE_CF_AT_LOCAL_MEM_AND_DB TABLES C_LOCAL_MEM
                                          STRUCTURE DFKKMACFCSMK
                                      I_DFFKKMACFCSMK
                                          STRUCTURE DFKKMACFCSMK
                                 USING
                                       IX_APPEND LIKE BOOLE-BOOLE.

  IF IX_APPEND = TRUE.
* --- caller wants to append without checking existence
    APPEND I_DFFKKMACFCSMK TO C_LOCAL_MEM.
  ELSE.
* --- check existence:
    READ TABLE C_LOCAL_MEM WITH KEY GPART = I_DFFKKMACFCSMK-GPART
                                    VKONT = I_DFFKKMACFCSMK-VKONT.
    IF SY-SUBRC <> 0.
* ------ not in local mem -> append it
      LOOP AT I_DFFKKMACFCSMK.
        APPEND I_DFFKKMACFCSMK TO C_LOCAL_MEM.
      ENDLOOP.
    ELSE.
* ------ modify it
      MODIFY C_LOCAL_MEM FROM I_DFFKKMACFCSMK INDEX SY-TABIX.
    ENDIF.
  ENDIF.

*  check if perform DB update on commit is called
*   if g_perform_on_commit_called = false.                  "P
* --- call DB update form
  PERFORM UPDATE_CLARIFY_LOT_ON_DB.    "   on commit.   "P
* --- mark perform DB update on commit is called
*      g_perform_on_commit_called = true.                   "P
*   endif.                                                  "P

ENDFORM.                               " SAVE_Dfkkmacfcsmk_AT_LOCAL_MEM
