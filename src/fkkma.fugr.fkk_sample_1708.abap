FUNCTION FKK_SAMPLE_1708.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(I_LOW) TYPE  C
*"     VALUE(I_HIGH) TYPE  C
*"     REFERENCE(I_BASICS) TYPE  FKK_MAD_BASICS OPTIONAL
*"     REFERENCE(I_INDEXSERVER) TYPE  INDEXSERVER_KK OPTIONAL
*"  TABLES
*"      T_COUNTER STRUCTURE  FKK_MASS_ACT_COUNT OPTIONAL
*"  CHANGING
*"     VALUE(C_TEST_NUM) TYPE  I
*"     VALUE(C_SUCCESS_NUM) TYPE  I
*"     VALUE(C_ERROR_NUM) TYPE  I OPTIONAL
*"  EXCEPTIONS
*"      ERROR_MESSAGE
*"----------------------------------------------------------------------

  DATA: KO_CURSOR     TYPE CURSOR,
        CURS_VALID    LIKE BOOLE-BOOLE,
        H_APPLK       LIKE TFKFBC-APPLK,
        OP_INDEX      LIKE SY-TABIX,
        DBCNT         LIKE SY-DBCNT,
        I_REQUEST_OK  LIKE BOOLE-BOOLE,
        I_COMRQ       LIKE BOOLE-BOOLE,
        LIN           TYPE P,
        LAST_VKONT    LIKE FKKVKP-VKONT,
        BELCNT        TYPE I,
        L_FAEDN_HIGH  LIKE FKKOP-FAEDN,
        L_RC          LIKE SY-SUBRC,
        RS_STAKZ      TYPE FKKR_STAKZ,
        RT_STAKZ      TYPE TABLE OF FKKR_STAKZ.

*-Typkonvertierungsdata------------------------------------------------
  DATA: VKONT_LOW LIKE FKKVK-VKONT.
  DATA: VKONT_HIGH LIKE FKKVK-VKONT.
  DATA: GPART_LOW LIKE FKKOP-GPART.
  DATA: GPART_HIGH LIKE FKKOP-GPART.
  DATA: LT_FKKVKP LIKE FKKVKP OCCURS 10 WITH HEADER LINE.
  DATA: WA_FKKOP  TYPE FKKOP.
  DATA: L_CURRENT_GPART LIKE FKKOP-GPART,
        L_CURRENT_VKONT LIKE FKKOP-VKONT.

  DATA: I_FKKVKP LIKE FKKVKP OCCURS 0 WITH HEADER LINE.
  DATA: COUNT_DUNNINGS TYPE P.
  DATA: L_MESSAGE_FOR_INKPS_999 TYPE XFELD,
        L_MESSAGE_FOR_COLLCASE  TYPE XFELD,
        L_MESSAGE_FOR_P2P       TYPE XFELD,
        L_MESSAGE_FOR_PAYSPEC   TYPE XFELD.
  DATA: L_DP_OR_CM         TYPE CM_DP_KK,
        LT_FKKOP           TYPE FKKOP_T,
        L_FLEX_DUNN_ACTIVE TYPE XFELD,
        L_OLD_DUNNING_PROC TYPE XFELD,
        L_PROBCLASS        LIKE I_BASICS-APPLLOG-PROBCLASS,
        XMBEL              TYPE BOOLE-BOOLE,
        LT_MSG             TYPE TABLE OF FIMSG,
        WA_MSG             TYPE FIMSG.

  DATA: LS_FKKOP_CPRC      TYPE FKKOP_CPRC,
        LV_0119_UNUSED     TYPE XFELD.

* for dunning exclusions
  DATA: T_FKKOP_EXC TYPE FKKOP_T,
        LS_FKKOP    TYPE FKKOP,
        LS_FKKMAEX  TYPE FKKMAEX.

*------- ... for optimized database access
  DATA: LO_OPT             TYPE REF TO IF_FKK_OPTIMIZATION_SETTINGS,
        LV_ACTIV_HIS_BUF   TYPE C,
        LV_ACTIV_FLDLST    TYPE C.

  CONSTANTS: CONST_TCODE_FPVA   TYPE SY-TCODE VALUE 'FPVA',
             CONST_OBJTYP_GPART TYPE SWO_OBJTYP VALUE 'BUS1006',
             CONST_OBJTYP_VKONT TYPE SWO_OBJTYP VALUE 'ACCOUNT',
             CONST_BPAREA       TYPE EMMA_BPAREA VALUE 'DUNN',
             CONST_BPCODE_GPART TYPE EMMA_BPCODE VALUE 'DUNNGP',
             CONST_BPCODE_VKONT TYPE EMMA_BPCODE VALUE 'DUNNVK'.

  FIELD-SYMBOLS:
        <FKKOP>            TYPE FKKOP.

  L_PROBCLASS = I_BASICS-APPLLOG-PROBCLASS.

*------- Get instance of optimization object and read settings for optimization
  LO_OPT           = CL_FKK_OPTIMIZATION_SETTINGS=>GET_INSTANCE( ).
  LV_ACTIV_HIS_BUF = LO_OPT->IS_ACTIVE( CL_FKK_OPTIMIZATION_SETTINGS=>CC_FICA_DUNNPROP_PREFETCH_HIST ).
  LV_ACTIV_FLDLST  = LO_OPT->IS_ACTIVE( CL_FKK_OPTIMIZATION_SETTINGS=>CC_FICA_DUNNPROP_FIELDLIST_OI ).

* set H_OBJECT rather early and never code on I_BASICS-TECH-OBJECT (which may be GPART_GRP and not GPART!)
  H_INDEXSERVER = I_INDEXSERVER.
  H_OBJECT = I_BASICS-TECH-OBJECT.
  IF H_OBJECT = 'GPART_GRP'.
    H_OBJECT_ORI = H_OBJECT.
    H_OBJECT     = 'GPART'.
  ENDIF.
  IF H_OBJECT = 'VKONT_GRP'.
    H_OBJECT_ORI = H_OBJECT.
    H_OBJECT     = 'VKONT'.
  ENDIF.

*-Neutrale Schnittstelle in Abhaengigkeit vom Paralleleisierungsobjekt-
*-ermitteln (Typkonvertierung)-----------------------------------------
  IF H_OBJECT = 'GPART'.
    GPART_LOW  = I_LOW.
    GPART_HIGH = I_HIGH.
    I_LOW      = GPART_LOW.
    I_HIGH     = GPART_HIGH.
  ELSE.
    IF H_OBJECT  = 'VKONT'.
      VKONT_LOW  = I_LOW.
      VKONT_HIGH = I_HIGH.
      I_LOW      = VKONT_LOW.
      I_HIGH     = VKONT_HIGH.
    ENDIF.
  ENDIF.

* Update entry in EMMA for BPCODE based
* on the selected parallel object        Note 1266014
* Coding moved into FKK_SAMPLE_1796        Note 1345723

*-T_vkont/T_gpart in andere Struktur fuer FKK_DI_INTERVAL_INTERSECTION
*-umwandeln
  DATA: L_IGPART LIKE IGPART OCCURS 0 WITH HEADER LINE,
        L_IVKONT LIKE IVKONT OCCURS 0 WITH HEADER LINE,
        L_IVTREF LIKE IVTREF OCCURS 0 WITH HEADER LINE,
        LT_GPART_DISP LIKE TABLE OF IGPART WITH HEADER LINE.
  DATA: WA_R_VKONT TYPE FKKR_VKONT.
  DATA: WA_R_GPART TYPE FKKR_GPART.
  DATA: WA_R_VTREF TYPE FKKR_VTREF.
  LOOP AT I_BASICS-RANGES-R_VKONT INTO WA_R_VKONT.
    MOVE-CORRESPONDING WA_R_VKONT TO L_IVKONT.
    APPEND L_IVKONT.
  ENDLOOP.
  LOOP AT I_BASICS-RANGES-R_GPART INTO WA_R_GPART.
    MOVE-CORRESPONDING WA_R_GPART TO L_IGPART.
    APPEND L_IGPART.
  ENDLOOP.
  LOOP AT I_BASICS-RANGES-R_VTREF INTO WA_R_VTREF.
    MOVE-CORRESPONDING WA_R_VTREF TO L_IVTREF.
    APPEND L_IVTREF.
  ENDLOOP.

  IF  ( I_BASICS-SLNAM-SLNAM_GPART NE SPACE AND
        H_OBJECT                   EQ 'GPART' )
  OR  ( I_BASICS-SLNAM-SLNAM_VKONT NE SPACE AND
        H_OBJECT                   EQ 'VKONT' ).
*   Calculate intersection with values from FPSELP selection
    CALL FUNCTION 'FKK_DI_FPSELP_INTERSECTION'
      EXPORTING
        I_INTLO        = I_LOW
        I_INTHI        = I_HIGH
        I_OBJECT       = H_OBJECT
        I_SLNAM_GPART  = I_BASICS-SLNAM-SLNAM_GPART
        I_SLNAM_VKONT  = I_BASICS-SLNAM-SLNAM_VKONT
      TABLES
        T_GPART        = L_IGPART
        T_VKONT        = L_IVKONT
      EXCEPTIONS
        IS_EMPTY       = 1
        UNKNOWN_OBJECT = 2.
    IF NOT SY-SUBRC IS INITIAL.
*     Empty interval
      CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
        EXPORTING
          I_MSGTY                  = 'I'
          I_MSGID                  = '>2'
          I_MSGNO                  = '316'
          I_MSGV1                  = SPACE
          I_MSGV2                  = SPACE
          I_MSGV3                  = SPACE
          I_MSGV4                  = SPACE
          I_PROBCLASS_THIS_MESSAGE = '4'.
      SET EXTENDED CHECK OFF.
      IF 1 = 2. MESSAGE I316(>2). ENDIF.
      SET EXTENDED CHECK ON.

      EXIT.
    ENDIF.
  ELSE.
*   Schnittmenge eines Intervalls mit den Parametertabellen ermitteln
    CALL FUNCTION 'FKK_DI_INTERVAL_INTERSECTION'
      EXPORTING
        I_INTLO  = I_LOW
        I_INTHI  = I_HIGH
        I_OBJECT = H_OBJECT
      TABLES
        T_GPART  = L_IGPART
        T_VKONT  = L_IVKONT
        T_VTREF  = L_IVTREF
      EXCEPTIONS
        IS_EMPTY = 1
        OTHERS   = 2.

    CHECK SY-SUBRC = 0.
  ENDIF.

  DATA: L_DISP_ACTIVE.

  CALL FUNCTION 'FKK_DISPUTE_CHECK_FOR_DUNNING'
    EXPORTING                                     "Note 2243450
      IRT_BUKRS  = I_BASICS-RANGES-R_BUKRS
    IMPORTING
      E_DISP_ACTIVE  = L_DISP_ACTIVE              "Note 2243450
    TABLES
      T_GPART          = L_IGPART
      T_VKONT          = L_IVKONT
      T_VTREF          = L_IVTREF
      T_GPART_DISP     = LT_GPART_DISP
      T_FUNCTIONS_0335 = T_FBSTAB_0335.

  IF NOT T_FBSTAB_0335[]  IS INITIAL AND
     L_DISP_ACTIVE IS NOT INITIAL AND             "Note 2243450
     H_OBJECT      EQ 'VKONT'.
    CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
      EXPORTING
        I_MSGTY                  = 'E'
        I_MSGID                  = '>W'
        I_MSGNO                  = '008'
        I_MSGV1                  = SPACE
        I_MSGV2                  = SPACE
        I_MSGV3                  = SPACE
        I_MSGV4                  = SPACE
        I_PROBCLASS_THIS_MESSAGE = '1'
      CHANGING
        I_DESIRED_PROBCLASS      = L_PROBCLASS.
    SET EXTENDED CHECK OFF.
    IF 1 = 2. MESSAGE S008(>W). ENDIF.
    SET EXTENDED CHECK ON.
    EXIT.
  ENDIF.

* 1. Vorbereitende Taetigkeiten ***************************************

* Check if we need an authority check for each contract account
  DATA USER_HAS_RESTRICTED_AUTH TYPE BOOLE-BOOLE.
  CALL FUNCTION 'FKK_DOC_AUTHORITY_CHECK'
    EXPORTING
      I_BEGRU       = '*'    " All contract accounts groups
      I_ACTVT       = '03'
    EXCEPTIONS
      ERROR_MESSAGE = 1.
  IF SY-SUBRC = 1.
    USER_HAS_RESTRICTED_AUTH = 'X'.
  ELSE.
    USER_HAS_RESTRICTED_AUTH = SPACE.
  ENDIF.

  DATA: H_RUNKEY TYPE FKK_MAD_RUNKEY.
  DATA: H_FKK_MAD_MAHN TYPE FKK_MAD_MAHN.
* construct runkey.
  CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
    EXPORTING
      I_AKTYP  = I_BASICS-RUNKEY-AKTYP
      I_LAUFD  = I_BASICS-RUNKEY-LAUFD
      I_LAUFI  = I_BASICS-RUNKEY-LAUFI
    IMPORTING
      E_RUNKEY = H_RUNKEY.

* Pick up add-on parameters
  IMPORT ADDONS TO H_FKK_MAD_MAHN FROM DATABASE RFDT(KK) ID H_RUNKEY. "#EC ENHOK
  IF SY-SUBRC <> 0.
    EXIT.
  ENDIF.

  CALL FUNCTION 'FKK_GET_APPLICATION'
    IMPORTING
      E_APPLK          = PARA_0300-APPLK
    EXCEPTIONS
      NO_APPL_SELECTED = 1
      OTHERS           = 2.
  IF SY-SUBRC <> 0.
    CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
      EXPORTING
        I_MSGTY                  = 'I'
        I_MSGID                  = '>3'
        I_MSGNO                  = '211'
        I_MSGV1                  = SPACE
        I_MSGV2                  = SPACE
        I_MSGV3                  = SPACE
        I_MSGV4                  = SPACE
        I_PROBCLASS_THIS_MESSAGE = '4'
      CHANGING
        I_DESIRED_PROBCLASS      = L_PROBCLASS.
    SET EXTENDED CHECK OFF.
    IF 1 = 2. MESSAGE S211(>3). ENDIF.
    SET EXTENDED CHECK ON.
    EXIT.
  ENDIF.

* Flexible dunning active? -> Check if only company codes with the same procedure
  CALL FUNCTION 'FKK_DP_OR_CM_DUNNING'
    EXPORTING
      IRT_BUKRS  = I_BASICS-RANGES-R_BUKRS
    IMPORTING
      E_DP_OR_CM = L_DP_OR_CM.

  CASE L_DP_OR_CM.
    WHEN '1'.
*     Dunning by dunning procedure
*     SAP note no. 1230365
      IF PARA_0300-APPLK = 'V'.
*       dunning by dunning procedure not supported for FS-CD!
        CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
          EXPORTING
            I_MSGTY                  = 'E'
            I_MSGID                  = '>1'
            I_MSGNO                  = '682'
            I_MSGV1                  = SPACE
            I_MSGV2                  = SPACE
            I_MSGV3                  = SPACE
            I_MSGV4                  = SPACE
            I_PROBCLASS_THIS_MESSAGE = '1'
          CHANGING
            I_DESIRED_PROBCLASS      = PARA_0300-PROBCLASS.
        SET EXTENDED CHECK OFF.
        IF 1 = 2. MESSAGE E682(>1). ENDIF.
        SET EXTENDED CHECK ON.

        EXIT.
      ENDIF.

    WHEN '2'.
*     Dunning by collection strategy
      MOVE 'X' TO L_FLEX_DUNN_ACTIVE.
      CALL FUNCTION 'FKK_SET_FLEXIBLE_DUNN_ACTIVE'.
    WHEN OTHERS.
*     Old and new dunning not allowed within same run.
      CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
        EXPORTING
          I_MSGTY                  = 'E'
          I_MSGID                  = '>W'
          I_MSGNO                  = '014'
          I_MSGV1                  = SPACE
          I_MSGV2                  = SPACE
          I_MSGV3                  = SPACE
          I_MSGV4                  = SPACE
          I_PROBCLASS_THIS_MESSAGE = '1'
        CHANGING
          I_DESIRED_PROBCLASS      = L_PROBCLASS.
      SET EXTENDED CHECK OFF.
      IF 1 = 2. MESSAGE I014(>W). ENDIF.
      SET EXTENDED CHECK ON.
      EXIT.
  ENDCASE.

  IF NOT L_FLEX_DUNN_ACTIVE IS INITIAL AND H_OBJECT EQ 'VKONT'.
    CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
      EXPORTING
        I_MSGTY                  = 'E'
        I_MSGID                  = '>W'
        I_MSGNO                  = '012'
        I_MSGV1                  = SPACE
        I_MSGV2                  = SPACE
        I_MSGV3                  = SPACE
        I_MSGV4                  = SPACE
        I_PROBCLASS_THIS_MESSAGE = '1'
      CHANGING
        I_DESIRED_PROBCLASS      = L_PROBCLASS.
    SET EXTENDED CHECK OFF.
    IF 1 = 2. MESSAGE I012(>W). ENDIF.
    SET EXTENDED CHECK ON.
    EXIT.
  ENDIF.

*-Uebergabestruktur fuer Zeitpunktschnittstelle fuellen----------------
  PARA_0300-LAUFD     = I_BASICS-RUNKEY-LAUFD.
  PARA_0300-LAUFI     = I_BASICS-RUNKEY-LAUFI.
  PARA_0300-AUSDT     = I_BASICS-DATES-AUSDT.
  PARA_0300-XEXTM     = '1'.                                "Mahnlauf
  PARA_0300-AKTYP     = I_BASICS-RUNKEY-AKTYP.
  PARA_0300-PROBCLASS = I_BASICS-APPLLOG-PROBCLASS.
  PARA_0300-AUSFV     = H_FKK_MAD_MAHN-AUSFV.
  PARA_0300-ACTBRFTRACE = H_FKK_MAD_MAHN-ACTBRFTRACE.
  PARA_0300-EXPDAYS     = H_FKK_MAD_MAHN-EXPDAYS.
* get range for dunning procedure
*  para_0300-r_mahnv   = h_fkk_mad_mahn-r_mahnv.

*-get name of function module for applikation exits--------------------
  PERFORM GET_FUNCTION_MODULE_NAME:
    TABLES T_FBSTAB_0300 USING '0300',
    TABLES T_FBSTAB_0301 USING '0301',
    TABLES T_FBSTAB_0302 USING '0302',
    TABLES T_FBSTAB_0311 USING '0311',
    TABLES T_FBSTAB_0366 USING '0366'.

* Customizing für EURO als Transaktionswährung beschaffen:
  DATA: T_TFK042C LIKE TFK042C OCCURS 0 WITH HEADER LINE.
  PERFORM READ_TFK042C_CUSTOMIZING TABLES T_TFK042C.

*  2. Eigentliche Mahnfunktionalitaet ***************************
*-Massenselektion vorbereiten------------------------------------------
  IF I_BASICS-DATES-FAEDN_HIGH IS INITIAL.
    L_FAEDN_HIGH =  '99991231'.
  ELSE.
    L_FAEDN_HIGH = I_BASICS-DATES-FAEDN_HIGH.
  ENDIF.

* Event 0366 decides whether items from payment orders should also be
* selected (items with DFKKOP-XPYOR = 'X' are normally not relevant
* for dunning)
* The pre-notification items are usually not considered in dunning
* You can set the selection of these items in event 0366
  DATA L_CHECK_XPYOR TYPE BOOLE-BOOLE VALUE 'X'.
  DATA l_select_xpyor_y TYPE boole-boole.                "Note 1928924
  PERFORM EVENT_0366 TABLES T_FBSTAB_0366
                     USING  I_BASICS H_FKK_MAD_MAHN
                     CHANGING l_check_xpyor
                              l_select_xpyor_y.          "Note 1928924

  IF L_FLEX_DUNN_ACTIVE IS NOT INITIAL AND PARA_0300-APPLK = 'P'.
    "Set selection criteria for inbound correspondence sample documents (STAKZ = 'K')
    MOVE: 'I'  TO RS_STAKZ-SIGN,
          'EQ' TO RS_STAKZ-OPTION,
          'K'  TO RS_STAKZ-LOW.
    APPEND RS_STAKZ TO RT_STAKZ.

    MOVE ABAP_TRUE TO XMBEL.
  ENDIF.
  CALL FUNCTION 'FKK_OPEN_ITEM_MASS_SELECT_INIT'
    EXPORTING
      I_APPLK           = PARA_0300-APPLK
      I_FAEDN_HIGH      = L_FAEDN_HIGH
* If the low range for FAEDN is set, we have to select all OPs
* because of possible deferral date (STUDT)
*      i_faedn_low   = l_faedn_low                   "Note 2157369
      I_CHECK_XMANL     = 'X'
      I_LIMIT           = I_BASICS-TECH-LIMIT
      T_WHERE           = I_BASICS-FREESEL-T_WHERE
      I_OBJECT          = H_OBJECT
      I_CHECK_XPYOR     = L_CHECK_XPYOR
      i_select_xpyor_y = l_select_xpyor_y           "Note 1928924
      I_XMBEL           = XMBEL
      I_RETURN_ACCOUNTS = 'X'
      I_USE_FIELDLIST   = LV_ACTIV_FLDLST
      I_INDEXSERVER     = H_INDEXSERVER
    TABLES
      T_BUKRS           = I_BASICS-RANGES-R_BUKRS
      T_GPART           = L_IGPART
      T_VKONT           = L_IVKONT
      T_VTREF           = L_IVTREF
      T_STAKZ_MOP       = RT_STAKZ
    EXCEPTIONS
      OTHERS            = 1.

* Initialize the counters (new for 4.71)
  CALL FUNCTION 'FKKMACNT_INIT'
    EXPORTING
      I_AKTYP = I_BASICS-RUNKEY-AKTYP
    EXCEPTIONS
      OTHERS  = 0.

* Initialize mass selection for SEPA Mandate
  DATA: T_GPART TYPE  IGPART_T.
  t_gpart[] = L_IGPART[].
  CALL FUNCTION 'FKK_SEPA_MASS_INIT_DUN_SET'        "Note 1979354
    EXPORTING
      i_object = h_object
      t_gpart  = t_gpart.                           "Note 1979354

* for dunning exclusions
  MOVE-CORRESPONDING I_BASICS-RUNKEY TO LS_FKKMAEX.
  MOVE-CORRESPONDING I_BASICS-DATES  TO LS_FKKMAEX.

******* Hier beginnt die eigentliche Verarbeitung ****************

  DO.

*   Write Dunning Exclusions
    CALL FUNCTION 'FKK_WRITE_DUNNING_EXCLUSION'.

    CLEAR FLAG.
*-Massenselektion durchfuehren-----------------------------------------
* (Der FuBa gibt alle offenen Posten genau eines Gpart/Vkont zurueck
* (je nach Parallelisierungsobjekt). Bei jedem Aufruf wird der jeweils
* nächste Gpart/Vkont bearbeitet
* Auch bei Parallelisierungsobjekt VKONT gehoeren alle Posten in T_FKKOP
* zu genau einem Geschaeftspartner)
    CLEAR T_ACCTAB[].
    CALL FUNCTION 'FKK_OPEN_ITEM_MASS_SELECT_GET'
      TABLES
        T_FKKOP       = T_FKKOP
        T_ACCTAB      = T_ACCTAB
        T_VTRTAB      = T_VTRTAB
      EXCEPTIONS
        NO_MORE_FOUND = 1.
    IF SY-SUBRC = 1.
*     The full interval I_LOW - I_HIGH has been processed
      EXIT.                            " Exit from DO loop
    ELSE.
      IF NOT T_ACCTAB[] IS INITIAL.
        PERFORM GET_ACCOUNT_PREPARE.
        IF LV_ACTIV_HIS_BUF = 'X'.
          PERFORM GET_DUNNHIST_PREPARE USING L_FLEX_DUNN_ACTIVE
                                             L_OLD_DUNNING_PROC.
        ENDIF.
      ENDIF.
      IF NOT T_VTRTAB[] IS INITIAL.
        PERFORM GET_CONTRACT_PREPARE.
      ENDIF.

      IF  ( I_BASICS-SLNAM-SLNAM_GPART NE SPACE AND
            H_OBJECT                   EQ 'VKONT' )
      OR  ( I_BASICS-SLNAM-SLNAM_VKONT NE SPACE AND
            H_OBJECT                   EQ 'GPART' ).
        CLEAR LT_MSG.
        LOOP AT T_FKKOP INTO WA_FKKOP.
          CALL FUNCTION 'FKK_DI_FPSELP_CHECK'
            EXPORTING
              I_OBJECT       = H_OBJECT
              I_GPART        = WA_FKKOP-GPART
              I_SLNAM_GPART  = I_BASICS-SLNAM-SLNAM_GPART
              I_VKONT        = WA_FKKOP-VKONT
              I_SLNAM_VKONT  = I_BASICS-SLNAM-SLNAM_VKONT
            EXCEPTIONS
              IS_EMPTY       = 1
              UNKNOWN_OBJECT = 2.
          IF NOT SY-SUBRC IS INITIAL.
            MOVE:   'I'      TO WA_MSG-MSGTY,
                    SY-MSGID TO WA_MSG-MSGID,
                    SY-MSGNO TO WA_MSG-MSGNO,
                    SY-MSGV1 TO WA_MSG-MSGV1,
                    SY-MSGV2 TO WA_MSG-MSGV2,
                    SY-MSGV3 TO WA_MSG-MSGV3,
                    SY-MSGV4 TO WA_MSG-MSGV4.
            APPEND WA_MSG TO LT_MSG.

*           GPART/VKONT not in FPSELP selection. Drop open item.
            DELETE T_FKKOP.
          ENDIF.
        ENDLOOP.

        SORT LT_MSG BY MSGTY MSGID MSGNO MSGV1.
        DELETE ADJACENT DUPLICATES FROM LT_MSG.
        LOOP AT LT_MSG INTO WA_MSG.
          CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
            EXPORTING
              I_MSGTY                  = WA_MSG-MSGTY
              I_MSGID                  = WA_MSG-MSGID
              I_MSGNO                  = WA_MSG-MSGNO
              I_MSGV1                  = WA_MSG-MSGV1
              I_MSGV2                  = WA_MSG-MSGV2
              I_MSGV3                  = WA_MSG-MSGV3
              I_MSGV4                  = WA_MSG-MSGV4
              I_PROBCLASS_THIS_MESSAGE = '4'.
        ENDLOOP.
      ENDIF.

*     Items from collection cases should not be dunned
*     They are dropped immediately
      CLEAR T_FKKOP_EXC[].
      LOOP AT T_FKKOP INTO LS_FKKOP WHERE INKPS = '999'.
        APPEND LS_FKKOP TO T_FKKOP_EXC.
      ENDLOOP.
      DELETE T_FKKOP WHERE INKPS = '999'.
      IF SY-SUBRC = 0 AND L_MESSAGE_FOR_INKPS_999 <> 'X'.
*       Message Positionen aus dem internen Inkasso werden nicht gemahnt
*        mac_appl_log_msg 'I' '>3' '418'
*                       space space space space
*                       '2' i_basics-appllog-probclass.
        CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
          EXPORTING
            I_MSGTY                  = 'I'
            I_MSGID                  = '>3'
            I_MSGNO                  = '418'
            I_MSGV1                  = SPACE
            I_MSGV2                  = SPACE
            I_MSGV3                  = SPACE
            I_MSGV4                  = SPACE
            I_PROBCLASS_THIS_MESSAGE = '2'
          CHANGING
            I_DESIRED_PROBCLASS      = L_PROBCLASS.
        IF 0 = 1. MESSAGE I418(>3). ENDIF.
*       The info message should be give only once:
        L_MESSAGE_FOR_INKPS_999 = 'X'.
      ENDIF.
*     Dunning exclusion
      IF L_MESSAGE_FOR_INKPS_999 = 'X' AND LINES( T_FKKOP_EXC ) > 0.
        LS_FKKMAEX-POKEN = '001'.
        CALL FUNCTION 'FKK_SET_DUNNING_EXCLUSION'
          EXPORTING
            I_FKKMAEX      = LS_FKKMAEX
            IT_FKKOP       = T_FKKOP_EXC.
      ENDIF.

*     OIs with XCOLC must not be dunned if they are still in active work item
*     Delete items which must not be dunned because of 'case' work list item
      CLEAR T_FKKOP_EXC[].
      MOVE T_FKKOP TO LT_FKKOP.
      CALL FUNCTION 'FKK_WLI_CHECK_ITEMS_OF_WLI'
        TABLES
          IT_FKKOP = LT_FKKOP
          RT_FKKOP = T_FKKOP
* dunning exclusion
          RT_FKKOP_EX = T_FKKOP_EXC
        EXCEPTIONS
          OTHERS   = 1.
      IF SY-SUBRC <> 0.
*     Items not changed
        MOVE LT_FKKOP TO T_FKKOP.
      ELSEIF LT_FKKOP[] <> T_FKKOP[] AND L_MESSAGE_FOR_COLLCASE <> 'X'.
*     Items deleted because of case
        CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
          EXPORTING
            I_MSGTY                  = 'I'
            I_MSGID                  = '>W'
            I_MSGNO                  = '032'
            I_MSGV1                  = SPACE
            I_MSGV2                  = SPACE
            I_MSGV3                  = SPACE
            I_MSGV4                  = SPACE
            I_PROBCLASS_THIS_MESSAGE = '2'
          CHANGING
            I_DESIRED_PROBCLASS      = PARA_0300-PROBCLASS.
        IF 0 = 1. MESSAGE I032(>W). ENDIF.
*       The info message should be give only once:
        L_MESSAGE_FOR_COLLCASE  = 'X'.
      ENDIF.
*     Dunning exclusion
      IF L_MESSAGE_FOR_COLLCASE  = 'X' AND LINES( T_FKKOP_EXC ) > 0..
        LS_FKKMAEX-POKEN = '0012'.
        CALL FUNCTION 'FKK_SET_DUNNING_EXCLUSION'
          EXPORTING
            I_FKKMAEX      = LS_FKKMAEX
            IT_FKKOP       = T_FKKOP_EXC.
      ENDIF.

*     Delete items which are in open P2P
      CLEAR T_FKKOP_EXC[].
      LOOP AT T_FKKOP INTO LS_FKKOP WHERE ABWTP = 'P'.
        APPEND LS_FKKOP TO T_FKKOP_EXC.
      ENDLOOP.
      DELETE T_FKKOP WHERE ABWTP = 'P'.
      IF SY-SUBRC = 0 AND L_MESSAGE_FOR_P2P <> 'X'.
        CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
          EXPORTING
            I_MSGTY                  = 'I'
            I_MSGID                  = '>W'
            I_MSGNO                  = '035'
            I_MSGV1                  = SPACE
            I_MSGV2                  = SPACE
            I_MSGV3                  = SPACE
            I_MSGV4                  = SPACE
            I_PROBCLASS_THIS_MESSAGE = '2'
          CHANGING
            I_DESIRED_PROBCLASS      = PARA_0300-PROBCLASS.
        IF 0 = 1. MESSAGE I035(>W). ENDIF.
*       The info message should be give only once:
        L_MESSAGE_FOR_P2P = 'X'.
      ENDIF.
*     Dunning exclusion
      IF L_MESSAGE_FOR_P2P = 'X' AND LINES( T_FKKOP_EXC ) > 0.
        LS_FKKMAEX-POKEN = '003'.
        CALL FUNCTION 'FKK_SET_DUNNING_EXCLUSION'
          EXPORTING
            I_FKKMAEX      = LS_FKKMAEX
            IT_FKKOP       = T_FKKOP_EXC.
      ENDIF.

*     Delete items which are in payment specification for payment run
      CLEAR T_FKKOP_EXC[].
      LOOP AT T_FKKOP INTO LS_FKKOP WHERE PDTYP = '2'.
        APPEND LS_FKKOP TO T_FKKOP_EXC.
      ENDLOOP.
      DELETE T_FKKOP WHERE PDTYP = '2'.
      IF SY-SUBRC = 0 AND L_MESSAGE_FOR_PAYSPEC <> 'X'.
        CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
          EXPORTING
            I_MSGTY                  = 'I'
            I_MSGID                  = '>W'
            I_MSGNO                  = '070'
            I_MSGV1                  = SPACE
            I_MSGV2                  = SPACE
            I_MSGV3                  = SPACE
            I_MSGV4                  = SPACE
            I_PROBCLASS_THIS_MESSAGE = '2'
          CHANGING
            I_DESIRED_PROBCLASS      = PARA_0300-PROBCLASS.
        IF 0 = 1. MESSAGE I070(>W). ENDIF.
*       The info message should be give only once:
        L_MESSAGE_FOR_PAYSPEC = 'X'.
      ENDIF.
*     Dunning exclusion
      IF L_MESSAGE_FOR_PAYSPEC = 'X' AND LINES( T_FKKOP_EXC ) > 0.
        LS_FKKMAEX-POKEN = '0014'.
        CALL FUNCTION 'FKK_SET_DUNNING_EXCLUSION'
          EXPORTING
            I_FKKMAEX      = LS_FKKMAEX
            IT_FKKOP       = T_FKKOP_EXC.
      ENDIF.

*<< note 2157369
*     Delete items which do not fulfill the selection criteria for due date
*     or which were deferred and the deferred date does not correspond
*     to the select option for due date
      IF i_basics-dates-faedn_low IS NOT INITIAL.
        DELETE t_fkkop WHERE ( studt IS NOT INITIAL AND
                             ( studt LT i_basics-dates-faedn_low OR
                               studt GT l_faedn_high ) ) OR
                             ( studt IS INITIAL AND
                             ( faedn LT  i_basics-dates-faedn_low OR
                               faedn GT l_faedn_high ) ).
      ELSEIF l_faedn_high NE '99991231'.
        DELETE t_fkkop WHERE   studt IS NOT INITIAL AND
                             ( studt LT i_basics-dates-faedn_low OR
                               studt GT l_faedn_high ).
      ENDIF.
*>> note 2157369

      IF T_FKKOP[] IS INITIAL.
*       No itmes left. Go on to next selection:
        CONTINUE.
      ENDIF.
*     As there are alway open items for one bp/ca, count here
      ADD 1 TO C_TEST_NUM.
*     Increase the counter for selected cases (= C_TEST_NUM)
      CALL FUNCTION 'FKKMACNT_ADD_COUNTER'
        EXPORTING
          I_COUNTID = CON_COUNT_SELECTED_GROUPS. " selected cases
    ENDIF.

    DESCRIBE TABLE T_FKKOP.
*   Increase the counter for selected items
    CALL FUNCTION 'FKKMACNT_ADD_COUNTER'
      EXPORTING
        I_COUNTID = CON_COUNT_SELECTED_ITEMS
        I_VALUE   = SY-TFILL.

*   In t_fkkop are open_items form 1 business partner or 1 contr account
    READ TABLE T_FKKOP INDEX 1 INTO WA_FKKOP.
    L_CURRENT_GPART = WA_FKKOP-GPART.
    L_CURRENT_VKONT = WA_FKKOP-VKONT.

*   Message which GPART (or VKONT) we are dealing with
    IF H_OBJECT = 'GPART'.
      CALL FUNCTION 'FKK_AKTIV2_EMMA_REG_BUS_OBJ'
        EXPORTING
          I_BPAREA           = CONST_BPAREA
          I_BPCODE           = CONST_BPCODE_GPART
          I_MAIN_BUS_OBJTYPE = CONST_OBJTYP_GPART
          I_MAIN_BUS_OBJKEY  = L_CURRENT_GPART.

    ELSEIF H_OBJECT = 'VKONT'.
      CALL FUNCTION 'FKK_AKTIV2_EMMA_REG_BUS_OBJ'
        EXPORTING
          I_BPAREA           = CONST_BPAREA
          I_BPCODE           = CONST_BPCODE_VKONT
          I_MAIN_BUS_OBJTYPE = CONST_OBJTYP_VKONT
          I_MAIN_BUS_OBJKEY  = L_CURRENT_VKONT.

    ENDIF.

* Wurde nach Vertragskonto parallelisiert, dann genügt es auch die
* Mahnhistorie zu einem Vertragskonto zu ermittlen
    IF H_OBJECT = 'GPART'.
*     Get list of all contract accounts for GPART
      SELECT * FROM FKKVKP INTO TABLE LT_FKKVKP  "needed for event 0301
        WHERE GPART = L_CURRENT_GPART.
      IF SY-DBCNT = 1.
*       There is only 1 contract account for this business partner
        READ TABLE LT_FKKVKP INDEX 1.
        L_CURRENT_VKONT = LT_FKKVKP-VKONT.
      ELSE.
*       Are there any items from different contract accounts?
        LOOP AT T_FKKOP INTO WA_FKKOP WHERE VKONT <> L_CURRENT_VKONT.
          EXIT.   " One entry found is enough. Exit from LOOP
        ENDLOOP.
        IF SY-SUBRC = 0.
*         There are more than 1 contr account involved
          CLEAR L_CURRENT_VKONT.
        ENDIF.
      ENDIF.
    ELSE.
*     Parallelization object 'VKONT'
*      SELECT * FROM fkkvkp INTO TABLE lt_fkkvkp  " needed for event 0301
*        WHERE vkont = l_current_vkont
*          AND gpart = l_current_gpart.
      REFRESH LT_FKKVKP[].                              "Note 1997485
      CALL FUNCTION 'FKK_ACCOUNT_READ'
        EXPORTING
          I_VKONT       = L_CURRENT_VKONT
          I_GPART       = L_CURRENT_GPART
          I_ONLY_GPART  = 'X'
        IMPORTING
          E_FKKVKP      = LT_FKKVKP
        EXCEPTIONS
          ERROR_MESSAGE = 4.
      IF SY-SUBRC = 0.
        APPEND LT_FKKVKP.
      ENDIF.
    ENDIF.

*   Authority-Check for Contract account group
    DATA NOT_ALLOWED TYPE BOOLE-BOOLE.
    IF USER_HAS_RESTRICTED_AUTH = 'X'.
      CLEAR NOT_ALLOWED.
      LOOP AT LT_FKKVKP.
        CALL FUNCTION 'FKK_DOC_AUTHORITY_CHECK'
          EXPORTING
*           I_BUKRS       = ' '
            I_BEGRU       = LT_FKKVKP-BEGRU
            I_ACTVT       = '03'
          EXCEPTIONS
            ERROR_MESSAGE = 1.
        IF SY-SUBRC = 1.
*          mac_appl_log_msg 'E' sy-msgid sy-msgno
*               sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
*               '1' i_basics-appllog-probclass.
          CALL FUNCTION 'FKK_AKTIV2_EMMA_LOG_MSG'
            EXPORTING
              I_MSGTY                  = 'E'
              I_MSGID                  = SY-MSGID
              I_MSGNO                  = SY-MSGNO
              I_MSGV1                  = SY-MSGV1
              I_MSGV2                  = SY-MSGV2
              I_MSGV3                  = SY-MSGV3
              I_MSGV4                  = SY-MSGV4
              I_PROBCLASS_THIS_MESSAGE = '1'
              I_MA_DESIRED_PROBCLASS   = I_BASICS-APPLLOG-PROBCLASS
              I_EMMA_PRIORITY          = '1'.

          NOT_ALLOWED = 'X'.
          EXIT.  "           Exit from LOOP
        ENDIF.
      ENDLOOP.
      IF NOT_ALLOWED = 'X'.
*     Dunning exclusion
        LS_FKKMAEX-POKEN = '005'.
        T_FKKOP_EXC[] = T_FKKOP[].
        CALL FUNCTION 'FKK_SET_DUNNING_EXCLUSION'
          EXPORTING
            I_FKKMAEX      = LS_FKKMAEX
            IT_FKKOP       = T_FKKOP_EXC.
*       "Unregister business object for Emma                  note 1327528
        CALL FUNCTION 'FKK_AKTIV2_EMMA_UNREG_BUS_OBJ'       " 1327528
          EXPORTING                                         " 1327528
            I_MA_DESIRED_PROBCLASS = I_BASICS-APPLLOG-PROBCLASS " 1327528
            I_EMMA_PRIORITY        = '1'.                   " 2283856
*       Go to the next open item group
        CONTINUE.
      ENDIF.
    ENDIF.

    IF L_FLEX_DUNN_ACTIVE IS INITIAL.
      MOVE 'X' TO L_OLD_DUNNING_PROC.
    ENDIF.

*   Get the dunning history of the customer/contract account
    IF LV_ACTIV_HIS_BUF = SPACE.
      CALL FUNCTION 'FKK_READ_DUNNING_HISTORY'
        EXPORTING
          GPART                 = L_CURRENT_GPART
          VKONT                 = L_CURRENT_VKONT
          FLEXIBLE_DUNNING_ONLY = L_FLEX_DUNN_ACTIVE
          OLD_DUNNING_PROC_ONLY = L_OLD_DUNNING_PROC
        TABLES
          I_FKKMAKO             = T_FKKMAKO
          I_FKKMAZE             = T_FKKMAZE
        EXCEPTIONS
          NOT_FOUND             = 1
          OTHERS                = 2.
    ELSE.
      CLEAR: T_FKKMAKO[], T_FKKMAZE[].
      IF L_CURRENT_VKONT NE SPACE.
        LOOP AT T_MAKO_BUFF INTO T_FKKMAKO WHERE GPART = L_CURRENT_GPART
                                           AND ( VKONT = L_CURRENT_VKONT OR
                                                 VKONT = SPACE ).
          APPEND T_FKKMAKO.
        ENDLOOP.
        LOOP AT T_MAZE_BUFF INTO T_FKKMAZE WHERE GPART = L_CURRENT_GPART
                                           AND ( VKONT = L_CURRENT_VKONT OR
                                                 VKONT = SPACE ).
          APPEND T_FKKMAZE.
        ENDLOOP.
      ELSE.
        LOOP AT T_MAKO_BUFF INTO T_FKKMAKO WHERE GPART = L_CURRENT_GPART.
          APPEND T_FKKMAKO.
        ENDLOOP.
        LOOP AT T_MAZE_BUFF INTO T_FKKMAZE WHERE GPART = L_CURRENT_GPART.
          APPEND T_FKKMAZE.
        ENDLOOP.
      ENDIF.
*---  note 2087279 ---
      SORT t_fkkmako BY ausdt DESCENDING mahns DESCENDING.
      SORT t_fkkmaze BY ausdt DESCENDING mahns DESCENDING.
    ENDIF.

    IF cl_fica_dcm=>dcm_is_active( ) eq abap_true and l_flex_dunn_active eq abap_true.
      IF l_current_vkont is not initial and lines( LT_FKKVKP ) > 1.
        CALL FUNCTION 'FKK_DCM_SET_CHECK_REQUIRED'.
      ENDIF.
    ENDIF.

* Die Mahnhistorie des Gpart wird benötigt, um zu den OPs jeweils
* die letzte Mahnstufe und das letzte Mahndatum, sowie eine eventuell
* manuell gesetzte Mahnstufe zu ermitteln

*-read additional open items-------------------------------------------
    PERFORM EVENT_0311 TABLES LT_FKKVKP
                       USING  I_BASICS-DATES-FAEDN_LOW
                              L_FAEDN_HIGH.
    IF FLAG = 'X'.
*   Dunning exclusion
        LS_FKKMAEX-POKEN = '006'.
        T_FKKOP_EXC[] = T_FKKOP[].
        CALL FUNCTION 'FKK_SET_DUNNING_EXCLUSION'
          EXPORTING
            I_FKKMAEX      = LS_FKKMAEX
            IT_FKKOP       = T_FKKOP_EXC.
*     "Unregister business object for Emma                  note 1327528
      CALL FUNCTION 'FKK_AKTIV2_EMMA_UNREG_BUS_OBJ'         " 1327528
        EXPORTING                                           " 1327528
          I_MA_DESIRED_PROBCLASS = I_BASICS-APPLLOG-PROBCLASS " 1327528
          I_EMMA_PRIORITY        = '1'.                     " 2283856
      CONTINUE.
    ENDIF.
* Im event 311 werden zusaetzliche offene Posten gelesen.
* Stichwort Deregulierung

* Exchange of processing currency (e.g. if country has left the EURO zone
* and some of old EURO items have to be processed in the new local currency
* (event 0019)
    LOOP AT T_FKKOP ASSIGNING <FKKOP>.
      CALL FUNCTION 'FKK_OPEN_ITEM_CHANGE_PROC_CURR'
        EXPORTING
          I_PROCID                   = '02'
          I_FKKOP                    = <FKKOP>
*         I_ONLY_TO_LOCAL_CURR       =
        IMPORTING
          E_FKKOP_CPRC               = LS_FKKOP_CPRC
          E_0119_UNUSED              = LV_0119_UNUSED.
      IF LV_0119_UNUSED = 'X'.
        EXIT.
      ENDIF.
      IF  LS_FKKOP_CPRC-WAERS NE SPACE
      AND LS_FKKOP_CPRC-WAERS NE <FKKOP>-WAERS.
        MOVE-CORRESPONDING LS_FKKOP_CPRC TO <FKKOP>.
      ENDIF.
    ENDLOOP.

* Umrechnung der Währungen und Beträge gemaess TFK042C
* (für EURO-Umstellung)
    CALL FUNCTION 'EWU_FICA_ITEMS_CONVERT_CURR'
      EXPORTING
        X_DATE           = I_BASICS-DATES-AUSDT
        X_PROID          = '0002'
      TABLES
        TX_TFK042C       = T_TFK042C
        TXY_FKKOP        = T_FKKOP
      EXCEPTIONS
        E_CURRENCY_ERROR = 1
        OTHERS           = 2.
    IF SY-SUBRC <> 0.
      MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
              WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
    ENDIF.

** COMMENT Please do corrections in dunning events and event interfaces also in
** class CL_FKK_CM_DUNN_SIMULATION->CALCULATE_NEXT_DUNNING and function module FKK_DETERMINE_DUNNING_DATA
*-create a dunning suggestion------------------------------------------
    PERFORM EVENT_0301 TABLES LT_FKKVKP.
    IF FLAG = 'X'.
*     "Unregister business object for Emma                  note 1327528
      CALL FUNCTION 'FKK_AKTIV2_EMMA_UNREG_BUS_OBJ'         " 1327528
        EXPORTING                                           " 1327528
          I_MA_DESIRED_PROBCLASS = I_BASICS-APPLLOG-PROBCLASS " 1327528
          I_EMMA_PRIORITY        = '1'.                     " 2283856
      CONTINUE.
    ENDIF.
* Im event 301 erfolgt die Abmischung der OPs mit den Mahnstufen.
* Die Mahnsperren werden geprüft und die Mahnverfahren ermittelt.
* Außerdem werden die OPs bereits in Mahngruppen einsortiert

*   In flexible dunning no implicit grouping by HWAER. Determine HWAER of the group.
    IF NOT L_FLEX_DUNN_ACTIVE IS INITIAL.
      PERFORM DETERMINE_HWAER.
    ENDIF.

    IF NOT T_FBSTAB_0335[]      IS INITIAL.
      PERFORM EVENT_0335 TABLES LT_GPART_DISP
                         USING  L_CURRENT_GPART
                                L_CURRENT_VKONT.
*     Event 335 creates the dunning reductions for each dunning group
    ENDIF.

    PERFORM EVENT_0302 USING L_FLEX_DUNN_ACTIVE.
    IF FLAG = 'X'.
*     "Unregister business object for Emma                  note 1327528
      CALL FUNCTION 'FKK_AKTIV2_EMMA_UNREG_BUS_OBJ'         " 1327528
        EXPORTING                                           " 1327528
          I_MA_DESIRED_PROBCLASS = I_BASICS-APPLLOG-PROBCLASS " 1327528
          I_EMMA_PRIORITY        = '1'.                     " 2283856
      CONTINUE.
    ENDIF.
* Im event 302 werden die Verzugstage, Grenzbeträge usw geprüft und
* die Mahnstufen der OPs festgelegt.

    PERFORM EVENT_0300.
    IF FLAG = 'X'.
*   Dunning exclusion
        LS_FKKMAEX-POKEN = '007'.
        T_FKKOP_EXC[] = T_FKKOP[].
        CALL FUNCTION 'FKK_SET_DUNNING_EXCLUSION'
          EXPORTING
            I_FKKMAEX      = LS_FKKMAEX
            IT_FKKOP       = T_FKKOP_EXC.
*     "Unregister business object for Emma                  note 1327528
      CALL FUNCTION 'FKK_AKTIV2_EMMA_UNREG_BUS_OBJ'         " 1327528
        EXPORTING                                           " 1327528
          I_MA_DESIRED_PROBCLASS = I_BASICS-APPLLOG-PROBCLASS " 1327528
          I_EMMA_PRIORITY        = '1'.                     " 2283856
      CONTINUE.
    ENDIF.
* Im event 300 wird kein Standardcoding ausgeliefert, hier kann der
* Anwender eigene weitere Prüfungen ablegen

   if cl_fica_dcm=>dcm_is_active( ) eq abap_true and L_FLEX_DUNN_ACTIVE = abap_true.
    CALL FUNCTION 'FKK_DCM_CREATE_DEBT_SETS'
      CHANGING
        c_fkkmagrp       = t_fkkmagrp[].
   endif.

*-build dunning history from dunning suggestion------------------------
* Aufbau der FKKMAKO und FKKMAZE aus dem (internen) Mahnvorschlag,
* der in den Tabellen T_FKKMAGRP T_FKKMAVS gehalten wird
    CALL FUNCTION 'FKK_DETERMINE_DUNNING_HISTORY'
      EXPORTING
        I_LAUFD          = I_BASICS-RUNKEY-LAUFD
        I_LAUFI          = I_BASICS-RUNKEY-LAUFI
        I_AUSDT          = I_BASICS-DATES-AUSDT
      TABLES
        I_FKKMAKO_OLD    = T_FKKMAKO
        I_FKKMAVS        = T_FKKMAVS
        I_FKKMAGRP       = T_FKKMAGRP
        I_FKKMARED       = T_FKKMARED
        I_FKKMAKO        = N_FKKMAKO
        I_FKKMAZE        = N_FKKMAZE
        I_FKKMAREDUCT    = N_FKKMAREDUCT
        I_FKKMACTIVITIES = N_FKKMACTIVITIES
      CHANGING
        COUNT_DUNNINGS   = COUNT_DUNNINGS
      EXCEPTIONS
        OTHERS           = 1.
    DESCRIBE TABLE N_FKKMAZE.
    IF SY-TFILL > 0.
*     Put TODAT into all dunning headers.
      LOOP AT N_FKKMAKO.
        N_FKKMAKO-TODAT = H_FKK_MAD_MAHN-TODAT.
        MODIFY N_FKKMAKO.
      ENDLOOP.
** COMMENT Please do corrections in dunning events and event interfaces also in
** class CL_FKK_CM_DUNN_SIMULATION->CALCULATE_NEXT_DUNNING and function module FKK_DETERMINE_DUNNING_DATA

*     Write dunning proposal/history to database
      CALL FUNCTION 'FKK_WRITE_DUNNING_HISTORY'
        TABLES
          I_FKKMAKO        = N_FKKMAKO
          I_FKKMAZE        = N_FKKMAZE
          I_FKKMAREDUCT    = N_FKKMAREDUCT
          I_FKKMACTIVITIES = N_FKKMACTIVITIES
        EXCEPTIONS
          OTHERS           = 1.
    ENDIF.
    REFRESH: N_FKKMAKO, N_FKKMAZE, N_FKKMAREDUCT, N_FKKMACTIVITIES.

    CALL FUNCTION 'FKK_AKTIV2_EMMA_UNREG_BUS_OBJ'
      EXPORTING
        I_MA_DESIRED_PROBCLASS = I_BASICS-APPLLOG-PROBCLASS
        I_EMMA_PRIORITY        = '1'.                       "2283856
  ENDDO.

************************************************************************

* Write Dunning Exclusions
  CALL FUNCTION 'FKK_WRITE_DUNNING_EXCLUSION'.

* For the protocol
  C_SUCCESS_NUM = COUNT_DUNNINGS.
* The same number for one of the the new counters
  DATA L_VALUE TYPE FKK_MASS_ACT_COUNT-VALUE.
  MOVE COUNT_DUNNINGS TO L_VALUE.
  CALL FUNCTION 'FKKMACNT_ADD_COUNTER'
    EXPORTING
      I_COUNTID = '99'  " Number of dunning groups saved
      I_VALUE   = L_VALUE.

* After each packet do a COMMIT, thus one will
* be able to determine the commit intervall via
* the limit parameters from the technical settings.
  COMMIT WORK.
*  mac_appl_log_msg 'I' '>3' '239' space space space space
*                   '4' i_basics-appllog-probclass.
*  mac_appl_log_msg 'I' '00' '018' space space space space
*                   '4' i_basics-appllog-probclass.
  CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
    EXPORTING
      I_MSGTY                  = 'I'
      I_MSGID                  = '00'
      I_MSGNO                  = '018'
      I_MSGV1                  = SPACE
      I_MSGV2                  = SPACE
      I_MSGV3                  = SPACE
      I_MSGV4                  = SPACE
      I_PROBCLASS_THIS_MESSAGE = '4'
    CHANGING
      I_DESIRED_PROBCLASS      = L_PROBCLASS.
* Where-used
  IF 1 = 2. MESSAGE I239(>3). MESSAGE I018(00). ENDIF.

* Get the full counter table for the present interval
  CALL FUNCTION 'FKKMACNT_GET'
    TABLES
      ET_FKK_MASS_ACT_COUNT = T_COUNTER.


ENDFUNCTION.
