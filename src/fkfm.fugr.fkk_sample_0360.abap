FUNCTION fkk_sample_0360.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_XNETT) TYPE  BOOLE-BOOLE DEFAULT SPACE
*"     REFERENCE(I_ONLY_CALC) TYPE  XFELD DEFAULT SPACE
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"      T_FKKMAKT STRUCTURE  FKKMAKT
*"      T_FKKOP STRUCTURE  FKKOP
*"      T_FKKOPK STRUCTURE  FKKOPK
*"      T_FIMSG STRUCTURE  FIMSG
*"      T_FKKOPL STRUCTURE  FKKOPL OPTIONAL
*"  CHANGING
*"     REFERENCE(C_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     REFERENCE(C_FKKKO) LIKE  FKKKO STRUCTURE  FKKKO
*"----------------------------------------------------------------------

* FIKEY is submitted via global parameter _FIKEY
* (see FORM create_lines_new)

* declaration
  DATA: h_tfk047b          TYPE tfk047b,
        l_tfk047u          TYPE tfk047u,
        l_chgid            TYPE chgid_kk.

* Initialize global fiels which may be filled inside FKK_SAMPLE_0360
* by event 0363. The values are also used by FKK_SAMPLE_0361 and _0362.
  CLEAR: g_vkont, g_vtref, g_subap, g_spart, g_segment, g_prctr,
         g_segment_required.

*-determine applikation------------------------------------------------
  CALL FUNCTION 'FKK_GET_APPLICATION'
    IMPORTING
      e_applk = g_applk_036i.

  IF c_fkkmako-step IS INITIAL.
*   determine the dunning level customizing
    CALL FUNCTION 'FKK_GET_TFK047'
      EXPORTING
        i_mahnv     = c_fkkmako-mahnv
        i_mahns     = c_fkkmako-mahns
      IMPORTING
        e_tfk047b   = h_tfk047b
      EXCEPTIONS
        no_tfk047b  = 1
        param_error = 2
        OTHERS      = 3.
    IF sy-subrc <> 0.
      CALL FUNCTION 'FKK_DUNNING_MESSAGE_APPEND'
        EXPORTING
          msgid   = sy-msgid
          msgno   = sy-msgno
          msgv1   = sy-msgv1
          msgv2   = sy-msgv2
          msgv3   = sy-msgv3
          msgv4   = sy-msgv4
          msgpr   = '1'
        TABLES
          t_fimsg = t_fimsg.

      EXIT.
    ELSE.
      MOVE h_tfk047b-chgid TO l_chgid.
    ENDIF.
  ELSE.

*   Flexible dunning
    CALL FUNCTION 'FKK_GET_TFK047U'
      EXPORTING
        i_step          = c_fkkmako-step
      IMPORTING
        e_tfk047u       = l_tfk047u
      EXCEPTIONS
        not_found       = 1
        parameter_error = 2
        OTHERS          = 3.
    IF sy-subrc <> 0.
      CALL FUNCTION 'FKK_DUNNING_MESSAGE_APPEND'
        EXPORTING
          msgid   = sy-msgid
          msgno   = sy-msgno
          msgv1   = sy-msgv1
          msgv2   = sy-msgv2
          msgv3   = sy-msgv3
          msgv4   = sy-msgv4
          msgpr   = '1'
        TABLES
          t_fimsg = t_fimsg.

      EXIT.
    ELSE.
      MOVE l_tfk047u-chgid TO l_chgid.
    ENDIF.
  ENDIF.

* check for dunning charge id
  IF l_chgid = space.
    CLEAR gt_fkkchg. REFRESH gt_fkkchg.
*-Übergabe der Messages
    EXIT.
  ENDIF.

* Initialize
  CLEAR gt_fkkchg. REFRESH gt_fkkchg.
* determine all charges
  c_fkkmako-chgid = l_chgid.
  PERFORM determine_charges
    TABLES   gt_fkkchg
             t_fimsg
    USING    c_fkkmako-gpart c_fkkmako-waers
             c_fkkmako-msalm c_fkkmako-chgid
    CHANGING c_fkkmako-bonit.

  IF i_only_calc = space.
    CALL FUNCTION 'FKK_SEGMENT_REQUIRED'
      EXPORTING
        i_bukrs   = c_fkkmako-stdbk
        i_date    = sy-datum
      IMPORTING
        is_active = g_segment_required.

    IF     c_fkkmako-vkont    IS INITIAL OR
           c_fkkmako-vtref    IS INITIAL OR
       NOT g_segment_required IS INITIAL.
*     For dunning different VKONT/VTREF in one dunning group the fields
*     VKONT/VTREF are not set in FKKMAKO. Therefore they have to be
*     determined from the lines of T_FKKMAZE
      CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
        EXPORTING
          i_fbeve  = gc_event_0363
          i_applk  = g_applk_036i
        TABLES
          t_fbstab = t_fbstab
        EXCEPTIONS
          OTHERS   = 0.
      LOOP AT t_fbstab.
        CALL FUNCTION t_fbstab-funcc
          EXPORTING
            i_fkkmako          = c_fkkmako
            i_segment_required = g_segment_required
          IMPORTING
            e_vkont            = g_vkont
            e_vtref            = g_vtref
            e_subap            = g_subap
            e_spart            = g_spart
            e_segment          = g_segment
            e_prctr            = g_prctr
          TABLES
            t_fkkmaze          = t_fkkmaze
          EXCEPTIONS
            OTHERS             = 1.
*       Use global variables g_vkont/g_vtref because these values
*       have to be used
*       for all up to three charges but are determined only once in the
*       present function module for the first charge
*       and fkkmako should not be changed outside the events 0360-0362.
        IF sy-subrc <> 0. " handle error
*         In case of error use values from FKKMAKO
*         (Only ONE of them may be not initial.)
          g_vkont = c_fkkmako-vkont.
          g_vtref = c_fkkmako-vtref.
          g_subap = c_fkkmako-subap.
          g_spart = c_fkkmako-spart.
        ENDIF.
      ENDLOOP.
*     Where-used list
      SET EXTENDED CHECK OFF.
      IF 0 = 1. CALL FUNCTION 'FKK_SAMPLE_0363'. ENDIF.
      SET EXTENDED CHECK ON.
    ELSE.
*     This is the normal case. The VKONT, VTREF and SPART from
*     FKKMAKO have to be used
*     when creating lines of fkkop for charges in form create_lines_new.
      g_vkont = c_fkkmako-vkont.
      g_vtref = c_fkkmako-vtref.
      g_subap = c_fkkmako-subap.
      g_spart = c_fkkmako-spart.
    ENDIF.
  ENDIF.

* create lines
  READ TABLE gt_fkkchg INDEX 1.
  IF sy-subrc = 0.
*   First charge: amount and charge type
    c_fkkmako-mge1m = gt_fkkchg-betrg.
    c_fkkmako-mg1ty = gt_fkkchg-chgty.
*   c_fkkmako-post1 = ?       Verbuchungskennzeichen soll sich aus
*                             Haupt- und Teilvorgang ergeben!
    IF i_only_calc = space.
      PERFORM create_lines
        TABLES   t_fimsg
                 t_fkkop
                 t_fkkopk
        USING    c_fkkmako
                 gt_fkkchg
                 g_vkont           " !!!
                 g_vtref           " !!!
                 g_subap           " !!!
                 g_spart           " !!!!
                 i_xnett
        CHANGING c_fkkko.

*--fill form bundle number for dunning charge
      FIELD-SYMBOLS : <fbnum_1> TYPE any,
                      <fbnum_2> TYPE any.
      DATA : flg_active TYPE flag.
      CALL FUNCTION 'FKK_CHECK_SWITCH_ACTIVE'
        EXPORTING
          i_switch = 'PSCD_TRM_CC_1'
        IMPORTING
          e_active = flg_active.
      IF flg_active EQ abap_true.
        READ TABLE t_fkkmaze INDEX 1.
        ASSIGN COMPONENT 'FBNUM' OF STRUCTURE t_fkkmaze TO <fbnum_1>.
        IF sy-subrc IS INITIAL
          AND <fbnum_1> IS NOT INITIAL.
          LOOP AT t_fkkop.
            ASSIGN COMPONENT 'FBNUM' OF STRUCTURE t_fkkop TO <fbnum_2>.
            IF sy-subrc IS INITIAL.
              <fbnum_2> = <fbnum_1>.
              MODIFY t_fkkop.
            ENDIF.
          ENDLOOP.
        ENDIF.
      ENDIF.

*     Message for protocol
      DATA: l_betrw TYPE sy-msgv2.
*     External display of currency amount
      WRITE: gt_fkkchg-betrg TO l_betrw CURRENCY gt_fkkchg-waers
      LEFT-JUSTIFIED.

      CALL FUNCTION 'FKK_DUNNING_MESSAGE_APPEND'
        EXPORTING
          msgid   = '>3'
          msgno   = '265'
          msgv1   = '1'
          msgv2   = l_betrw
          msgv3   = gt_fkkchg-waers
          msgpr   = '4'
        TABLES
          t_fimsg = t_fimsg.
      SET EXTENDED CHECK OFF.
      IF 1 = 2.  MESSAGE s265(>3). ENDIF.
      SET EXTENDED CHECK ON.
    ENDIF.
  ELSE.
    CLEAR c_fkkmako-mge1m.
  ENDIF.

ENDFUNCTION.
*&---------------------------------------------------------------------*
*&      Form  DETERMINE_CHARGES
*&---------------------------------------------------------------------*
*       Credit worthiness is a changing parameter but not
*       changed any longer (GD Nov 2001)
*&---------------------------------------------------------------------*
FORM determine_charges TABLES  t_fkkchg  STRUCTURE fkkchg
                               t_fimsg STRUCTURE fimsg
                           USING    i_gpart LIKE fkkmako-gpart
                                    i_waers LIKE fkkmako-waers
                                    i_msalm LIKE fkkmako-msalm
                                    i_chgid TYPE fkkmako-chgid
                           CHANGING
                                    c_bonit LIKE fkkmako-bonit.

* Charge type fields of fkkmako are set later!

* Die Bonität soll aus dem Mahnvorschlagslauf kommen und
* hier nicht neu bestimmt werden. Daher wird das folgende
* Coding dahingehend geaendert, dass NICHT die aktuelle
* Bonitaet bestimmt wird!   (GD Nov 2001)
*  IF c_bonit IS INITIAL OR c_bonit = '00000'.
  IF 0 = 1.
*   Determine credit rating with FI-CA function module
    CALL FUNCTION 'FKK_CALCULATE_CREDIT_RATING'
      EXPORTING
        i_gpart = i_gpart
      IMPORTING
        e_bonit = c_bonit
      EXCEPTIONS
        OTHERS  = 0.
  ENDIF.

* determine dunning charges
  CALL FUNCTION 'FKK_CALC_CHARGES'
    EXPORTING
      i_waers  = i_waers
      i_betrw  = i_msalm
      i_bonit  = c_bonit
      i_chgid  = i_chgid
    TABLES
      t_fkkchg = t_fkkchg
    EXCEPTIONS
      OTHERS   = 1.
  IF sy-subrc <> 0.
    CALL FUNCTION 'FKK_DUNNING_MESSAGE_APPEND'
      EXPORTING
        msgid   = sy-msgid
        msgno   = sy-msgno
        msgv1   = sy-msgv1
        msgv2   = sy-msgv2
        msgv3   = sy-msgv3
        msgv4   = sy-msgv4
        msgpr   = '1'
      TABLES
        t_fimsg = t_fimsg.
*    mac_appl_log_msg sy-msgty sy-msgid sy-msgno
*          sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
*         '1' gl_para_makt-probclass.
  ENDIF.

ENDFORM.                               " DETERMINE_CHARGES
*&---------------------------------------------------------------------*
*&      Form  CREATE_LINES
*&---------------------------------------------------------------------*
FORM create_lines      TABLES   t_fimsg   STRUCTURE fimsg
                                t_fkkop   STRUCTURE fkkop
                                t_fkkopk  STRUCTURE fkkopk
                       USING    i_fkkmako LIKE fkkmako
                                t_fkkchg  LIKE fkkchg
                                i_vkont   LIKE fkkmako-vkont
                                i_vtref   LIKE fkkmako-vtref
                                i_subap   LIKE fkkmako-subap
                                i_spart   LIKE fkkmako-spart
                                i_xnett   LIKE boole-boole
                       CHANGING e_fkkko   LIKE fkkko.

*-Deklaration----------------------------------------------------------
  DATA: h_tfk033d   LIKE tfk033d,
        h_text(100) TYPE c.
  DATA: l_f_fkk_segmt_bp TYPE fkk_segmt_bp.
  DATA: lt_sakfa         LIKE fkksakfa OCCURS 0 WITH HEADER LINE.

*-Belegart zum Gebührentyp ermitteln-----------------------------------
  h_tfk033d-applk = g_applk_036i.
  h_tfk033d-buber = '1110'.
  h_tfk033d-key01 = t_fkkchg-chgty.
  CALL FUNCTION 'FKK_ACCOUNT_DETERMINE'
    EXPORTING
      i_tfk033d           = h_tfk033d
    IMPORTING
      e_tfk033d           = h_tfk033d
    EXCEPTIONS
      error_in_input_data = 1
      OTHERS              = 2.
  IF sy-subrc <> 0.
    CALL FUNCTION 'FKK_DUNNING_MESSAGE_APPEND'
      EXPORTING
        msgid   = sy-msgid
        msgno   = sy-msgno
        msgv1   = sy-msgv1
        msgv2   = sy-msgv2
        msgv3   = sy-msgv3
        msgv4   = sy-msgv4
        msgpr   = '1'
      TABLES
        t_fimsg = t_fimsg.
*    mac_appl_log_msg sy-msgty sy-msgid sy-msgno
*          sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
*         '1' gl_para_makt-probclass.
  ENDIF.

*-INIT-----------------------------------------------------------------
  CLEAR t_fkkop.

*-Falls nein: Kriterien aus den Vorgaengen ermitteln-------------------
  t_fkkop-hvorg = t_fkkchg-hvorg.
  t_fkkop-tvorg = t_fkkchg-tvorg.

*-Belegaufbau----------------------------------------------------------
*-Kopf-----------------------------------------------------------------
  CLEAR e_fkkko.
  e_fkkko-fikey = _fikey.                                   " global
  e_fkkko-applk = g_applk_036i.
  e_fkkko-blart = h_tfk033d-fun01.
  e_fkkko-cpudt = sy-datum.
  e_fkkko-herkf = '11'.  " Document source key for Dunning Run Document
* Where-used for document source key
  IF  0 = 1. CALL FUNCTION 'FKK_HERKF_11'. ENDIF.
  e_fkkko-cputm = sy-uzeit.
  e_fkkko-waers = i_fkkmako-waers.
  e_fkkko-bldat = i_fkkmako-ausdt.                   " Note 1400307
  e_fkkko-budat = i_fkkmako-ausdt.                   " Note 1400307
  IF NOT t_fkkop-stakz IS INITIAL. e_fkkko-bltyp = '2'. ENDIF.

*-Geschäftspartnerposition---------------------------------------------
  t_fkkop-opupk = 1.
  t_fkkop-opupz = space.
  t_fkkop-bukrs = i_fkkmako-stdbk.
  t_fkkop-gsber = i_fkkmako-gsber.
  t_fkkop-gpart = i_fkkmako-gpart.
* t_fkkop-vktyp = optab-vktyp.
* t_fkkop-vkont = i_fkkmako-vkont.
  t_fkkop-vkont = i_vkont.
  t_fkkop-vtref = i_vtref.
  t_fkkop-subap = i_subap.
  t_fkkop-applk = e_fkkko-applk.
  t_fkkop-blart = e_fkkko-blart.
* Keine Sparte wenn ohne Vertrag gebucht, SD-Fall
  IF i_vtref IS INITIAL.
    CLEAR t_fkkop-spart.
  ELSE.
    t_fkkop-spart = i_spart.
  ENDIF.
  t_fkkop-segment = g_segment.
  t_fkkop-prctr = g_prctr.
  t_fkkop-bldat = i_fkkmako-ausdt.                   " Note 1400307
  t_fkkop-budat = i_fkkmako-ausdt.                   " Note 1400307

*-Buchungstext aus Belegart ermitteln----------------------------------
  CALL FUNCTION 'FKK_BLART_CHECK'
    EXPORTING
      i_applk = e_fkkko-applk
      i_blart = e_fkkko-blart
    IMPORTING
      e_ltext = h_text
    EXCEPTIONS
      OTHERS  = 1.
  IF sy-subrc <> 0.
    h_text = '*'.
  ENDIF.

  t_fkkop-optxt = h_text.
  t_fkkop-waers = i_fkkmako-waers.
* Determine due date   Note 1481355
* According to the legal requirement in most countries,
* the due date of dunning charges is equal to the date of dunning
* (E.g. §271 (1) BGB )
* Therefore the event 1330 is not used here and the payment
* conditions in the contract account are not taken into account.
* The note 1400307 had to be taken back
* If you want to change the Due Date, Due Date for Cash Discount,
* or Cash discount rate, you should create your own function module
* for event 0360 or change the fields FAEDN, FAEDS or  SKTPZ in the
* event 1102.
* An example for such implementation could be the FORM set_due_date
  t_fkkop-faedn = i_fkkmako-ausdt.                   " Note 1481355

  t_fkkop-betrw = t_fkkchg-betrg.
* t_fkkop-prgrp = optab-prgrp.
* t_fkkop-bugrd = t_tfk033d-fun02.

*-Weitere Felder holen-------------------------
  REFRESH t_fbstab.
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve       = '1102'
      i_applk       = g_applk_036i
    TABLES
      t_fbstab      = t_fbstab
    EXCEPTIONS
      error_message = 1
      OTHERS        = 2.
  IF sy-subrc NE 0.
*-Message--------------------------------------------------------------
    CALL FUNCTION 'FKK_DUNNING_MESSAGE_APPEND'
      EXPORTING
        msgid   = '>3'
        msgno   = '209'
        msgv1   = '1102'
        msgpr   = '1'
      TABLES
        t_fimsg = t_fimsg.
*    mac_appl_log_msg 'I' '>3' '209'
*                  '1102' space space space
*                 '1' gl_para_makt-probclass.
    SET EXTENDED CHECK OFF.
    IF 1 = 2. MESSAGE s209(>3). ENDIF.
    SET EXTENDED CHECK ON.
    EXIT.
  ENDIF.

  LOOP AT t_fbstab.
    CALL FUNCTION t_fbstab-funcc
      EXPORTING
        i_fkkop = t_fkkop
        i_fkkko = e_fkkko
      IMPORTING
        e_fkkop = t_fkkop
      EXCEPTIONS                                             ">> Note 2335225
        error_message = 1.
    IF sy-subrc NE 0.
     message id sy-msgid type sy-msgty number sy-msgno
        with sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.                                                   "<< Note 2335225
  ENDLOOP.
*-Verwendungsnachweis--------------------------------------------------
  SET EXTENDED CHECK OFF.
  IF 1 = 2. CALL FUNCTION 'FKK_SAMPLE_1102'. ENDIF.
  SET EXTENDED CHECK ON.

*-Mitbuchkontenfindung-------------------------------------------------
  REFRESH t_fbstab.
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve       = '1101'
      i_applk       = g_applk_036i
    TABLES
      t_fbstab      = t_fbstab
    EXCEPTIONS
      error_message = 1
      OTHERS        = 2.
  IF sy-subrc NE 0.
*-Message--------------------------------------------------------------
    CALL FUNCTION 'FKK_DUNNING_MESSAGE_APPEND'
      EXPORTING
        msgid   = '>3'
        msgno   = '209'
        msgv1   = '1101'
        msgpr   = '1'
      TABLES
        t_fimsg = t_fimsg.
*    mac_appl_log_msg 'I' '>3' '209'
*                  '1102' space space space
*                 '1' gl_para_makt-probclass.
    SET EXTENDED CHECK OFF.
    IF 1 = 2. MESSAGE s209(>3). ENDIF.
    SET EXTENDED CHECK ON.
    EXIT.
  ENDIF.
  LOOP AT t_fbstab.
    CALL FUNCTION t_fbstab-funcc
      EXPORTING
        i_fkkop             = t_fkkop
      IMPORTING
        e_hkont             = t_fkkop-hkont
      EXCEPTIONS
        error_in_input_data = 1
        error_message       = 2                        ">> Note 2335225
        OTHERS              = 3.
    IF sy-subrc NE 0.
     message id sy-msgid type sy-msgty number sy-msgno
        with sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.                                             "<< Note 2335225
  ENDLOOP.
*-Verwendungsnachweis--------------------------------------------------
  SET EXTENDED CHECK OFF.
  IF 1 = 2. CALL FUNCTION 'FKK_SAMPLE_1101'. ENDIF.
  SET EXTENDED CHECK ON.

  IF NOT g_segment_required IS INITIAL AND
         t_fkkop-segment    IS INITIAL.
    MOVE: t_fkkop-bukrs TO l_f_fkk_segmt_bp-bukrs,
          t_fkkop-gsber TO l_f_fkk_segmt_bp-gsber,
          t_fkkop-spart TO l_f_fkk_segmt_bp-spart,
          t_fkkop-hkont TO l_f_fkk_segmt_bp-hkont,
          t_fkkop-kofiz TO l_f_fkk_segmt_bp-kofiz,
          t_fkkop-hvorg TO l_f_fkk_segmt_bp-hvorg,
          t_fkkop-tvorg TO l_f_fkk_segmt_bp-tvorg.

    CALL FUNCTION 'FKK_SEGMENT_GET_DEFAULT_BP'
      EXPORTING
        i_applk        = t_fkkop-applk
        i_fkk_segmt_bp = l_f_fkk_segmt_bp
      IMPORTING
        e_segment      = t_fkkop-segment.
  ENDIF.

*------- check, whether business area and profitcenter are allowed
  IF t_fkkop-gsber NE space
  OR t_fkkop-prctr NE space.
    CALL FUNCTION 'FKK_HKONT_FIELD_SEL_LIST_READ'
      EXPORTING
        i_hkont = t_fkkop-hkont
        i_bukrs = t_fkkop-bukrs
      TABLES
        t_sakfa = lt_sakfa.
    LOOP AT lt_sakfa WHERE tname = 'FKKOP'
                     AND   fstat = '-'.
      IF lt_sakfa-fname = 'GSBER'.
        t_fkkop-gsber = space.
      ELSEIF lt_sakfa-fname = 'PRCTR'.
        t_fkkop-prctr = space.
      ENDIF.
    ENDLOOP.
  ENDIF.

  APPEND t_fkkop.

*-Gegenposition gibt es nur bei echten Buchungen-----------------------
  CHECK t_fkkop-stakz = space.

*-Steuerzeilen erzeugen -----------------------------------------------
  DATA: loc_opupk LIKE fkkopk-opupk,
        loct_tax1 LIKE fkktaxlin OCCURS 0 WITH HEADER LINE,
        BEGIN OF loct_tax2 OCCURS 3,
          bukrs              LIKE fkkopk-bukrs,
          mwskz              LIKE fkkopk-mwskz,
          txjco              LIKE fkkopk-txjco,
          txjcd              LIKE fkkopk-txjcd,
          txcnt              LIKE fkkopk-txcnt,
          txdat              LIKE fkkopk-txdat,
          ktosl              LIKE fkkopk-ktosl,
          kschl              LIKE fkkopk-kschl,
          hkont              LIKE fkkopk-hkont,
          stprz              LIKE fkkopk-stprz,
          betrw              LIKE fkkopk-betrw,
          sbasw              LIKE fkkopk-sbasw,
        END OF loct_tax2.
  DATA: loc_fkktaxexc LIKE fkktaxexc,
        loc_txexk     LIKE fkkopk-txexk.
* tax country
  DATA: lv_landl       TYPE landl_kk,
        lv_tax_country TYPE fot_tax_country.

  REFRESH t_fkkopk.
  LOOP AT t_fkkop WHERE mwskz NE space.
    MOVE-CORRESPONDING t_fkkop TO loc_fkktaxexc.
    CALL FUNCTION 'FKK_TAX_EXEMPT_KEY_DETERMINE'
      EXPORTING
        i_fkktaxexc = loc_fkktaxexc
      IMPORTING
        e_exc_key   = loc_txexk.

*   Determine tax country
    IF t_fkkop-tax_country IS INITIAL.
      CALL FUNCTION 'FKK_LANDL_DEFAULT_FOR_FKKOP'
        EXPORTING
          I_GPART             = t_fkkop-gpart
          I_VKONT             = t_fkkop-vkont
          I_BUKRS             = t_fkkop-bukrs
        CHANGING
          C_LANDL             = lv_landl
          C_TAX_COUNTRY       = lv_tax_country.
    ELSE.
      lv_tax_country = t_fkkop-tax_country.
    ENDIF.

    CALL FUNCTION 'FKK_TAX_LINES_CREATE'
      EXPORTING
        i_applk    = e_fkkko-applk
        i_waers    = e_fkkko-waers
        i_bukrs    = t_fkkop-bukrs
        i_betrw    = t_fkkop-betrw
        i_mwskz    = t_fkkop-mwskz
        i_txjcd    = t_fkkop-txjcd
        i_txdat    = e_fkkko-bldat
        i_budat    = e_fkkko-budat
        i_bldat    = e_fkkko-bldat
        i_xnett    = i_xnett
        i_exc_key  = loc_txexk
        i_tax_country = lv_tax_country  "enhancement for Tax_Country
      TABLES
        t_taxlines = loct_tax1.
    LOOP AT loct_tax1.
      CLEAR loct_tax2.
      loct_tax2-bukrs = t_fkkop-bukrs.
      loct_tax2-mwskz = loct_tax1-mwskz.
      loct_tax2-txjcd = loct_tax1-txjcd.
      loct_tax2-txjco = loct_tax1-txjco.
      loct_tax2-txcnt = loct_tax1-txcnt.
      loct_tax2-txdat = loct_tax1-txdat.
      loct_tax2-hkont = loct_tax1-hkont.
      loct_tax2-ktosl = loct_tax1-ktosl.
      loct_tax2-kschl = loct_tax1-kschl.
      loct_tax2-stprz = loct_tax1-stprz.
      loct_tax2-betrw = - loct_tax1-sbetw.
      loct_tax2-sbasw = - loct_tax1-sbasw.
      COLLECT loct_tax2.

      IF NOT i_xnett IS INITIAL.
        t_fkkop-betrw = t_fkkop-betrw + loct_tax1-sbetw.
        MODIFY t_fkkop.
      ENDIF.
    ENDLOOP.
  ENDLOOP.

  LOOP AT loct_tax2 WHERE betrw NE 0
                    OR    sbasw NE 0.
    CLEAR t_fkkopk.
    MOVE-CORRESPONDING loct_tax2 TO t_fkkopk.
    loc_opupk = loc_opupk + 1.
    t_fkkopk-opupk = loc_opupk.
    t_fkkopk-fikey = e_fkkko-fikey.
    CALL FUNCTION 'FKK_FKKOPK_COMPLETE_CHECK'
      EXPORTING
        i_fkkko  = e_fkkko
        i_fkkopk = t_fkkopk.
    APPEND t_fkkopk.
  ENDLOOP.

*-Funktionsbaustein für Gegenposition-Ermittlung bestimmen -------------
  REFRESH t_fbstab.
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve       = '1100'
      i_applk       = g_applk_036i
    TABLES
      t_fbstab      = t_fbstab
    EXCEPTIONS
      error_message = 1
      OTHERS        = 2.
  IF sy-subrc NE 0.
*---Message--------------------------------------------------------------
    CALL FUNCTION 'FKK_DUNNING_MESSAGE_APPEND'
      EXPORTING
        msgid   = '>3'
        msgno   = '209'
        msgv1   = '1100'
        msgpr   = '1'
      TABLES
        t_fimsg = t_fimsg.
*      mac_appl_log_msg 'I' '>3' '209'
*                    '1100' space space space
*                   '1' gl_para_makt-probclass.
    SET EXTENDED CHECK OFF.
    IF 1 = 2. MESSAGE s209(>3). ENDIF.
    SET EXTENDED CHECK ON.
    EXIT.
  ENDIF.
  LOOP AT t_fbstab.
*---Gegenposition ermitteln----------------------------------------------
    CALL FUNCTION t_fbstab-funcc
      EXPORTING                                      " Note 1462912
        i_fkkko  = e_fkkko                           " Note 1462912
      TABLES
        t_fkkop  = t_fkkop
        t_fkkopk = t_fkkopk
      EXCEPTIONS
        OTHERS   = 2.
  ENDLOOP.
*-Verwendungsnachweis--------------------------------------------------
  SET EXTENDED CHECK OFF.
  IF 1 = 2. CALL FUNCTION 'FKK_SAMPLE_1100'. ENDIF.
  SET EXTENDED CHECK ON.

* Pick up CO defaults
  LOOP AT t_fkkopk WHERE sbasw EQ 0.
* Set CO data
    CALL FUNCTION 'FKK_FKKOPK_ADD_CO_DEFAULT_DATA'
      EXPORTING
        i_fkkko       = e_fkkko
      CHANGING
        c_fkkopk      = t_fkkopk
      EXCEPTIONS
        error_message = 2
        OTHERS        = 1.
    IF sy-subrc EQ 0.
      MODIFY t_fkkopk.
    ENDIF.
  ENDLOOP.

* Get segment from t_fkkop or default segment for t_fkkopk-hkont
  CHECK NOT g_segment_required IS INITIAL.
  READ TABLE t_fkkop INDEX 1.

  LOOP AT t_fkkopk WHERE segment IS INITIAL AND
                         sbasw   IS INITIAL.
    IF NOT t_fkkop-segment IS INITIAL.
      MOVE t_fkkop-segment TO t_fkkopk-segment.
      MODIFY t_fkkopk TRANSPORTING segment.

    ELSE.
      CALL FUNCTION 'FKK_SEGMENT_GET_DEFAULT'
        EXPORTING
          i_bukrs   = t_fkkopk-bukrs
          i_hkont   = t_fkkopk-hkont
          i_seggr   = ' '
        IMPORTING
          e_segment = t_fkkopk-segment
        EXCEPTIONS
          OTHERS    = 1.
      IF sy-subrc EQ 0.
        MODIFY t_fkkopk TRANSPORTING segment.
*       Same default segment for t_fkkop
        MOVE t_fkkopk-segment TO t_fkkop-segment.
        MODIFY t_fkkop INDEX 1 TRANSPORTING segment.
      ENDIF.

    ENDIF.
  ENDLOOP.

ENDFORM.                               " CREATE_LINES

*&---------------------------------------------------------------------*
*&      Form  SET_DUE_DATE
*&---------------------------------------------------------------------*
FORM set_due_date USING  u_vkont LIKE fkkmako-vkont   " Note 1400307
                         u_applk LIKE fkkko-applk
                         u_bldat LIKE fkkop-bldat
                         u_budat LIKE fkkop-budat
                         u_cpudt LIKE fkkko-cpudt
                CHANGING c_faedn LIKE fkkop-faedn.    " Note 1400307

 DATA: l_fkkvkp LIKE FKKVKP.

  IF u_vkont IS INITIAL.
    c_faedn = u_budat.
    RETURN.
  ENDIF.

* Read Vkonto
  CALL FUNCTION 'FKK_ACCOUNT_READ'
    EXPORTING
      i_vkont         = u_vkont
    IMPORTING
      e_fkkvkp        = l_fkkvkp
    EXCEPTIONS
      not_found       = 1
      others          = 2.
  IF sy-subrc <> 0.
    c_faedn = u_budat.
    RETURN.
  ENDIF.

  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve  = '1330'
      i_applk  = u_applk
    TABLES
      t_fbstab = t_fbstab
    EXCEPTIONS
      OTHERS   = 1.

  LOOP AT t_fbstab.
    CALL FUNCTION t_fbstab-funcc
      EXPORTING
        i_fkkvkp           = l_fkkvkp
        i_bldat            = u_bldat
        i_budat            = u_budat
        i_cpudt            = u_cpudt
      IMPORTING
        e_faedn            = c_faedn         " Note 1464850
      EXCEPTIONS
        not_found          = 1
        zahlkond_incorrect = 2.
    IF sy-subrc <> 0.
      c_faedn = u_budat.
    ENDIF.
  ENDLOOP.
  IF sy-subrc <> 0.
    c_faedn = u_budat.
  ENDIF.
* Where use list
  SET EXTENDED CHECK OFF.
  IF 1 = 2.
    CALL FUNCTION 'FKK_SAMPLE_1330'.
  ENDIF.
  SET EXTENDED CHECK ON.
ENDFORM.                                              " SET_DUE_DATE
