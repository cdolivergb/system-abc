FUNCTION fkk_sample_0350_tel_item.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_TFK047L) LIKE  TFK047L STRUCTURE  TFK047L
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"      T_FKKMAKT STRUCTURE  FKKMAKT
*"      T_FKKOP STRUCTURE  FKKOP
*"      T_FKKOPK STRUCTURE  FKKOPK
*"      T_FIMSG STRUCTURE  FIMSG
*"      T_TFK047M STRUCTURE  TFK047M OPTIONAL
*"  CHANGING
*"     VALUE(C_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     VALUE(C_FKKKO) LIKE  FKKKO STRUCTURE  FKKKO
*"----------------------------------------------------------------------

  CONSTANTS: con_cotyp_dun_tel TYPE cotyp_kk VALUE '3003',
             con_bp_mkk_role   TYPE bu_partnerrolecat VALUE 'MKK',
             con_status_free   TYPE dfkkcfduntel-state VALUE '01'.

  DATA: l_dfkkcoh       TYPE dfkkcoh,
        l_fkkvkp        LIKE fkkvkp,
        l_dfkkcfduntel  TYPE dfkkcfduntel.

  DATA  l_bukrs  TYPE bukrs.

  IF c_fkkmako-stdbk IS INITIAL.
*   It is an old dunning notice: OPBUK is a real copmany code
    l_bukrs = c_fkkmako-opbuk.
  ELSE.
*   Since 4.72: company code in dunning notice
    l_bukrs = c_fkkmako-stdbk.
  ENDIF.

* Check authority for creation
  AUTHORITY-CHECK OBJECT 'F_KKDUTL'
           ID 'ACTVT' FIELD '01'
           ID 'BUKRS' FIELD l_bukrs.
  IF sy-subrc <> 0.
    MESSAGE e059(>3) WITH 'F_KKDUTL' '01' l_bukrs.
  ENDIF.

  l_dfkkcoh-mandt = sy-mandt.
  l_dfkkcoh-cotyp = con_cotyp_dun_tel.
  l_dfkkcoh-org_gpart = c_fkkmako-gpart.
* Receiving business partner may be overwritten later
  l_dfkkcoh-gpart = c_fkkmako-gpart.
  l_dfkkcoh-vkont = c_fkkmako-vkont.
  l_dfkkcoh-vtref = c_fkkmako-vtref.
  l_dfkkcoh-subap = c_fkkmako-subap.

* Build entry in telephone list
  MOVE-CORRESPONDING c_fkkmako TO l_dfkkcfduntel.
  IF c_fkkmako-vkont IS INITIAL.
    IF c_fkkmako-vknt1 IS INITIAL.
      MESSAGE e413(>3).
    ELSE.
      l_dfkkcoh-vkont = c_fkkmako-vknt1.
    ENDIF.
  ELSE.
*   dunning on contract account level
*   maybe responsible person in vkont
    CALL FUNCTION 'FKK_ACCOUNT_READ'
      EXPORTING
        i_vkont  = c_fkkmako-vkont
      IMPORTING
        e_fkkvkp = l_fkkvkp.
    l_dfkkcfduntel-persr = l_fkkvkp-persr.
  ENDIF.
* Receiver determination (Event 0770):
  IF NOT l_dfkkcoh-vkont IS INITIAL.
    PERFORM receiver_determination
          CHANGING l_dfkkcoh.
    l_dfkkcfduntel-telgpart = l_dfkkcoh-gpart.
  ELSE.
*   Dunning notice for more than one contract account
*   Simply use the original business partner
    l_dfkkcfduntel-telgpart = c_fkkmako-gpart.
  ENDIF.

* Get receiver address number
  CALL FUNCTION 'FKK_CORR_REC_ADR_DETERMINE'
    EXPORTING
      i_bp_role = con_bp_mkk_role
    CHANGING
      c_dfkkcoh = l_dfkkcoh.
  l_dfkkcfduntel-adrnr = l_dfkkcoh-adrnr.
* Get receiver person number
  CALL FUNCTION 'FKK_CORR_REC_PERSNR_DETERMINE'
    EXPORTING
      i_bp_role = con_bp_mkk_role
    CHANGING
      c_dfkkcoh = l_dfkkcoh.
  l_dfkkcfduntel-persnumber = l_dfkkcoh-persnumber.
* Event 0768 for the correspondence language
  PERFORM language_determination
          CHANGING l_dfkkcoh.
  l_dfkkcfduntel-spras = l_dfkkcoh-spras.
* Initial status is free
  l_dfkkcfduntel-state = con_status_free.
  PERFORM determine_telephone_numbers USING l_dfkkcfduntel
                             CHANGING l_dfkkcfduntel-telnr1
                                      l_dfkkcfduntel-telnr2.
* Set priority flag if present dunning activity is the only
* dunning activity for the present dunning notice:
  IF t_tfk047m IS REQUESTED.
    DESCRIBE TABLE t_tfk047m.
    IF sy-tfill = 1.
      l_dfkkcfduntel-has_prio = 'X'.
    ENDIF.
  ENDIF.

* The dunning activity counter is set below!

* Simulation run?
  DATA l_update TYPE xfeld.
  CALL FUNCTION 'FKK_DUNNING_PARAMETER_GET'
    IMPORTING
      e_update = l_update.
  IF l_update = 'X'.
*   This case is SY-SUBRC = 0.
*   Success message for protocol.
    PERFORM message_append USING '>3' 'S' '374' '4'
            l_dfkkcoh-gpart space space space '5'
            CHANGING t_fimsg.
    APPEND t_fimsg.
    IF 0 = 1. MESSAGE s374(>3) WITH l_dfkkcoh-gpart. ENDIF.
    PERFORM create_tel_activity_entry TABLES t_fkkmakt
                                      USING c_fkkmako
                                            l_dfkkcoh-gpart
                              CHANGING l_dfkkcfduntel.
    APPEND l_dfkkcfduntel TO gt_dfkkcfduntel.
    PERFORM insert_dfkkduntel ON COMMIT.
  ELSE.
*   Simulation run.
*   Here we restrict ouselves to the success message for the protocol.
    PERFORM message_append USING '>3' 'S' '374' '4'
            l_dfkkcoh-gpart space space space '5'
            CHANGING t_fimsg.
    APPEND t_fimsg.
    IF 0 = 1. MESSAGE s374(>3) WITH l_dfkkcoh-gpart. ENDIF.
*   Do not create an activity entry.
  ENDIF.

ENDFUNCTION.


*&---------------------------------------------------------------------*
*&      Form  CREATE_TEL_ACTIVITY_ENTRY
*&---------------------------------------------------------------------*
*       Create entry in activity table so that the creation of the lock
*       can be seen in the dunning history:
*       In P_DFKKCFDUNTEL the field AKZAE is changed
*----------------------------------------------------------------------*
FORM create_tel_activity_entry TABLES pt_fkkmakt STRUCTURE fkkmakt
                          USING p_fkkmako TYPE fkkmako
                                p_tel_gpart TYPE dfkkcfduntel-telgpart
                          CHANGING  p_dfkkcfduntel TYPE dfkkcfduntel.

  DATA l_max_akzae TYPE akzae_kk.
  DATA: l_gpart_string TYPE string.

* 1. Find out highest activity counter so far
  SORT pt_fkkmakt BY akzae DESCENDING. " other key flds sould be unique
  READ TABLE pt_fkkmakt INDEX 1.
  l_max_akzae = pt_fkkmakt-akzae.
* 2. Build text for new entry
  CLEAR pt_fkkmakt.
  MOVE-CORRESPONDING p_fkkmako TO pt_fkkmakt.
  pt_fkkmakt-akzae = l_max_akzae + 1.
  pt_fkkmakt-atext = text-300.
  l_gpart_string = p_tel_gpart.
  REPLACE '&1' WITH l_gpart_string INTO pt_fkkmakt-atext.
* Put counter into table entry
  p_dfkkcfduntel-akzae = pt_fkkmakt-akzae.
* Build table key for new entry (for dunning reversal!)
  pt_fkkmakt-tabname = con_tel_table.
* Only content of key fields should be stored
* (Two steps in order to be unicode-compatible!)
  DATA l_fkkcfduntel_key TYPE fkkcfduntel_key.
  MOVE-CORRESPONDING p_dfkkcfduntel TO l_fkkcfduntel_key.
  MOVE l_fkkcfduntel_key TO pt_fkkmakt-tabkey.
* Add new entry
  APPEND pt_fkkmakt.

ENDFORM.     " CREATE_TEL_ACTIVITY_ENTRY

*&---------------------------------------------------------------------*
*&      Form  RECEIVER_DETERMINATION
*&---------------------------------------------------------------------*
FORM receiver_determination CHANGING p_dfkkcoh TYPE dfkkcoh.

* declarations
  DATA: h_applk    LIKE fkkko-applk,
        t_fbstab   LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
  DATA  t_dfkkcoh  LIKE dfkkcoh OCCURS 1 WITH HEADER LINE.

* Determine application
  CALL FUNCTION 'FKK_GET_APPLICATION'
    IMPORTING
      e_applk = h_applk.
* Determine event function module
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_applk  = h_applk
      i_fbeve  = '0770'
    TABLES
      t_fbstab = t_fbstab.
  READ TABLE t_fbstab INDEX 1.
  IF sy-subrc <> 0.
    MESSAGE e209(>3) WITH '0770'.
    STOP.
  ENDIF.
* Execute event
  LOOP AT t_fbstab.
    CALL FUNCTION t_fbstab-funcc
      EXPORTING
        i_dfkkcoh = p_dfkkcoh
      TABLES
        t_dfkkcoh = t_dfkkcoh.
  ENDLOOP.
* where-used-list
  SET EXTENDED CHECK OFF.
  IF 1 = 0. CALL FUNCTION 'FKK_SAMPLE_0770'. ENDIF.
  SET EXTENDED CHECK ON.

* Only 1 receiver assumed!
  READ TABLE t_dfkkcoh INDEX 1 INTO p_dfkkcoh.

ENDFORM.                               " RECEIVER_DETERMINATION

*&---------------------------------------------------------------------*
*&      Form  insert_dfkkduntel
*&---------------------------------------------------------------------*
FORM insert_dfkkduntel.

  INSERT dfkkcfduntel FROM TABLE gt_dfkkcfduntel.
  REFRESH gt_dfkkcfduntel.

ENDFORM.                    " insert_dfkkduntel

*&---------------------------------------------------------------------*
*&      Form  language_determination
*&---------------------------------------------------------------------*
FORM language_determination CHANGING c_dfkkcoh STRUCTURE dfkkcoh.

* declarations
  DATA: h_applk    LIKE fkkko-applk,
        t_fbstab   LIKE tfkfbc OCCURS 1 WITH HEADER LINE.

* determine applkation
  CALL FUNCTION 'FKK_GET_APPLICATION'
    IMPORTING
      e_applk = h_applk.
* determine function module
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_applk  = h_applk
      i_fbeve  = '0768'
    TABLES
      t_fbstab = t_fbstab.
  READ TABLE t_fbstab INDEX 1.
  IF sy-subrc <> 0.
    MESSAGE e209(>3) WITH '0768'.
    STOP.
  ENDIF.
* Execute event
  LOOP AT t_fbstab.
    CALL FUNCTION t_fbstab-funcc
      CHANGING
        c_dfkkcoh = c_dfkkcoh.
  ENDLOOP.
* where-used-list
  SET EXTENDED CHECK OFF.
  IF 1 = 0. CALL FUNCTION 'FKK_SAMPLE_0768'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                               " language_determination

*&---------------------------------------------------------------------*
*&      Form  determine_telephone_numbers
*&---------------------------------------------------------------------*
FORM determine_telephone_numbers
              USING    p_dfkkcfduntel TYPE dfkkcfduntel
              CHANGING p_telnr1 TYPE dfkkcfduntel-telnr1
                       p_telnr2 TYPE dfkkcfduntel-telnr2.

* >> Note 1917773
  DATA: lt_bapiadtel TYPE TABLE OF bapiadtel WITH HEADER LINE,
        lt_adtel     TYPE TABLE OF adtel WITH HEADER LINE.
  DATA: cnt_lines    LIKE SY-TABIX.
  DATA: l_ad1_flags  TYPE ad1_flags.
  DATA: l_but000     TYPE but000.

* Initialize
  CLEAR: p_telnr1, p_telnr2.

* Phone number of business partner
  CALL FUNCTION 'BUPA_ADDRESS_GET_DETAIL'
    EXPORTING
      IV_PARTNER              = p_dfkkcfduntel-telgpart
      IV_VALDT                = p_dfkkcfduntel-ausdt
    TABLES
      ET_ADTEL                = lt_bapiadtel.

*   Address dependent data
*   Take standard address
    READ TABLE lt_bapiadtel WITH KEY std_no = 'X'.
    IF SY-SUBRC EQ 0.
      p_telnr1 = lt_bapiadtel-tel_no.
    ENDIF.

*   Take additional address
    LOOP AT lt_bapiadtel.
      IF NOT lt_bapiadtel-tel_no IS INITIAL AND
        p_telnr1 IS INITIAL.
        p_telnr1 = lt_bapiadtel-tel_no.
      ENDIF.
      IF NOT lt_bapiadtel-tel_no IS INITIAL
        AND lt_bapiadtel-tel_no NE p_telnr1.
        p_telnr2 = lt_bapiadtel-tel_no.
        EXIT.    " Exit from loop
      ENDIF.
    ENDLOOP.

    CHECK p_telnr1 IS INITIAL OR
          p_telnr2 IS INITIAL.
* Address independent data
    CALL FUNCTION 'BUP_BUT000_SELECT_SINGLE'
      EXPORTING
        i_partner    = p_dfkkcfduntel-telgpart
        i_valdt_sel  = p_dfkkcfduntel-ausdt
      IMPORTING
        e_but000  = l_but000
      EXCEPTIONS
        OTHERS    = 1.
    IF     sy-subrc          IS INITIAL AND
      NOT l_but000-addrcomm IS INITIAL.
*     Address independent communication data used
      MOVE 'X' TO l_ad1_flags-flagcomm2.
      CALL FUNCTION 'BUA_ADDRESSINDEP_COMMDATA_GET'
        EXPORTING
          i_partner     = p_dfkkcfduntel-telgpart
          i_addrcomm    = l_but000-addrcomm
          i_xcomm_flags = l_ad1_flags
        TABLES
          et_adtel      = lt_adtel
        EXCEPTIONS
          OTHERS        = 1.
      IF sy-subrc IS INITIAL.
*       Take standard address
        LOOP AT lt_adtel WHERE flgdefault = 'X' AND
                ( valid_from LE p_dfkkcfduntel-ausdt OR
                  valid_from IS INITIAL ) AND
                ( valid_to   GE p_dfkkcfduntel-ausdt OR
                  valid_to IS INITIAL ).
          IF NOT lt_adtel-telnr_long IS INITIAL AND
                 p_telnr1 IS INITIAL.
            p_telnr1 = lt_adtel-telnr_long.
            EXIT.
          ENDIF.
        ENDLOOP.

*       Take additional address
        LOOP AT lt_adtel WHERE ( valid_from LE p_dfkkcfduntel-ausdt OR
                                 valid_from IS INITIAL ) AND
                               ( valid_to GE p_dfkkcfduntel-ausdt OR
                                 valid_to IS INITIAL ).
          IF NOT lt_adtel-telnr_long IS INITIAL AND
                 p_telnr1 IS INITIAL.
            p_telnr1 = lt_adtel-telnr_long.
          ENDIF.
          IF NOT lt_adtel-telnr_long IS INITIAL
             AND lt_adtel-telnr_long NE p_telnr1.
            p_telnr2 = lt_adtel-telnr_long.
            EXIT.    " Exit from loop
          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDIF.
*   << Note 1917773
ENDFORM.                    " determine_telephone_numbers

**&---------------------------------------------------------------------
*
**     Form get_vkont_for_receiver_det
**&---------------------------------------------------------------------
*
** For receiver determination we need a contract account
** This is determined by event 0363 (which originally has
** a different purpose).
** In case of dunning different VKONT and/or VTREF in one dunning letter
** we need a VKONT and/or VTREF for receiver determination.
** We take it from event 0363
** (See note number 0324109 in the System CSN)
*FORM get_vkont_for_receiver_det
*             TABLES t_fkkmaze STRUCTURE fkkmaze
*             USING i_fkkmako  TYPE fkkmako
*             CHANGING c_vkont TYPE dfkkcoh-vkont.
*
*  DATA:  t_fbstab LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
*  DATA   l_applk TYPE applk_kk.
*
*  CALL FUNCTION 'FKK_GET_APPLICATION'
*    IMPORTING
*      e_applk = l_applk.
*  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
*    EXPORTING
*      i_fbeve  = '0363'
*      i_applk  = l_applk
*    TABLES
*      t_fbstab = t_fbstab
*    EXCEPTIONS
*      OTHERS   = 0.
*  LOOP AT t_fbstab.
*    CALL FUNCTION t_fbstab-funcc
*      EXPORTING
*        i_fkkmako = i_fkkmako
*      IMPORTING
*        e_vkont   = c_vkont
*      TABLES
*        t_fkkmaze = t_fkkmaze
*      EXCEPTIONS
*        OTHERS    = 0.
*  ENDLOOP.
** Where-used list
*  SET EXTENDED CHECK OFF.
*  IF 0 = 1. CALL FUNCTION 'FKK_SAMPLE_0363'. ENDIF.
*  SET EXTENDED CHECK ON.
*
*ENDFORM.                    "get_vkont_for_receiver_det
