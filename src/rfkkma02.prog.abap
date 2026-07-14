*&---------------------------------------------------------------------*
*& Report  RFKKMA02                                                    *
*&---------------------------------------------------------------------*
*& Ausgabe der Mahnhistorie
*& Dunning history
*&---------------------------------------------------------------------*

REPORT  rfkkma02 MESSAGE-ID >3.

TABLES: fkkmako, tfk047u, tfk047x.    " Needed for definition of select-options

*****************Global data declaration********************************
INCLUDE rfkkma02top.
DATA  gx_variant LIKE disvariant.
DATA  gx_variant1 LIKE disvariant.
DATA  gx_variant2 LIKE disvariant.
DATA  g_exit(1) TYPE c.
DATA  g_exit1(1) TYPE c.
DATA  g_exit2(1) TYPE c.
DATA  xdisplay(1) TYPE c.
DATA  i_fkkop LIKE fkkop.
DATA: h_applk LIKE fkkko-applk.
DATA  layout TYPE slis_layout_alv.
DATA: lv_mibel_empty TYPE abap_bool VALUE abap_true.

DATA: i_fkkmakt TYPE TABLE OF fkkmactivity WITH HEADER LINE.
DATA: gp_arcdt TYPE arcdt_kk.
DATA: gt_fkkmaze TYPE TABLE OF fkkmaze.                     " 2216402
FIELD-SYMBOLS: <fs_fkkmako> TYPE fkkmako,
               <fs_fkkmaze> TYPE fkkmaze.

CONSTANTS: c_limit_sel_warning LIKE sy-dbcnt VALUE 2000,
           c_limit_plus_1      LIKE sy-dbcnt VALUE 2001,
           c_reversal_max_num  LIKE sy-dbcnt VALUE 100.

*****************Selectionscreen***************************************
*SELECTION-SCREEN SKIP 2.
SELECTION-SCREEN BEGIN OF BLOCK rahmen1 WITH FRAME TITLE TEXT-001.
  SELECTION-SCREEN BEGIN OF BLOCK rahmen2 WITH FRAME TITLE TEXT-002.
    SELECT-OPTIONS:
           gpart FOR fkkmako-gpart,
           vkont FOR fkkmako-vkont,
           vtref FOR fkkmako-vtref,
           vkontgrp FOR fkkmako-vkontgrp MODIF ID cm,
           vtrefgrp FOR fkkmako-vtrefgrp MODIF ID cm,
           grpfield FOR fkkmako-grpfield NO-DISPLAY,
           itemgrp  FOR fkkmako-itemgrp  NO-DISPLAY,
           bukrs FOR fkkmako-opbuk,   " Is company code group!
           laufd FOR fkkmako-laufd,
           laufi FOR fkkmako-laufi,
           mazae FOR fkkmako-mazae,
           ausdt FOR fkkmako-ausdt NO-DISPLAY,
           mahnv FOR fkkmako-mahnv,
           mahns FOR fkkmako-mahns,
           step  FOR tfk047u-step MODIF ID cm,
           strat FOR tfk047x-strat MODIF ID cm,
           relea    FOR fkkmako-relea    NO-DISPLAY,
           reldate  FOR fkkmako-reldate  NO-DISPLAY,
           relgroup FOR fkkmako-relgroup NO-DISPLAY.
    PARAMETERS: p_print TYPE mdrkdsel_kk DEFAULT ' ',
                p_storn TYPE xselxmsto_kk DEFAULT ' ',
                p_gptxt TYPE gptext_dun_kk DEFAULT 'X'.
* >>> 2216402
    SELECTION-SCREEN BEGIN OF LINE.
      PARAMETERS xarch AS CHECKBOX USER-COMMAND check1.
      SELECTION-SCREEN COMMENT (21) FOR FIELD xarch.
      SELECTION-SCREEN COMMENT (5) FOR FIELD arcdt.
      PARAMETERS arcdt TYPE arcdt_kk DEFAULT gp_arcdt.
    SELECTION-SCREEN END OF LINE.
* <<< 2216402
  SELECTION-SCREEN END OF BLOCK rahmen2.
  SELECTION-SCREEN SKIP 1.
  PARAMETERS: p_vari LIKE disvariant-variant.
  PARAMETERS: p_vari1 LIKE disvariant-variant.
  PARAMETERS: p_vari2 LIKE disvariant-variant.
  PARAMETERS: max_sel TYPE tbmaxsel.
* Für Aufruf aus der Transaktion VYM10 (Versicherungsmahnhist)
* Soll ein anderer GUI-Status verwendet werden:
  PARAMETERS: p_vym10 TYPE xfeld DEFAULT space NO-DISPLAY.
SELECTION-SCREEN END OF BLOCK rahmen1.

*--- Berechtigungsprüfung ---------------------------------------------
AUTHORITY-CHECK OBJECT 'F_KKDU'
     ID 'FBTCH' FIELD '03'
     ID 'BEGRU' DUMMY.
IF sy-subrc NE 0.
  MESSAGE e280.
  SET SCREEN 0.
  LEAVE SCREEN.
ENDIF.

LOAD-OF-PROGRAM.
  gp_arcdt = sy-datum - 365.

* CM fields invisible
AT SELECTION-SCREEN OUTPUT.
* Switch check exchanged - SBS
  IF cl_fkk_switch_check=>fica_ehp2( ) IS INITIAL.
    LOOP AT SCREEN.
      CASE screen-group1.
        WHEN 'CM'.
          screen-active = '0'.
        WHEN OTHERS.
      ENDCASE.
      MODIFY SCREEN.
    ENDLOOP.
  ENDIF.

*****************Main Programm******************************************

* Initialization fieldcatalog
INITIALIZATION.
  g_repid = sy-repid.
* Feldkatalog fuer Kopf
  PERFORM fieldcat_init USING gt_fieldcat[].
*Feldkatalog fuer Position
  PERFORM fieldcat_init1 USING gt_fieldcat1[].
*Feldkatalog fuer Mahnkürzung
  PERFORM fieldcat_init2 USING gt_fieldcat2[].
*Speicherung der Varianten auf Kopfebene
  g_save = 'A'.
*Speicherung der Varianten auf Postebene
  g_save1 = 'A'.
*Speicherung der Varianten für Mahnkürzungen
  g_save2 = 'A'.
*Initialisierung auf Kopfebene
  PERFORM variant_init.
*Initialisierung auf Posteneben
  PERFORM variant_init1.

* Get default variant Kopf
  gx_variant = g_variant.
  CALL FUNCTION 'REUSE_ALV_VARIANT_DEFAULT_GET'
    EXPORTING
      i_save     = g_save
    CHANGING
      cs_variant = gx_variant
    EXCEPTIONS
      not_found  = 2.
  IF sy-subrc = 0.
    p_vari = gx_variant-variant.
  ENDIF.

* Get default variant Posten
  gx_variant1 = g_variant1.
  CALL FUNCTION 'REUSE_ALV_VARIANT_DEFAULT_GET'
    EXPORTING
      i_save     = g_save1
    CHANGING
      cs_variant = gx_variant1
    EXCEPTIONS
      not_found  = 2.
  IF sy-subrc = 0.
    p_vari1 = gx_variant1-variant.
  ENDIF.

* 18.07.2000 GOENS: Weitere vers.spez. Funktionalität
  CALL FUNCTION 'FKK_GET_APPLICATION'
    IMPORTING
      e_applk = h_applk
    EXCEPTIONS
      OTHERS  = 0.

  IF h_applk NE 'V'.
    PERFORM variant_init2.
*   Get default variant Mahnkürzungen
    gx_variant2 = g_variant2.
    CALL FUNCTION 'REUSE_ALV_VARIANT_DEFAULT_GET'
      EXPORTING
        i_save     = g_save2
      CHANGING
        cs_variant = gx_variant2
      EXCEPTIONS
        not_found  = 2.
    IF sy-subrc = 0.
      p_vari2 = gx_variant2-variant.
    ENDIF.
  ENDIF.

* Process on value request
AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_vari.
  PERFORM f4_for_variant.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_vari1.
  PERFORM f4_for_variant1.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_vari2.
  PERFORM f4_for_variant2.

*-----------------------------------------------------------------------
AT SELECTION-SCREEN ON max_sel.
*-----------------------------------------------------------------------
  IF max_sel LT 0.
    MESSAGE e126(00).
  ENDIF.

*PAI
AT SELECTION-SCREEN.
  PERFORM pai_of_selection_screen.
  PERFORM pai_of_selection_screen1.


* Data selection
START-OF-SELECTION.
* Keep it short and simple. Drop the following routine
*  PERFORM selection_prep.
  PERFORM select_data.       " Fills the table gt_outtab.
  PERFORM clear_checkbox TABLES gt_outtab.


* Display list
END-OF-SELECTION.

  DESCRIBE TABLE gt_outtab.
  IF sy-tfill = 0.
    MESSAGE s526(>3).
    EXIT.
  ENDIF.
* Set options: Save variants userspecific or general
* A = U & X, U = userspecific, X = general user
  layout-box_fieldname = 'CHECKBOX'.
  PERFORM g_sort.

* new 6.0: exit no. 391
* display additional dunning history fields
* these fields are just temporary and not stored on the database
  IF NOT p_gptxt IS INITIAL.
    CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
      EXPORTING
        i_fbeve       = '0391'
        i_applk       = h_applk
      TABLES
        t_fbstab      = t_fbstab_0391
      EXCEPTIONS
        error_message = 1.

    IF sy-subrc = 0.
      LOOP AT t_fbstab_0391.
        CALL FUNCTION t_fbstab_0391-funcc
          TABLES
            gt_outtab   = gt_outtab            "Note 2317022
            gt_fieldcat = gt_fieldcat.         "Note 2317022
      ENDLOOP.
    ENDIF.
  ENDIF.

* where-used list
  SET EXTENDED CHECK OFF.
  IF 1 = 2.
    CALL FUNCTION 'FKK_SAMPLE_0391'.
  ENDIF.
  SET EXTENDED CHECK ON.

* Called from release report
  IF NOT reldate[] IS INITIAL OR sy-tcode EQ 'FPM3_RELEASE'.
    MOVE 'STATUS_SET_FOR_RELEASE' TO g_status_set.
  ENDIF.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program       = g_repid
      i_callback_user_command  = g_user_command
      i_callback_pf_status_set = g_status_set
      i_save                   = g_save
      is_variant               = g_variant
      is_layout                = layout
      it_fieldcat              = gt_fieldcat[]
      it_sort                  = g_sort[]
    TABLES
      t_outtab                 = gt_outtab.


*-----------------------------------------------------------------------
*    FORMS
*-----------------------------------------------------------------------

*---------------------------------------------------------------------*
*       FORM FIELDCAT_INIT
*---------------------------------------------------------------------*
FORM fieldcat_init  USING rt_fieldcat TYPE slis_t_fieldcat_alv.

* Initialization fieldcatalog (Halbautomatisch)
  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_program_name         = g_repid
      i_internal_tabname     = g_tabname
      i_structure_name       = 'FKKMAKO_PLUS'
      i_client_never_display = 'X'
    CHANGING
      ct_fieldcat            = rt_fieldcat
    EXCEPTIONS
      OTHERS                 = 0.

* " Delete obsolete fields (Data element UNUSED_KK)
  DELETE rt_fieldcat WHERE fieldname = 'MSALH' OR      "Note 2150638
                           fieldname = 'ASALH'.
* " Delete GSBER in cloud case
  IF cl_fica_features=>is_business_area_active( ) = space.
* IF cl_fkk_switch_check=>is_cloud( ) EQ 'X'.
    DELETE rt_fieldcat WHERE fieldname = 'GSBER'.
  ENDIF.

ENDFORM.                               "fieldcat_init

*---------------------------------------------------------------------*
*       FORM SELECT_DATA                                              *
*---------------------------------------------------------------------*
*       Fills global table GT_OUTTAB
*---------------------------------------------------------------------*
FORM select_data.

  DATA counter LIKE sy-index.
  DATA l_count LIKE sy-dbcnt.
  DATA l_answer TYPE c.

  DATA: lt_fkkmako TYPE fkkmako OCCURS 0,
        lt_fkkmaze TYPE fkkmaze OCCURS 0.

* Build range table which specifies whether reversed dunnings are to be
* selected or not
  DATA  rt_storn TYPE RANGE OF xmsto_kk WITH HEADER LINE.
  IF p_storn = 'X'.
    CLEAR rt_storn. REFRESH rt_storn." no restriction, empty range table
  ELSE.
    CLEAR rt_storn.
    rt_storn-sign = 'I'. rt_storn-option = 'EQ'.
    APPEND rt_storn.                 " only reversal indicator initial
  ENDIF.

* Build range table which specifies whether executed dunnings are to be
* selected or not
  DATA  rt_mdrkd TYPE RANGE OF mdrkd_kk WITH HEADER LINE.
  IF p_print IS INITIAL.
    CLEAR rt_mdrkd. REFRESH rt_mdrkd." no restriction, empty range table
  ELSEIF p_print = '1'.
    CLEAR rt_mdrkd.
    rt_mdrkd-sign = 'I'. rt_mdrkd-option = 'EQ'.
    APPEND rt_mdrkd.                 " only print date initial
  ELSEIF p_print = '2'.
    CLEAR rt_mdrkd.
    rt_mdrkd-sign = 'E'. rt_mdrkd-option = 'EQ'.
    APPEND rt_mdrkd.                  " exclude print date initial
  ENDIF.

  IF max_sel IS INITIAL.
*   Selection without upper limit of selected dunning notices
*   First look how many items will be selected
    SELECT COUNT( * ) FROM fkkmako
         UP TO c_limit_plus_1 ROWS
         INTO l_count
         WHERE   gpart IN gpart
         AND     vkont IN vkont
         AND     vtref IN vtref
         AND  vkontgrp IN vkontgrp
         AND  vtrefgrp IN vtrefgrp
         AND     opbuk IN bukrs
         AND     laufd IN laufd
         AND     laufi IN laufi
         AND     mazae IN mazae
         AND     ausdt IN ausdt
         AND     mahnv IN mahnv
         AND     mahns IN mahns
         AND     step  IN step
         AND     strat IN strat
         AND     relea IN relea
         AND   reldate IN reldate
         AND  relgroup IN relgroup
         AND     xmsto IN rt_storn
         AND     mdrkd IN rt_mdrkd
         AND  (  xinfo = ' ' OR            "nur echte Mahngruppen
                 xinfo IS NULL ).
    IF l_count > c_limit_sel_warning AND sy-batch IS INITIAL.
*     Possibility for the user to prevent long selection
      CALL FUNCTION 'POPUP_TO_CONFIRM_STEP'               "#EC FB_OLDED
        EXPORTING
          defaultoption  = 'N'
          textline1      = TEXT-010
          textline2      = TEXT-011
          titel          = TEXT-020
          cancel_display = ' '
        IMPORTING
          answer         = l_answer.
      IF l_answer = 'N'.
*       Go back to the start of the program
        SUBMIT rfkkma02 WITH gpart IN gpart
                        WITH vkont IN vkont
                        WITH vtref IN vtref
                        WITH vkontgrp IN vkontgrp
                        WITH vtrefgrp IN vtrefgrp
                        WITH bukrs IN bukrs
                        WITH laufd IN laufd
                        WITH laufi IN laufi
                        WITH mazae IN mazae
                        WITH ausdt IN ausdt
                        WITH mahnv IN mahnv
                        WITH mahns IN mahns
                        WITH step  IN step
                        WITH strat IN strat
                        WITH relea IN relea
                        WITH reldate IN reldate
                        WITH relgroup IN relgroup
                        WITH p_print = p_print
                        WITH p_storn = p_storn
                        WITH p_vari = p_vari
                        WITH p_vari1 = p_vari1 VIA SELECTION-SCREEN.
      ENDIF.
    ENDIF.
    CALL FUNCTION 'SAPGUI_PROGRESS_INDICATOR'
      EXPORTING
        text = TEXT-005.
    SELECT * FROM  fkkmako INTO TABLE gt_outtab
         WHERE   gpart IN gpart
         AND     vkont IN vkont
         AND     vtref IN vtref
         AND  vkontgrp IN vkontgrp
         AND  vtrefgrp IN vtrefgrp
         AND     opbuk IN bukrs
         AND     laufd IN laufd
         AND     laufi IN laufi
         AND     mazae IN mazae
         AND     ausdt IN ausdt
         AND     mahnv IN mahnv
         AND     mahns IN mahns
         AND     step  IN step
         AND     strat IN strat
         AND     relea IN relea
         AND   reldate IN reldate
         AND  relgroup IN relgroup
         AND     xmsto IN rt_storn
         AND     mdrkd IN rt_mdrkd
         AND  (  xinfo = ' ' OR            "nur echte Mahngruppen
                 xinfo IS NULL ).
  ELSE.
*   Selection with upper limit of selected dunning notices
    CALL FUNCTION 'SAPGUI_PROGRESS_INDICATOR'
      EXPORTING
        text = TEXT-005.
    REFRESH gt_outtab.
    counter = 0.
    SELECT * FROM  fkkmako INTO TABLE gt_outtab
         UP TO max_sel ROWS
         WHERE   gpart IN gpart
         AND     vkont IN vkont
         AND     vtref IN vtref
         AND  vkontgrp IN vkontgrp
         AND  vtrefgrp IN vtrefgrp
         AND     opbuk IN bukrs
         AND     laufd IN laufd
         AND     laufi IN laufi
         AND     mazae IN mazae
         AND     ausdt IN ausdt
         AND     mahnv IN mahnv
         AND     mahns IN mahns
         AND     step  IN step
         AND     strat IN strat
         AND     relea IN relea
         AND   reldate IN reldate
         AND  relgroup IN relgroup
         AND     xmsto IN rt_storn
         AND     mdrkd IN rt_mdrkd
         AND  (  xinfo = ' ' OR            "nur echte Mahngruppen
                 xinfo IS NULL ).
  ENDIF.
* >>> 2216402
  IF NOT xarch IS INITIAL.
    "Read dunning information for the open item from archive.
    CALL FUNCTION 'FKK_GET_ARC_DUNN'
      EXPORTING
        i_arcdt                   = arcdt
      CHANGING
        t_gpart                   = gpart[]
        t_vkont                   = vkont[]
        t_vtref                   = vtref[]
        t_laufi                   = laufi[]
        t_laufd                   = laufd[]
        t_mazae                   = mazae[]
        t_mahnv                   = mahnv[]
        t_mahns                   = mahns[]
        t_opbuk                   = bukrs[]
        t_fkkmako                 = lt_fkkmako[]
        t_fkkmaze                 = gt_fkkmaze[]
      EXCEPTIONS
        no_entry_found            = 1
        no_infostructure_found    = 2
        no_selection_criteria     = 3
        field_missing_in_fieldcat = 4
        as_error                  = 5
        wrong_selection_criteria  = 6
        OTHERS                    = 7.

    IF NOT lt_fkkmako[] IS INITIAL.
* using selection criteria missing in archive index
      IF step[] IS NOT INITIAL.
        DELETE lt_fkkmako WHERE step NOT IN step.
      ENDIF.
      IF strat[] IS NOT INITIAL.
        DELETE lt_fkkmako WHERE strat NOT IN strat.
      ENDIF.
      CASE p_print.
        WHEN '1'.
          DELETE lt_fkkmako WHERE mdrkd IS NOT INITIAL.
        WHEN '2'.
          DELETE lt_fkkmako WHERE mdrkd IS INITIAL.
        WHEN OTHERS.
      ENDCASE.
* adding entries to output table with flag 'X' for archive
      LOOP AT lt_fkkmako ASSIGNING <fs_fkkmako>.
        MOVE-CORRESPONDING <fs_fkkmako> TO gt_outtab.
        gt_outtab-xarch = 'X'.
        APPEND gt_outtab.
      ENDLOOP.
    ENDIF.
  ENDIF.
* <<< 2216402

* Check the user's authorization for each dunning header:
  DATA l_x_lines_dropped TYPE boole-boole.
  CALL FUNCTION 'FKK_DUNNING_HISTORY_AUTH_CHECK'
    EXPORTING
      i_applk           = h_applk
    IMPORTING
      e_x_lines_dropped = l_x_lines_dropped
    TABLES
      ct_fkkmako        = gt_outtab.
* Do not inform the user!
*  IF l_x_lines_dropped = 'X'.
**     Inform user that some lines have been dropped
*    MESSAGE i330(>3). "  with l_diff.
*  ENDIF.

* 6.00 TAPPESER: moved into event 391 (regard param P_GPTXT)
*  FIELD-SYMBOLS <fkkmako_plus> TYPE fkkmako_plus.
** Add business partner description
*  IF l_lines2 < c_limit_sel_warning AND p_gptxt = 'X'.
**   (Not for too many lines)
*    LOOP AT gt_outtab ASSIGNING <fkkmako_plus>.
*      CALL FUNCTION 'FKK_DUNNING_GPART_TEXT'
*        EXPORTING
*          i_fkkmako_plus = <fkkmako_plus>
*        IMPORTING
*          e_txt1gp       = <fkkmako_plus>-txt1gp.
*    ENDLOOP.
*  ENDIF.

ENDFORM.                    "select_data

*---------------------------------------------------------------------*
*       FORM USER_COMMAND                                             *
*---------------------------------------------------------------------*
*       Called dynamically (see constant g_user_command)
*&---------------------------------------------------------------------*
FORM user_command USING r_ucomm       LIKE   sy-ucomm
                        rs_selfield   TYPE   slis_selfield. "#EC CALLED

* First look which and how many lines are marked
  DATA lines_marked TYPE sy-dbcnt.
  DATA line_index TYPE sy-tabix.

* Call custom user command                            ">>Note 2317022
  DATA l_no_standard TYPE xfeld.
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve       = '0389'
      i_applk       = h_applk
    TABLES
      t_fbstab      = t_fbstab_0389
    EXCEPTIONS
      error_message = 1.

  IF sy-subrc = 0.
    LOOP AT t_fbstab_0389.
      CALL FUNCTION t_fbstab_0389-funcc
        EXPORTING
          i_form        = g_user_command
          i_ucomm       = r_ucomm
          i_selfield    = rs_selfield
        IMPORTING
          e_no_standard = l_no_standard
        TABLES
          gt_outtab     = gt_outtab[].
    ENDLOOP.
    IF l_no_standard EQ 'X'.
      RETURN.
    ENDIF.
*   where-used list
    SET EXTENDED CHECK OFF.
    IF 1 = 2.
      CALL FUNCTION 'FKK_SAMPLE_0389'.
    ENDIF.
    SET EXTENDED CHECK ON.
  ENDIF.                                              "<<Note 2317022

* Initialize counter
  CLEAR lines_marked.
  LOOP AT gt_outtab WHERE checkbox = 'X'.
    line_index = sy-tabix.
    lines_marked = lines_marked + 1.
*    IF lines_marked > 1.
*      EXIT.                   " Exit from loop
*    ENDIF.
  ENDLOOP.
  IF lines_marked > 1.
    IF r_ucomm <> 'STORN'   AND
       r_ucomm <> 'RELEASE' AND
       r_ucomm <> 'RELGROUP'.
*     All user-commands except reversal require exactly one marked item
      MESSAGE e381(>3).
*      exit.               " Exit from Form user_command
    ENDIF.
  ELSEIF lines_marked = 1.
    IF rs_selfield-tabindex <> line_index.
*     Position of cursor or doubleclick and marked line do not match
      MESSAGE e315(f4).
    ENDIF.
  ENDIF.

  DATA l_dunning_key TYPE fkkmako_key.
  IF r_ucomm = 'MAHN'.
*   Display dunning activities
    IF rs_selfield-tabindex NE 0.
      READ TABLE gt_outtab INDEX rs_selfield-tabindex.
      CLEAR: i_fkkmakt, i_fkkmakt[].

      MOVE-CORRESPONDING gt_outtab TO l_dunning_key.        "#EC ENHOK
      CALL FUNCTION 'FKK_READ_DUNNING_ACTIVITIES'
        EXPORTING
          i_dunning_key = l_dunning_key
        TABLES
          et_activities = i_fkkmakt.

      IF lines( i_fkkmakt ) GT 0.
*       Call activities screen
        CALL SCREEN 0100
        STARTING AT 06 15
        ENDING AT 110 30.
      ELSE.
        MESSAGE e272 .
      ENDIF.
    ELSEIF rs_selfield-tabindex = '0'.
*     keine gültige Zeile !
      MESSAGE e315(f4).                "Bitte Cursor positionieren
    ENDIF.

**********************Verzeigen in Gpart********************************
* dies kann durch Doppelklicken oder Menue oder Drucktaste erfolgen    *
  ELSEIF r_ucomm = '&IC1' AND
                          rs_selfield-sel_tab_field = 'GT_OUTTAB-GPART'
  OR r_ucomm = 'GPART'.

    IF rs_selfield-tabindex NE 0.
      READ TABLE gt_outtab INDEX rs_selfield-tabindex.
*     Business partner display via function module
      CALL FUNCTION 'FKK_BUPA_DISPLAY'
        EXPORTING
          i_partner        = gt_outtab-gpart
        EXCEPTIONS
          wrong_parameters = 1
          OTHERS           = 2.
      IF sy-subrc <> 0.
        MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                 WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
      ENDIF.
*     Alternatively would be call transaction
*      SET PARAMETER ID 'BPA' FIELD gt_outtab-gpart.
*      CALL TRANSACTION 'FPP3'.
    ELSEIF rs_selfield-tabindex = '0'.
*     Ungültige Zeile !
      MESSAGE e315(f4).
    ENDIF.

**********************Verzeigen in VKont********************************
* dies kann durch Doppelklicken oder Menue oder Drucktaste erfolgen    *
  ELSEIF r_ucomm = '&IC1' AND
                          rs_selfield-sel_tab_field = 'GT_OUTTAB-VKONT'
  OR r_ucomm = 'VKONT'.
    IF rs_selfield-tabindex NE 0.
      READ TABLE gt_outtab INDEX rs_selfield-tabindex.
      IF NOT gt_outtab-vkont IS INITIAL.
        CALL FUNCTION 'FKK_ACCOUNT_CHANGE'
          EXPORTING
            i_vkont       = gt_outtab-vkont
            i_gpart       = gt_outtab-gpart
            i_ch_mode     = '1'
            i_no_other    = 'X'
            i_no_change   = 'X'
          EXCEPTIONS
            error_message = 1.
        IF sy-subrc = 1.
          MESSAGE ID sy-msgid TYPE 'S'      NUMBER sy-msgno
                  WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
        ENDIF.
*       Old version:
*        SET PARAMETER ID 'KTO' FIELD gt_outtab-vkont.
*        CALL TRANSACTION 'CAA3' AND SKIP FIRST SCREEN.
      ELSE.
        MESSAGE e315(f4).   " Bitte Curor positionieren
      ENDIF.
    ELSEIF rs_selfield-tabindex = '0'.
*     Ungültige Zeile!
      MESSAGE e315(f4).   " Bitte Curor positionieren
    ENDIF.

** begin of PSCD_EHP6D
**********************Verzweigen in VTREF********************************
* dies kann nur durch Doppelklicken oder Menu erfolgen                  *
  ELSEIF cl_fkk_switch_check=>fica_ehp6d( ) IS NOT INITIAL AND
         ( r_ucomm = '&IC1' AND rs_selfield-sel_tab_field = 'GT_OUTTAB-VTREF'
           OR r_ucomm  = 'VTREF').
    IF rs_selfield-tabindex NE 0.
      READ TABLE gt_outtab INDEX rs_selfield-tabindex.
      IF NOT gt_outtab-vtref IS INITIAL.

        "call event 1201 -> jump to contract object --- note 2766110 ---
        PERFORM call_event_1201 USING h_applk gt_outtab-vtref gt_outtab-subap.

      ENDIF.
    ENDIF.
** end of PSCD_EHP6D

**********************Verzeigen in Zinsbeleg****************************
* dies kann durch Doppelklicken oder Menue oder Drucktaste erfolgen    *

  ELSEIF r_ucomm = '&IC1' AND
                          rs_selfield-sel_tab_field = 'GT_OUTTAB-MIBEL'
  OR r_ucomm = 'BELE' AND rs_selfield-sel_tab_field = 'GT_OUTTAB-MIBEL'.

    PERFORM beleg_anzeigen USING rs_selfield.

********************Verzeigen in Gebührenbeleg 1************************
**dies kann durch Doppelklicken oder Menue oder Drucktaste erfolgen    *

  ELSEIF r_ucomm = '&IC1' AND
                          rs_selfield-sel_tab_field = 'GT_OUTTAB-MG1BL'
  OR r_ucomm = 'BELE' AND rs_selfield-sel_tab_field = 'GT_OUTTAB-MG1BL'.

    PERFORM beleg_anzeigen USING rs_selfield.

********************Verzeigen in Gebührenbeleg2*************************
*dies kann durch doppelklicken oder menue oder drucktaste erfolgen    *

  ELSEIF r_ucomm = '&IC1' AND
                          rs_selfield-sel_tab_field = 'GT_OUTTAB-MG2BL'
  OR r_ucomm = 'BELE' AND rs_selfield-sel_tab_field = 'GT_OUTTAB-MG2BL'.

    PERFORM beleg_anzeigen USING rs_selfield.

*****************Verzeigen in Gebührenbeleg
*dies kann durch Doppelklicken oder Menue oder Drucktaste erfolgen    *
  ELSEIF r_ucomm = '&IC1' AND
                          rs_selfield-sel_tab_field = 'GT_OUTTAB-MG3BL'
  OR r_ucomm = 'BELE' AND rs_selfield-sel_tab_field = 'GT_OUTTAB-MG3BL'.

    PERFORM beleg_anzeigen USING rs_selfield.


********************Verzeigen in Storno*********************************
**dies kann durch Doppelklicken oder Drucktaste erfolgen    *
  ELSEIF ( r_ucomm = '&IC1' AND
           rs_selfield-sel_tab_field = 'GT_OUTTAB-XMSTO' ) OR
            r_ucomm = 'STORN'.
    IF gt_outtab-xarch = 'X'.
      MESSAGE e689(>1).
    ENDIF.

    IF lines_marked > 0 OR rs_selfield-tabindex <> 0.
      PERFORM storno_setzen1 USING rs_selfield lines_marked.
    ELSE.
      MESSAGE e315(f4).
    ENDIF.

**Abfangen Anforderung Beleg anzeigen, wenn kein Beleg markiert*********
  ELSEIF r_ucomm = 'BELE'.
    CASE rs_selfield-sel_tab_field.
      WHEN  'GT_OUTTAB-MIBEL'.
      WHEN  'GT_OUTTAB-MG1BL'.
      WHEN  'GT_OUTTAB-MG2BL'.
      WHEN  'GT_OUTTAB-MG3BL'.
      WHEN OTHERS.
        MESSAGE s315(f4).
    ENDCASE.

**Abfangen Anforderung Beleg anzeigen, wenn kein Beleg markiert*********
  ELSEIF r_ucomm = 'STORN'.
    CASE rs_selfield-sel_tab_field.
      WHEN  'GT_OUTTAB-XMSTO'.
      WHEN OTHERS.
        MESSAGE s315(f4).
    ENDCASE.

* View archived dunning notices
  ELSEIF r_ucomm = 'ARDI'.
    READ TABLE gt_outtab INDEX rs_selfield-tabindex.
    PERFORM display_archived_dunnings USING gt_outtab.

  ELSEIF r_ucomm = 'TRACE'.
    READ TABLE gt_outtab INDEX rs_selfield-tabindex.

    TYPES: lr_gpart    TYPE RANGE OF gpart_kk,
           lr_vkontgrp TYPE RANGE OF vkgrp_cm_kk,
           lr_vtrefgrp TYPE RANGE OF vtgrp_cm_kk,
           lr_grpfield TYPE RANGE OF grpfield_cm_kk,
           lr_itemgrp  TYPE RANGE OF itemgrp_cm_kk,
           lr_laufd    TYPE RANGE OF laufd_kk,
           lr_laufi    TYPE RANGE OF laufi_kk.
    DATA: lrt_gpart    TYPE lr_gpart    WITH HEADER LINE,
          lrt_vkontgrp TYPE lr_vkontgrp WITH HEADER LINE,
          lrt_vtrefgrp TYPE lr_vtrefgrp WITH HEADER LINE,
          lrt_grpfield TYPE lr_grpfield WITH HEADER LINE,
          lrt_itemgrp  TYPE lr_itemgrp  WITH HEADER LINE,
          lrt_laufd    TYPE lr_laufd    WITH HEADER LINE,
          lrt_laufi    TYPE lr_laufi    WITH HEADER LINE,
          lt_brftrace  TYPE fkkbrftrace_tab.


    MOVE: 'I'  TO lrt_laufd-sign,
          'I'  TO lrt_laufi-sign,
          'I'  TO lrt_gpart-sign,
          'I'  TO lrt_vkontgrp-sign,
          'I'  TO lrt_vtrefgrp-sign,
          'I'  TO lrt_grpfield-sign,
          'I'  TO lrt_itemgrp-sign,
          'EQ' TO lrt_laufd-option,
          'EQ' TO lrt_laufi-option,
          'EQ' TO lrt_gpart-option,
          'EQ' TO lrt_vkontgrp-option,
          'EQ' TO lrt_vtrefgrp-option,
          'EQ' TO lrt_itemgrp-option,
          'EQ' TO lrt_grpfield-option,
          gt_outtab-laufd    TO lrt_laufd-low,
          gt_outtab-laufi    TO lrt_laufi-low,
          gt_outtab-gpart    TO lrt_gpart-low,
          gt_outtab-vkontgrp TO lrt_vkontgrp-low,
          gt_outtab-vtrefgrp TO lrt_vtrefgrp-low,
          gt_outtab-grpfield TO lrt_grpfield-low,
          gt_outtab-itemgrp  TO lrt_itemgrp-low.

    APPEND: lrt_laufd,
            lrt_laufi,
            lrt_gpart,
            lrt_vkontgrp,
            lrt_vtrefgrp,
            lrt_grpfield,
            lrt_itemgrp.

    CALL FUNCTION 'FKKCM_BRFTRACE_GET'
      EXPORTING
        it_laufd    = lrt_laufd[]
        it_laufi    = lrt_laufi[]
        it_gpart    = lrt_gpart[]
        it_vkontgrp = lrt_vkontgrp[]
        it_vtrefgrp = lrt_vtrefgrp[]
        it_grpfield = lrt_grpfield[]
        it_itemgrp  = lrt_itemgrp[]
      IMPORTING
        et_brftrace = lt_brftrace.
    IF lt_brftrace IS INITIAL.
      MESSAGE e048(>w).
    ENDIF.

    SUBMIT rfkkcm_brftrace_display
           WITH trace_db = lt_brftrace
*          WITH laufd    = gt_outtab-laufd
*          WITH laufi    = gt_outtab-laufi
*          WITH gpart    = gt_outtab-gpart
*          WITH vkontgrp = gt_outtab-vkontgrp
*          WITH vtrefgrp = gt_outtab-vtrefgrp
*          WITH grpfield = gt_outtab-grpfield
*          WITH itemgrp  = gt_outtab-itemgrp
          AND RETURN.

*******************Verzweigen in GPName und Adresse*********************
*Feld nur im Spaltenvorrat, wenn Effizienzsteigerung aktiv ist**********
  ELSEIF ( r_ucomm = '&IC1' AND
          rs_selfield-sel_tab_field = 'GT_OUTTAB-TXT1GP' ).
    READ TABLE gt_outtab INDEX rs_selfield-tabindex.
    CALL FUNCTION 'FKK_POPUP_TO_DISPLAY_TEXT'
      EXPORTING
        titel     = TEXT-100
        textline1 = gt_outtab-txt1gp.

**************************Mahnzeilen anzeigen***************************
  ELSEIF r_ucomm = '&IC1' OR r_ucomm = 'ZEIL'.

*    break-point.

    IF rs_selfield-tabindex NE 0.
      READ TABLE gt_outtab INDEX rs_selfield-tabindex.
      IF gt_outtab-xarch IS INITIAL.                        " 2216402
        CALL FUNCTION 'SAPGUI_PROGRESS_INDICATOR'
          EXPORTING
*           percentage = 30
            text = TEXT-005.

* FKKMAZE über Funktionsbaustein StGr 22.10.98
* 18.07.2000 GOENS: Anzeige XINFO-Posten für Insurance
        DATA: i_xinfo LIKE fkkmaze-xinfo.
        IF h_applk = 'V'.
          i_xinfo = 'X'.
        ELSE.
          CLEAR i_xinfo.
        ENDIF.
        CALL FUNCTION 'FKK_DB_FKKMAZE_FORALL_FKKMAKO'
          EXPORTING
            x_laufd    = gt_outtab-laufd
            x_laufi    = gt_outtab-laufi
            x_gpart    = gt_outtab-gpart
            x_vkont    = gt_outtab-vkont
            x_mazae    = gt_outtab-mazae
            x_xinfo    = i_xinfo
          TABLES
            yt_fkkmaze = gt_outtab1
          EXCEPTIONS
            OTHERS     = 0.

        DATA l_objkey TYPE toa_dara-object_id.
        DATA l_sap_object TYPE saeanwdid.
        DATA lt_dfkkcoh  TYPE TABLE OF dfkkcoh WITH HEADER LINE.
        DATA lf_dfkkcohi TYPE dfkkcohi.

        CALL FUNCTION 'FKK_SELECT_DFKKCOH_FOR_FKKMAKO'
          EXPORTING
            i_laufd   = gt_outtab-laufd
            i_laufi   = gt_outtab-laufi
            i_gpart   = gt_outtab-gpart
            i_vkont   = gt_outtab-vkont
            i_mazae   = gt_outtab-mazae
          TABLES
            e_dfkkcoh = lt_dfkkcoh[]
          EXCEPTIONS
            not_found = 1
            OTHERS    = 2.

        IF sy-subrc IS INITIAL.
          READ TABLE lt_dfkkcoh WITH KEY cotyp = '0003'.
          IF sy-subrc IS INITIAL.
            lf_dfkkcohi-cotyp = lt_dfkkcoh-cotyp.
            lf_dfkkcohi-cokey = lt_dfkkcoh-cokey.

            CALL FUNCTION 'FKK_CORR_ARCHIVE_GET_OBJECT_ID'
              EXPORTING
                i_dfkkcohi              = lf_dfkkcohi
              IMPORTING
                e_object_id             = l_objkey
                e_sap_object            = l_sap_object
              EXCEPTIONS
                unknown_business_object = 1
                archiv_id_not_found     = 2
                OTHERS                  = 3.

            IF sy-subrc <> 0.
              CLEAR l_objkey.
            ENDIF.
          ENDIF.

        ELSE.
          l_objkey(8)     = gt_outtab-laufd.
          l_objkey+8(6)   = gt_outtab-laufi.
          l_objkey+14(10) = gt_outtab-gpart.
          l_objkey+24(12) = gt_outtab-vkont.
          l_objkey+36(6)  = gt_outtab-mazae.
        ENDIF.

*     Provide button for generic object link
        IF NOT l_objkey IS INITIAL.
          CALL FUNCTION 'SWU_OBJECT_PUBLISH'
            EXPORTING
              objtype = 'CA_DUNNING'
              objkey  = l_objkey.
        ENDIF.


*     new 6.0: exit no. 392
*     display additional dunning history fields
*     these fields are just temporary and not stored on the database
        CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
          EXPORTING
            i_fbeve       = '0392'
            i_applk       = h_applk
          TABLES
            t_fbstab      = t_fbstab_0392
          EXCEPTIONS
            error_message = 1.

        IF sy-subrc = 0.
          LOOP AT t_fbstab_0392.
            CALL FUNCTION t_fbstab_0392-funcc
              TABLES
                gt_outtab = gt_outtab1.
          ENDLOOP.
        ENDIF.

*     where-used list
        SET EXTENDED CHECK OFF.
        IF 1 = 2.
          CALL FUNCTION 'FKK_SAMPLE_0392'.
        ENDIF.
        SET EXTENDED CHECK ON.

*-- Logic for hiding MIBEL field if it is empty for all dunning items
        lv_mibel_empty = abap_true.
        LOOP AT gt_outtab1 ASSIGNING FIELD-SYMBOL(<ls_outtab1>) WHERE mibel IS NOT INITIAL.
          IF sy-subrc = 0.
            lv_mibel_empty = abap_false.
            EXIT.
          ENDIF.
        ENDLOOP.
        LOOP AT gt_fieldcat1 ASSIGNING FIELD-SYMBOL(<ls_fieldcat1>) WHERE fieldname = 'MIBEL'.
          <ls_fieldcat1>-no_out = lv_mibel_empty.
          <ls_fieldcat1>-tech   = lv_mibel_empty.
        ENDLOOP.

        CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
          EXPORTING
            i_callback_program       = g_repid
            i_callback_user_command  = g_user_command1
            i_callback_pf_status_set = g_status_set1
            i_save                   = g_save1
            is_variant               = g_variant1
            it_fieldcat              = gt_fieldcat1[]
*           it_sort                  = g_sort[]
          TABLES
            t_outtab                 = gt_outtab1.
*     Delete button for generic object link to the present dunning
        IF NOT l_objkey IS INITIAL.
          CALL FUNCTION 'SWU_OBJECT_RESTORE'
            EXPORTING
              objtype = 'CA_DUNNING'
              objkey  = l_objkey.
        ENDIF.
      ELSE.
        REFRESH gt_outtab1[].
        LOOP AT gt_fkkmaze ASSIGNING <fs_fkkmaze>
          WHERE laufd = gt_outtab-laufd AND
                laufi = gt_outtab-laufi AND
                gpart = gt_outtab-gpart AND
                vkont = gt_outtab-vkont AND
                mazae = gt_outtab-mazae.
          APPEND <fs_fkkmaze> TO gt_outtab1.
        ENDLOOP.
        CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
          EXPORTING
            i_callback_program       = g_repid
            i_callback_user_command  = g_user_command1
            i_callback_pf_status_set = g_status_set1
            i_save                   = g_save1
            is_variant               = g_variant1
            it_fieldcat              = gt_fieldcat1[]
*           it_sort                  = g_sort[]
          TABLES
            t_outtab                 = gt_outtab1.
      ENDIF.
    ELSE.
      MESSAGE s315(f4).
    ENDIF.


  ELSEIF r_ucomm = 'REDU'.

    IF rs_selfield-tabindex NE 0.
      READ TABLE gt_outtab INDEX rs_selfield-tabindex.

      CALL FUNCTION 'FKK_DB_FKKMAZE_FORALL_FKKMAKO'
        EXPORTING
          x_laufd        = gt_outtab-laufd
          x_laufi        = gt_outtab-laufi
          x_gpart        = gt_outtab-gpart
          x_vkont        = gt_outtab-vkont
          x_mazae        = gt_outtab-mazae
        TABLES
          yt_fkkmareduct = gt_outtab2
        EXCEPTIONS
          OTHERS         = 0.
*   Read texts
      DATA: l_domvalue TYPE domvalue_l.
      LOOP AT gt_outtab2.
        MOVE gt_outtab2-obj1t TO l_domvalue.
        CALL FUNCTION 'DOMAIN_VALUE_GET'
          EXPORTING
            i_domname  = 'OBJ1T_KK'
            i_domvalue = l_domvalue
          IMPORTING
            e_ddtext   = gt_outtab2-obj1t_txt
          EXCEPTIONS
            OTHERS     = 1.
        IF sy-subrc IS INITIAL.
          MODIFY gt_outtab2 TRANSPORTING obj1t_txt.
        ENDIF.
      ENDLOOP.
      LOOP AT gt_outtab2.
        CALL FUNCTION 'FKK_DUNN_REDUCTION_REASON_TEXT'
          EXPORTING
            i_obj1t       = gt_outtab2-obj1t
            i_reason      = gt_outtab2-reason
          IMPORTING
            e_reason_text = gt_outtab2-reason_txt
          EXCEPTIONS
            not_found     = 1
            OTHERS        = 2.

        IF sy-subrc IS INITIAL.
          MODIFY gt_outtab2 TRANSPORTING reason_txt.
        ENDIF.
      ENDLOOP.

      READ TABLE gt_fieldcat2 WITH KEY fieldname = 'OBJ1R'.
      MOVE TEXT-200 TO gt_fieldcat2-seltext_m.
      MODIFY gt_fieldcat2 INDEX sy-tabix TRANSPORTING seltext_m.
      READ TABLE gt_fieldcat2 WITH KEY fieldname = 'INT_REF'.
      MOVE TEXT-200 TO gt_fieldcat2-seltext_m.
      MODIFY gt_fieldcat2 INDEX sy-tabix TRANSPORTING seltext_m.
      READ TABLE gt_fieldcat2 WITH KEY fieldname = 'EXT_REF'.
      MOVE TEXT-201 TO gt_fieldcat2-seltext_m.
      MODIFY gt_fieldcat2 INDEX sy-tabix TRANSPORTING seltext_m.
      READ TABLE gt_fieldcat2 WITH KEY fieldname = 'REASON'.
      MOVE TEXT-202 TO gt_fieldcat2-seltext_m.
      MODIFY gt_fieldcat2 INDEX sy-tabix TRANSPORTING seltext_m.

      CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
        EXPORTING
          i_callback_program       = g_repid
          i_callback_user_command  = g_user_command2
          i_callback_pf_status_set = g_status_set2
          i_save                   = g_save2
          is_variant               = g_variant2
          it_fieldcat              = gt_fieldcat2[]
        TABLES
          t_outtab                 = gt_outtab2.

    ELSE.
      MESSAGE s315(f4).
    ENDIF.


  ELSEIF r_ucomm = 'RELEASE' OR r_ucomm = 'RELGROUP'.
    PERFORM release_and_set_relgroup USING r_ucomm
                                           rs_selfield
                                           lines_marked.
  ENDIF.

ENDFORM.                    "user_command

*&---------------------------------------------------------------------*
*&      Form  VARIANT_INIT
*&---------------------------------------------------------------------*
FORM variant_init.
  CLEAR g_variant.
  g_variant-report = g_repid.
  g_variant-handle = '0001'.
* g_variant-variant = '1SAP'.

ENDFORM.                               " VARIANT_INIT

**&---------------------------------------------------------------------
*
**&      Form  SELECTION_PREP
**&---------------------------------------------------------------------
*
**       Vorbereitung der Selektion
**----------------------------------------------------------------------
*
*FORM selection_prep.
*
** modify table of GP
*  IF gpart-low IS INITIAL AND gpart-high IS INITIAL.
*
*  ELSE.
*    IF gpart-low CA '*+' OR gpart-high CA '*+'.
*      MESSAGE s106(>2).
*    ENDIF.
*    IF gpart-high IS INITIAL.
*      gpart-high = gpart-low.
*    ELSEIF gpart-high LT gpart-low.                       "#EC PORTABLE
*      SET CURSOR FIELD 'GPART-LOW'.
*      MESSAGE e650(db).
*    ENDIF.
** 14.04.2000: GOENS
**    MODIFY T_GPART FROM GPART INDEX 1.
**    IF SY-SUBRC NE 0.
**      APPEND GPART TO T_GPART.
**    ENDIF.
*  ENDIF.
*
** modify table of accounts
*  IF vkont-low IS INITIAL AND vkont-high IS INITIAL.
*
*  ELSE.
*    IF vkont-low CA '*+' OR vkont-high CA '*+'.
*      MESSAGE s106(>2).
*    ENDIF.
*    IF vkont-high IS INITIAL.
*      vkont-high = vkont-low.
*    ELSEIF vkont-high LT vkont-low.                       "#EC PORTABLE
*      SET CURSOR FIELD 'VKONT-LOW'.
*      MESSAGE e650(db).
*    ENDIF.
*  ENDIF.
*
** modify table of vtref
*  IF vtref-low IS INITIAL AND vtref-high IS INITIAL.
*
*  ELSE.
*    IF vtref-low CA '*+' OR vtref-high CA '*+'.
*      MESSAGE s106(>2).
*    ENDIF.
*    IF vtref-high IS INITIAL.
*      vtref-high = vtref-low.
*    ELSEIF vtref-high LT vtref-low.                       "#EC PORTABLE
*      SET CURSOR FIELD 'VTREF-LOW'.
*      MESSAGE e650(db).
*    ENDIF.
*  ENDIF.
*
** modify table of laufd
*  IF laufd-low IS INITIAL AND laufd-high IS INITIAL.
*
*  ELSE.
*    IF laufd-low CA '*+' OR laufd-high CA '*+'.
*      MESSAGE s106(>2).
*    ENDIF.
*    IF laufd-high IS INITIAL.
*      laufd-high = laufd-low.
*    ELSEIF laufd-high LT laufd-low.
*      SET CURSOR FIELD 'LAUFD-LOW'.
*      MESSAGE e650(db).
*    ENDIF.
*  ENDIF.
*
** modify table of laufd
*  IF laufi-low IS INITIAL AND laufi-high IS INITIAL.
*
*  ELSE.
*    IF laufi-low CA '*+' OR laufi-high CA '*+'.
*      MESSAGE w106(>2).
*    ENDIF.
*    IF laufi-high IS INITIAL.
*      laufi-high = laufi-low.
*    ELSEIF laufi-high LT laufi-low.                       "#EC PORTABLE
*      SET CURSOR FIELD 'LAUFI-LOW'.
*      MESSAGE e650(db).
*    ENDIF.
*  ENDIF.
*
** Modify table of mazae
*  IF mazae-low IS INITIAL AND mazae-high IS INITIAL.
*
*  ELSE.
*    IF mazae-low CA '*+' OR mazae-high CA '*+'.
*      MESSAGE w106(>2).
*    ENDIF.
*    IF mazae-high IS INITIAL.
*      mazae-high = mazae-low.
*    ELSEIF mazae-high LT mazae-low.
*      SET CURSOR FIELD 'MAZAE-LOW'.
*      MESSAGE e650(db).
*    ENDIF.
** 14.04.2000: GOENS
**    MODIFY T_MAZAE FROM MAZAE INDEX 1.
**    IF SY-SUBRC NE 0.
**      APPEND MAZAE TO T_MAZAE.
**    ENDIF.
*  ENDIF.
*
*ENDFORM.                                                    " SELECTION

*&---------------------------------------------------------------------*
*&      Form  status_set
*&---------------------------------------------------------------------*
*       Called dynamically (see constant g_status_set)
*&---------------------------------------------------------------------*
FORM status_set USING rt_extab TYPE slis_t_extab.           "#EC CALLED

  SET TITLEBAR 'TITLE0'.
  IF p_vym10 = space.
    SET PF-STATUS g_status EXCLUDING rt_extab.  " g_status Variable
  ELSE.
    SET PF-STATUS 'STATUSC' EXCLUDING rt_extab. " for insurance
  ENDIF.

ENDFORM.                               " G_USER_STATUS

*&---------------------------------------------------------------------*
*&      Form  status_set1
*&---------------------------------------------------------------------*
*       Called dynamically (see constant g_status_set1)
*&---------------------------------------------------------------------*
FORM status_set1 USING rt_extab1 TYPE slis_t_extab.         "#EC CALLED

  SET TITLEBAR 'TITLE1'.
  SET PF-STATUS g_status1 EXCLUDING rt_extab1.              "g_status1

ENDFORM.                               " G_USER_STATUS

*&--------------------------------------------------------------------*
*&      Form  status_set2
*&--------------------------------------------------------------------*
*       text
*---------------------------------------------------------------------*
*      -->RT_EXTAB1  text
*---------------------------------------------------------------------*
FORM status_set2 USING rt_extab1 TYPE slis_t_extab.         "#EC CALLED

  SET TITLEBAR 'TITLE2'.
  SET PF-STATUS 'STATUS_REDUCTIONS'.

ENDFORM.                               " G_USER_STATUS
*&---------------------------------------------------------------------*
*&      Form  status_set_for_release
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->RT_EXTAB1  text
*----------------------------------------------------------------------*
FORM status_set_for_release USING rt_extab TYPE slis_t_extab.

  SET TITLEBAR 'TITLE_RELEASE'.
  SET PF-STATUS 'STATUS_RELEASE'.

ENDFORM.                    "status_set_for_release
*&---------------------------------------------------------------------*
*&      Form  G_SORT
*&---------------------------------------------------------------------*
FORM g_sort.

*g_sort-spos = '1'.
  g_sort-fieldname = 'WAERS'.
* g_sort-tabname =.
  g_sort-up = 'X'.
* g_sort-down =
  g_sort-subtot = 'X'.
* g_sort-comp =
  APPEND g_sort.
ENDFORM.                                                    "sort

*&---------------------------------------------------------------------*
*&      Form  FIELDCAT_INIT1
*&---------------------------------------------------------------------*
*       Field catalog for dunning lines
*----------------------------------------------------------------------*
FORM fieldcat_init1  USING rt_fieldcat1 TYPE slis_t_fieldcat_alv.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_program_name         = g_repid
      i_internal_tabname     = g_tabname1
      i_structure_name       = 'FKKMAZE_STRUC'
      i_client_never_display = 'X'
    CHANGING
      ct_fieldcat            = rt_fieldcat1
    EXCEPTIONS
      OTHERS                 = 0.

** Optionally mark as key fields (key fields can not be switched off!)
*  LOOP AT rt_fieldcat1 INTO ls_fieldcat1.
*    IF ls_fieldcat1-fieldname = 'LAUFD' OR
*       ls_fieldcat1-fieldname = 'LAUFI' OR
*       ls_fieldcat1-fieldname = 'GPART' OR
*       ls_fieldcat1-fieldname = 'VKONT' OR
*       ls_fieldcat1-fieldname = 'MAZAE'.
*      ls_fieldcat1-key = 'X'.
*      MODIFY rt_fieldcat1 FROM ls_fieldcat1.
*    ENDIF.
*  ENDLOOP.

ENDFORM.                               "fieldcat_init

*&--------------------------------------------------------------------*
*&      Form  fieldcat_init2
*&--------------------------------------------------------------------*
*       text
*---------------------------------------------------------------------*
*      -->RT_FIELDCATtext
*---------------------------------------------------------------------*
FORM fieldcat_init2  USING rt_fieldcat2 TYPE slis_t_fieldcat_alv.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_program_name         = g_repid
      i_internal_tabname     = g_tabname2
      i_structure_name       = 'FKKMAREDUCT_PLUS'
      i_client_never_display = 'X'
    CHANGING
      ct_fieldcat            = rt_fieldcat2
    EXCEPTIONS
      OTHERS                 = 0.
ENDFORM.                    "fieldcat_init2


*&---------------------------------------------------------------------*
*&      Form  VARIANT_INIT1
*&---------------------------------------------------------------------*
FORM variant_init1.
  CLEAR g_variant1.
  g_variant1-report = g_repid.
  g_variant1-handle = '0002'.
* g_variant-variant = '2SAP'.
ENDFORM.                               " VARIANT_INIT1

*&--------------------------------------------------------------------*
*&      Form  variant_init2
*&--------------------------------------------------------------------*
*       text
*---------------------------------------------------------------------*
FORM variant_init2.
  CLEAR g_variant2.
  g_variant2-report = g_repid.
ENDFORM.                               " VARIANT_INIT2

*&---------------------------------------------------------------------*
*&      Form  F4_FOR_VARIANT
*&---------------------------------------------------------------------*
FORM f4_for_variant.
  CALL FUNCTION 'REUSE_ALV_VARIANT_F4'
    EXPORTING
      is_variant = g_variant
      i_save     = g_save
*     it_default_fieldcat =
    IMPORTING
      e_exit     = g_exit
      es_variant = gx_variant
    EXCEPTIONS
      not_found  = 2.
  IF sy-subrc = 2.
    MESSAGE ID sy-msgid TYPE 'S'      NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.
    IF g_exit = space.
      p_vari = gx_variant-variant.
    ENDIF.
  ENDIF.

ENDFORM.                               " F4_FOR_VARIANT

*&---------------------------------------------------------------------*
*&      Form  PAI_OF_SELECTION_SCREEN
*&---------------------------------------------------------------------*
FORM pai_of_selection_screen.

* Clear invalid values for print date selection
  IF p_print <> '1' AND p_print <>'2'.
    CLEAR p_print.
  ENDIF.

  IF NOT p_vari IS INITIAL.
    MOVE g_variant TO gx_variant.
    MOVE p_vari TO gx_variant-variant.
    CALL FUNCTION 'REUSE_ALV_VARIANT_EXISTENCE'
      EXPORTING
        i_save     = g_save
      CHANGING
        cs_variant = gx_variant.
    g_variant = gx_variant.
  ELSE.
    PERFORM variant_init.
  ENDIF.

ENDFORM.                               " PAI_OF_SELECTION_SCREEN

*&---------------------------------------------------------------------*
*&      Form  F4_FOR_VARIANT1
*&---------------------------------------------------------------------*
FORM f4_for_variant1.

  CALL FUNCTION 'REUSE_ALV_VARIANT_F4'
    EXPORTING
      is_variant = g_variant1
      i_save     = g_save1
*     it_default_fieldcat =
    IMPORTING
      e_exit     = g_exit1
      es_variant = gx_variant1
    EXCEPTIONS
      not_found  = 2.
  IF sy-subrc = 2.
    MESSAGE ID sy-msgid TYPE 'S'      NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.
    IF g_exit1 = space.
      p_vari1 = gx_variant1-variant.
    ENDIF.
  ENDIF.

ENDFORM.                               " F4_FOR_VARIANT1

*&--------------------------------------------------------------------*
*&      Form  f4_for_variant2
*&--------------------------------------------------------------------*
*       text
*---------------------------------------------------------------------*
FORM f4_for_variant2.

  CALL FUNCTION 'REUSE_ALV_VARIANT_F4'
    EXPORTING
      is_variant = g_variant2
      i_save     = g_save2
*     it_default_fieldcat =
    IMPORTING
      e_exit     = g_exit2
      es_variant = gx_variant2
    EXCEPTIONS
      not_found  = 2.
  IF sy-subrc = 2.
    MESSAGE ID sy-msgid TYPE 'S'      NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.
    IF g_exit2 = space.
      p_vari2 = gx_variant2-variant.
    ENDIF.
  ENDIF.

ENDFORM.                               " F4_FOR_VARIANT2

*&---------------------------------------------------------------------*
*&      Form  PAI_OF_SELECTION_SCREEN1
*&---------------------------------------------------------------------*
FORM pai_of_selection_screen1.
  IF NOT p_vari1 IS INITIAL.
    MOVE g_variant1 TO gx_variant1.
    MOVE p_vari1 TO gx_variant1-variant.
    CALL FUNCTION 'REUSE_ALV_VARIANT_EXISTENCE'
      EXPORTING
        i_save     = g_save1
      CHANGING
        cs_variant = gx_variant1.
    g_variant1 = gx_variant1.
  ELSE.
    PERFORM variant_init1.
  ENDIF.
ENDFORM.                               " PAI_OF_SELECTION_SCREEN1

*&---------------------------------------------------------------------*
*&      Form  BELEG_ANZEIGEN
*&---------------------------------------------------------------------*
FORM  beleg_anzeigen USING rs_selfield TYPE slis_selfield.

  DATA: l_opbel TYPE fkkko-opbel,
        l_tcode TYPE sy-tcode.


  l_opbel = rs_selfield-value(12).
  IF rs_selfield-tabindex NE 0.
    IF rs_selfield-tabname = g_tabname OR rs_selfield-sel_tab_field = 'GT_OUTTAB1-MIBEL'.
*     Wir kommen von Liste mit der Übersicht über Mahnhöpfe oder Zinsbeleg auf der Mahnzeile:
      READ TABLE gt_outtab INDEX rs_selfield-tabindex.
      IF NOT rs_selfield-value(12) IS INITIAL.
*       Belegnummernfeld ist gefüllt
        CALL FUNCTION 'FKK_FPE0_INIT'.
        CALL FUNCTION 'FKK_FPE0_START_TRANSACTION'
          EXPORTING
            tcode              = 'FPE3'
            opbel              = l_opbel
          EXCEPTIONS
            document_not_found = 1
            OTHERS             = 2.
        IF sy-subrc = 1.
          MESSAGE e036(>4) WITH l_opbel.
        ENDIF.
        IF sy-subrc = 2.
          MESSAGE e172(00) WITH 'FPE3'.
        ENDIF.
      ELSE.
*       Belegnummernfeld nicht gefüllt !
        MESSAGE e315(f4).                "Bitte Cursor positionieren
      ENDIF.
    ELSEIF rs_selfield-tabname = g_tabname1.
*     Wir kommen von Liste mit den gemahnten Posten.
      READ TABLE gt_outtab1 INDEX rs_selfield-tabindex.
      IF NOT gt_outtab1-opbel IS INITIAL.
*       Belegnummernfeld ist gefüllt
        IF gt_outtab1-stakz EQ 'K'.
*         Incoming correspondence
          MOVE 'FPE3S' TO l_tcode.
        ELSE.
          MOVE 'FPE3' TO l_tcode.
        ENDIF.
        CALL FUNCTION 'FKK_FPE0_INIT'.
        CALL FUNCTION 'FKK_FPE0_START_TRANSACTION'
          EXPORTING
            tcode              = l_tcode
            opbel              = gt_outtab1-opbel
            i_opupk            = gt_outtab1-opupk
            i_opupw            = gt_outtab1-opupw
            i_opupz            = gt_outtab1-opupz
            i_calling_tcode = sy-tcode
          EXCEPTIONS
            document_not_found = 1
            OTHERS             = 2.
*       Zweiter Versuch: Nur Belegnummer statt Zeile
        IF sy-subrc = 1.
          CALL FUNCTION 'FKK_FPE0_START_TRANSACTION'
            EXPORTING
              tcode  = l_tcode
              opbel  = gt_outtab1-opbel
            EXCEPTIONS
              OTHERS = 1.
          IF sy-subrc = 1.
*           Beleg wurde nicht gefunden
            MESSAGE e036(>4) WITH gt_outtab1-opbel.
          ENDIF.
        ENDIF.
        IF sy-subrc = 2.
          MESSAGE e172(00) WITH 'FPE3'.
        ENDIF.
      ELSE.
*       Belegnummernfeld nicht gefüllt !
        MESSAGE e315(f4).                "Bitte Cursor positionieren
      ENDIF.
    ENDIF.
*Ungültige Zeile !
  ELSEIF rs_selfield-tabindex = '0'.
    MESSAGE e315(f4).
  ENDIF.

ENDFORM.                               " BELEG_ANZEIGEN

*&---------------------------------------------------------------------*
*&      Form  REVERSAL_REASON
*&---------------------------------------------------------------------*
*  Ask for reversal reason (call FKK_REVERSE_DOC with I_RVRSN)                                             *
*----------------------------------------------------------------------*
FORM  reversal_reason changing p_rvrsn type rvrsn_kk.
  DATA: l_fields   TYPE sval,
        lt_fields  TYPE STANDARD TABLE OF sval,
        l_rcode    TYPE c.

* init
  clear: p_rvrsn.

* don't ask for reversal reasons, if no such reasons are configured (TFK023)
  select count(*) from tfk023.
  check sy-dbcnt > 0.

* currently there is no customizing to decide if this question should be asked
  CLEAR l_fields.
  l_fields-tabname    = 'RFK00'.
  l_fields-fieldname  = 'RVRSN'.
  l_fields-value      = p_rvrsn.
  APPEND l_fields TO lt_fields.
  CALL FUNCTION 'POPUP_GET_VALUES'
    EXPORTING
      popup_title     = text-044
      start_column    = '5'
      start_row       = '5'
    IMPORTING
      returncode      = l_rcode
    TABLES
      fields          = lt_fields
    EXCEPTIONS
      error_in_fields = 1
      OTHERS          = 2.
  IF l_rcode EQ 'A'.
*    LEAVE SCREEN.
  ELSE.
    IF sy-subrc EQ 0.
      LOOP AT lt_fields INTO l_fields.
        IF l_fields-fieldname = 'RVRSN'.
          p_rvrsn = l_fields-value.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  STORNO_SETZEN1
*&---------------------------------------------------------------------*
*  Diese Perform setzt das Kennzeichen 'X' fuer das Feld FKKMAKO-XMSTO *
*  und fuer alle FKKMAZE-XMSTO, die unter dieser Mako hängen.          *
*  Zusätzlich kann das Kennzeichen mit diesem FUBA auch für            *
*  MAKO und MAZE gelöscht werden                                      *
*----------------------------------------------------------------------*
FORM  storno_setzen1 USING rs_selfield TYPE slis_selfield
                           i_lines_marked TYPE sy-dbcnt.

  DATA l_fkkmako TYPE fkkmako.
  DATA: l_t_outtab LIKE fkkmako_plus OCCURS 0 WITH HEADER LINE,
        l_f_xmsto  LIKE fkkmako-xmsto.
  DATA: l_rvrsn  TYPE rvrsn_kk.

  IF rs_selfield-tabindex <> 0 OR i_lines_marked <> 0.
*   Insurance specific message
    IF h_applk = 'V'.
      LOOP AT gt_outtab WHERE checkbox = 'X'   AND
                              xmsto    = ' '   AND
                              step     = space.
        xdisplay = 'X'.
        MESSAGE e253.
      ENDLOOP.
    ENDIF.

*--- Berechtigungspruefung fuer Aendern
    AUTHORITY-CHECK OBJECT 'F_KKDU'
                   ID 'FBTCH' FIELD '32'
                   ID 'BEGRU' DUMMY.
    IF sy-subrc NE 0.
      MESSAGE e273.
      SET SCREEN 0.
      LEAVE SCREEN.
    ENDIF.

    IF 0 = 1.
*       i_lines_marked = 1 OR
*       ( i_lines_marked = 0 AND rs_selfield-tabindex <> 0 ).
*     Normale, alte Version, ein Eintrag stornieren mit Dialog
      READ TABLE gt_outtab INDEX rs_selfield-tabindex.
      IF gt_outtab-xmsto = 'X'.
        MESSAGE e349(>3).
      ENDIF.
*     Transfer into shorter structure
      l_fkkmako = gt_outtab.
      CALL FUNCTION 'FKK_EDIT_DUNNING_HISTORY_HEAD'
        EXPORTING
          i_applk   = h_applk
          i_fkkmako = l_fkkmako
        IMPORTING
          e_xmsto   = gt_outtab-xmsto
        TABLES
          t_fkkmaze = gt_outtab1
        EXCEPTIONS
          OTHERS    = 0.
      MODIFY gt_outtab INDEX rs_selfield-tabindex.

    ELSEIF i_lines_marked >= 1 AND i_lines_marked <= c_reversal_max_num.
*     More than one dunning header chosen to be reversed
*     Get and check FIKEY
*     First check if there is a non-reversed dunning notice
*     selected
      READ TABLE gt_outtab WITH KEY checkbox = 'X' xmsto = ' '.
      IF sy-subrc = 4.
        MESSAGE e349(>3).
      ENDIF.
      DATA answer TYPE c.
*     Ask user if he wants to reverse several dunnings
      CALL FUNCTION 'POPUP_TO_CONFIRM'
        EXPORTING
          titlebar  = text-501
*         DIAGNOSE_OBJECT             = ' '
          text_question               = text-500
*         text_button_1               = 'Yes'(y01)
*         ICON_BUTTON_1               = ' '
*         text_button_2               = 'No'(n01)
*         ICON_BUTTON_2               = ' '
          DEFAULT_BUTTON              = '2'
          display_cancel_button       = ' '
*         USERDEFINED_F1_HELP         = ' '
*         START_COLUMN                = 25
*         START_ROW                   = 6
*         POPUP_TYPE                  =
*        IMPORTING
        IMPORTING
          answer         = answer.
      IF answer <> '1'.
        MESSAGE e205(>3).
      ENDIF.

* ask for reversal reason
      PERFORM REVERSAL_REASON CHANGING L_RVRSN.

*     Abstimmschluessel holen
      DATA l_fikey TYPE fkkko-fikey.
      DATA l_rc TYPE sy-subrc.
      PERFORM get_fikey USING h_applk '02'
                        CHANGING l_fikey.
      PERFORM check_fikey USING l_fikey
                          CHANGING l_rc.
      IF l_rc <> 0.
        MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
      ENDIF.
*     Loop over all headers
*     Copy to save the actual sort
      l_t_outtab[] = gt_outtab[].
*     " Sort for the reversal
      SORT l_t_outtab BY ausdt  DESCENDING
                         mahns  DESCENDING
                         laufd  DESCENDING.
      LOOP AT l_t_outtab WHERE checkbox = 'X' AND xmsto = ' '.
        rs_selfield-tabindex = sy-tabix.
*       Transfer into shorter structure
        l_fkkmako = l_t_outtab.
*       Reverse current entry
        CALL FUNCTION 'FKK_EDIT_DUNNING_HISTORY_HEAD'
          EXPORTING
            i_applk              = h_applk
            i_fkkmako            = l_fkkmako
            i_suppress_dialog    = 'X'
            i_fikey_suppr_dialog = l_fikey
            i_rvrsn              = l_rvrsn
          IMPORTING
            e_xmsto              = l_f_xmsto
          TABLES
            t_fkkmaze            = gt_outtab1.
*       Set new reversal indicator into the table line
        READ TABLE gt_outtab FROM l_t_outtab.
        IF sy-subrc = 0.
          gt_outtab-xmsto = l_f_xmsto.
          MODIFY gt_outtab INDEX sy-tabix TRANSPORTING xmsto.
        ENDIF.

* Ohne die folgende Exceptions sollte das Programm bei jeder
* nicht stornierbaren Mahnung eine Fehlermeldung ausgeben
* aber dennoch die ganze Tabelle abloopen.
**             EXCEPTIONS
**                  error_message        = 1.
**        IF sy-subrc = 0.
        rs_selfield-refresh = 'X'.
        rs_selfield-col_stable = 'X'.
        rs_selfield-row_stable = 'X'.
*       Success message
        DATA l_message_reversed TYPE boole-boole.
        IF NOT gt_outtab-xmsto IS INITIAL.
          IF i_lines_marked EQ 1.
            MESSAGE i267(>3) WITH l_fkkmako-laufd l_fkkmako-laufi
                                  l_fkkmako-gpart l_fkkmako-vkont.
          ELSEIF i_lines_marked > 1 AND l_message_reversed IS INITIAL.
            l_message_reversed = 'X'.
            MESSAGE i300(>3).
          ENDIF.
        ENDIF.
**        ENDIF.
      ENDLOOP.
    ELSEIF i_lines_marked = 0.
      MESSAGE e349(>3).
    ELSE.
*     Too many items marked
      MESSAGE e348(>3).
    ENDIF.
*Nach Änderung muss die Anzeige aktualisiert werden
    rs_selfield-refresh = 'X'.
    rs_selfield-col_stable = 'X'.
    rs_selfield-row_stable = 'X'.

*Ungültige Zeile !
  ELSEIF rs_selfield-tabindex = '0'.
    MESSAGE e315(f4).
  ENDIF.

ENDFORM.                               " storno_setzen1


*&---------------------------------------------------------------------*
*&      Module  STATUS  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE status OUTPUT.
  SET TITLEBAR '100'.
  SET PF-STATUS '0100'.
  READ TABLE i_fkkmakt INDEX 1.
ENDMODULE.                             " STATUS  OUTPUT

*---------------------------------------------------------------------*
*       FORM USER_COMMAND1                                             *
*---------------------------------------------------------------------*
*       Is called dynamically by ALV
*       (See constant g_user_command1)
*---------------------------------------------------------------------*
FORM user_command1 USING r_ucomm       LIKE   sy-ucomm
                         rs_selfield   TYPE   slis_selfield. "#EC CALLED

  DATA l_fkkmaze TYPE fkkmaze.
  DATA l_fkkmako TYPE fkkmako.

* Call custom user command                            ">>Note 2317022
  DATA l_no_standard TYPE xfeld.
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve       = '0389'
      i_applk       = h_applk
    TABLES
      t_fbstab      = t_fbstab_0389
    EXCEPTIONS
      error_message = 1.

  IF sy-subrc = 0.
    LOOP AT t_fbstab_0389.
      CALL FUNCTION t_fbstab_0389-funcc
        EXPORTING
          i_form        = g_user_command1
          i_ucomm       = r_ucomm
          i_selfield    = rs_selfield
        IMPORTING
          e_no_standard = l_no_standard
        TABLES
          gt_outtab1    = gt_outtab1[].
    ENDLOOP.
    IF l_no_standard EQ 'X'.
*     Do not execute standard OK-CODE
      RETURN.
    ENDIF.
*   where-used list
    SET EXTENDED CHECK OFF.
    IF 1 = 2.
      CALL FUNCTION 'FKK_SAMPLE_0389'.
    ENDIF.
    SET EXTENDED CHECK ON.
  ENDIF.                                              "<<Note 2317022

***********************Änderung der Mahnstufe***************************
  IF r_ucomm = '&IC1' AND
                  rs_selfield-sel_tab_field = 'GT_OUTTAB1-MAHNN'
   OR r_ucomm = 'STUF'.

    IF rs_selfield-tabindex NE 0.
      READ TABLE gt_outtab1 INDEX rs_selfield-tabindex.

*Initialisierung fuer Kennzeichen, ob Mahndruck bereits erfolgt
      CLEAR xdisplay.

      IF h_applk = 'V'.
        xdisplay = 'X'.
        MESSAGE s253.
      ENDIF.

*--- Berechtigungsprüfung ---------------------------------------------*
      AUTHORITY-CHECK OBJECT 'F_KKDU'
                     ID 'FBTCH' FIELD '31'
                     ID 'BEGRU' DUMMY.
      IF sy-subrc NE 0.
        MESSAGE e273.
        SET SCREEN 0.
        LEAVE SCREEN.
      ENDIF.
      MOVE-CORRESPONDING gt_outtab1 TO l_fkkmaze.           "#EC ENHOK
      l_fkkmako = gt_outtab.
      CALL FUNCTION 'FKK_EDIT_DUNNING_HISTORY'
        EXPORTING
          i_fkkmako  = l_fkkmako
          i_fkkmaze  = l_fkkmaze
          i_xdisplay = xdisplay
        TABLES
          t_fkkmaze  = gt_outtab1
        EXCEPTIONS
          OTHERS     = 0.

*Nach Änderung muss die Anzeige aktualisiert werden
      rs_selfield-refresh = 'X'.
      rs_selfield-col_stable = 'X'.
      rs_selfield-row_stable = 'X'.

*Ungültige Zeile !
    ELSEIF rs_selfield-tabindex = '0'.
      MESSAGE e315(f4).
    ENDIF.


**********************Verzeigen in Beleg********************************
* dies kann durch Doppelklicken oder Menue oder Drucktaste erfolgen    *

  ELSEIF r_ucomm = '&IC1' AND ( rs_selfield-sel_tab_field = 'GT_OUTTAB1-OPBEL'
                                OR rs_selfield-sel_tab_field = 'GT_OUTTAB1-MIBEL' )
  OR r_ucomm = 'BELE' AND
                  rs_selfield-tabname = g_tabname1.

    PERFORM beleg_anzeigen USING rs_selfield.


*************************Mahnläufe anzeigen*****************************

  ELSEIF r_ucomm = 'MAHL'.
    IF rs_selfield-tabindex NE 0.
      READ TABLE gt_outtab1 INDEX rs_selfield-tabindex.
*Übergabe der Zeile an i_fkkop
      i_fkkop-vtref = gt_outtab-vtref.
      MOVE-CORRESPONDING gt_outtab1 TO i_fkkop.
*     Show dialog
      CALL FUNCTION 'FKK_GET_DUN_DATA_FOR_REFERENCE'
        EXPORTING
          i_fkkop        = i_fkkop
          i_xdialog      = 'X'
          i_xfetch_first = 'X'
        EXCEPTIONS
          OTHERS         = 0.
*Ungültige Zeile !
    ELSEIF rs_selfield-tabindex = '0'.
      MESSAGE e315(f4).
    ENDIF.

**********************Verzeigen in Gpart********************************
* dies kann durch Doppelklicken oder Menue oder Drucktaste erfolgen    *

  ELSEIF r_ucomm = '&IC1' AND
                          rs_selfield-sel_tab_field = 'GT_OUTTAB1-GPART'
  OR r_ucomm = 'GPART'.

    IF rs_selfield-tabindex NE 0.
      READ TABLE gt_outtab1 INDEX rs_selfield-tabindex.

      SET PARAMETER ID 'BPA' FIELD gt_outtab1-gpart.
      CALL TRANSACTION 'FPP3'.
*Ungültige Zeile !
    ELSEIF rs_selfield-tabindex = '0'.
      MESSAGE e315(f4).

    ENDIF.

**********************Verzeigen in VKont********************************
* dies kann durch Doppelklicken oder Menue oder Drucktaste erfolgen    *

  ELSEIF r_ucomm = '&IC1' AND
                          rs_selfield-sel_tab_field = 'GT_OUTTAB1-VKONT'
  OR r_ucomm = 'VKONT'.

    IF rs_selfield-tabindex NE 0.
      READ TABLE gt_outtab1 INDEX rs_selfield-tabindex.
      CALL FUNCTION 'FKK_ACCOUNT_CHANGE'
        EXPORTING
          i_vkont       = gt_outtab1-vkont
          i_gpart       = gt_outtab1-gpart
          i_ch_mode     = '1'
          i_no_other    = 'X'
          i_no_change   = 'X'
        EXCEPTIONS
          error_message = 1.
      IF sy-subrc = 1.
        MESSAGE ID sy-msgid TYPE 'S'      NUMBER sy-msgno
                WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
      ENDIF.
*       Old version:
*        SET PARAMETER ID 'KTO' FIELD gt_outtab1-vkont.
*        CALL TRANSACTION 'CAA3' AND SKIP FIRST SCREEN.
    ELSEIF rs_selfield-tabindex = '0'.
*     Ungültige Zeile !
      MESSAGE e315(f4).
    ENDIF.

** begin of PSCD_EHP6D
**********************Verzweigen in VTREF********************************
* dies kann nur durch Doppelklicken oder Menu erfolgen                            *
  ELSEIF cl_fkk_switch_check=>fica_ehp6d( ) IS NOT INITIAL AND
         ( r_ucomm = '&IC1' AND rs_selfield-sel_tab_field = 'GT_OUTTAB1-VTREF'
           OR r_ucomm = 'VTREF').

    IF rs_selfield-tabindex NE 0.
      READ TABLE gt_outtab1 INDEX rs_selfield-tabindex.
      IF NOT gt_outtab1-vtref IS INITIAL.

        "call event 1201 -> jump to contract object --- note 2766110 ---
        PERFORM call_event_1201 USING h_applk gt_outtab1-vtref gt_outtab1-subap.

      ENDIF.
    ENDIF.
** end of PSCD_EHP6D

  ENDIF.

ENDFORM.              " FORM user_command1

*&---------------------------------------------------------------------*
*&      Module  EXIT_0100  INPUT
*&---------------------------------------------------------------------*
MODULE exit_0100 INPUT.

  IF sy-ucomm = 'VSEL' OR sy-ucomm = 'VABR'.
*   Abbrechen oder Enter => Popup verlassen
    SET SCREEN 0. LEAVE SCREEN.
  ELSE.
*   Tablecontrol wurde gescrollt oder sonst was => bleibe auf Popup
    SET SCREEN 0100. LEAVE SCREEN.
  ENDIF.

ENDMODULE.                             " EXIT_0100  INPUT

*&---------------------------------------------------------------------*
*&      Form  display_archived_dunnings
*&---------------------------------------------------------------------*
FORM display_archived_dunnings USING    p_fkkmako LIKE fkkmako_plus.

  DATA: lt_dfkkcoh  LIKE dfkkcoh OCCURS 0 WITH HEADER LINE.
  DATA  l_dfkkcohi LIKE dfkkcohi.
  CALL FUNCTION 'FKK_SELECT_DFKKCOH_FOR_FKKMAKO'
    EXPORTING
      i_laufd   = p_fkkmako-laufd
      i_laufi   = p_fkkmako-laufi
      i_gpart   = p_fkkmako-gpart
      i_vkont   = p_fkkmako-vkont
      i_mazae   = p_fkkmako-mazae
      i_cokey   = p_fkkmako-cokey
    TABLES
      e_dfkkcoh = lt_dfkkcoh
    EXCEPTIONS
      not_found = 1
      OTHERS    = 2.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.
*   "/ Only the first entry of correspondence hearer is read
*   "/ Otherwise the archiv is displayed more times note 1115811
    READ TABLE lt_dfkkcoh INDEX 1.
    CHECK sy-subrc = 0.
    l_dfkkcohi-cotyp = lt_dfkkcoh-cotyp.
    l_dfkkcohi-cokey = lt_dfkkcoh-cokey.
    CALL FUNCTION 'FKK_CORR_ARCHIVE_DISPLAY'
      EXPORTING
        i_dfkkcohi       = l_dfkkcohi
        i_set_exceptions = 'X'.
  ENDIF.

ENDFORM.                    " display_archived_dunnings

*&---------------------------------------------------------------------*
*&      Form  GET_FIKEY
*&---------------------------------------------------------------------*
*    Dies ist eine Kopie aus Funktionsgruppe FKMA
FORM get_fikey USING i_applk LIKE fkkop-applk
                     herkf LIKE fkkko-herkf
               CHANGING c_fikey LIKE fkkko-fikey.

*-declaration
  DATA: t_fbstab LIKE tfkfbc  OCCURS 1  WITH HEADER LINE.

*-get function
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve  = '1113'
      i_applk  = i_applk
    TABLES
      t_fbstab = t_fbstab.
  SET EXTENDED CHECK OFF.
  IF 1 = 2. CALL FUNCTION 'FKK_SAMPLE_1113'.  ENDIF.
  SET EXTENDED CHECK ON.

*-execute function
  LOOP AT t_fbstab.
    CALL FUNCTION t_fbstab-funcc
      EXPORTING
        i_herkf       = herkf
      IMPORTING
        e_fikey       = c_fikey
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc NE 0.
      MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno  WITH
        sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.
  ENDLOOP.

ENDFORM.                    "get_fikey

*&---------------------------------------------------------------------*
*&      Form  CHECK_FIKEY
*       Dies ist im wesentlichen eine Kopie aus Funktionsgruppe FKMA
*&---------------------------------------------------------------------*
FORM check_fikey USING    i_fikey LIKE fkkko-fikey
                 CHANGING c_subrc LIKE sy-subrc.

  CALL FUNCTION 'FKK_FIKEY_CHECK'
    EXPORTING
      i_fikey           = i_fikey
      i_open_on_request = 'X'
    EXCEPTIONS
      error_message     = 1.
  IF sy-subrc = 0.
    c_subrc = sy-subrc.
    EXIT.                " Exit from Form
  ENDIF.

  IF sy-subrc = 1 AND sy-msgno = 38.
    CALL FUNCTION 'FKK_FIKEY_OPEN'
      EXPORTING
        i_fikey       = i_fikey
      EXCEPTIONS
        error_message = 1.
    c_subrc = sy-subrc.
    EXIT.
  ELSE.
    c_subrc = sy-subrc.
  ENDIF.

ENDFORM.                    "check_fikey


*&---------------------------------------------------------------------*
*&      Form  CLEAR_CHECKBOX
*&---------------------------------------------------------------------*
*       Table FKKMAKO contains the field CHECKBOX on the database
*       but this field should not contain any information.
*       It is used only to be able to checkmark dunning headers in
*       the dunning history transaction.
*&---------------------------------------------------------------------*
FORM clear_checkbox TABLES p_table STRUCTURE fkkmako.

  LOOP AT p_table WHERE checkbox <> space.
    CLEAR p_table-checkbox.
    MODIFY p_table.
  ENDLOOP.

ENDFORM.          " Form CLEAR_CHECKBOX

* DECLARATION OF TABLECONTROL 'TABCONT_MAKT' ITSELF
CONTROLS: tabcont_makt TYPE TABLEVIEW USING SCREEN 0100.
*&---------------------------------------------------------------------*
*&      Module  set_header  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE set_header OUTPUT.

  READ TABLE i_fkkmakt INDEX 1.
  MOVE-CORRESPONDING i_fkkmakt TO fkkmako.
  DESCRIBE TABLE i_fkkmakt LINES tabcont_makt-lines.

ENDMODULE.                 " set_header  OUTPUT

*&--------------------------------------------------------------------*
*&      Form  user_command2
*&--------------------------------------------------------------------*
*       text
*---------------------------------------------------------------------*
*      -->R_UCOMM    text
*      -->RS_SELFIELDtext
*---------------------------------------------------------------------*
FORM user_command2 USING r_ucomm       LIKE   sy-ucomm
                         rs_selfield   TYPE   slis_selfield. "#EC CALLED


  IF r_ucomm EQ '&IC1' OR r_ucomm EQ 'DISP'.
    READ TABLE gt_outtab2 INDEX rs_selfield-tabindex.
    IF sy-subrc IS INITIAL.

      CASE gt_outtab2-obj1t.
        WHEN 'DC'.
          CALL FUNCTION 'FKK_DISPUTE_DISPLAY'
            EXPORTING
              i_case_guid = gt_outtab2-obj1r.

        WHEN OTHERS.
      ENDCASE.

    ELSE.
      MESSAGE e315(f4).
    ENDIF.
  ENDIF.

ENDFORM.                    "user_command2

** begin of PSCD_EHP6D
*&---------------------------------------------------------------------*
*&      Form  call_event_1201
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PV_APPLK   text
*      -->PV_VTREF   text
*----------------------------------------------------------------------*
FORM call_event_1201 USING pv_applk TYPE applk_kk
                           pv_vtref TYPE vtref_kk
                           pv_subap TYPE subap_kk.

*-declaration
  DATA: t_fbstab LIKE tfkfbc  OCCURS 1  WITH HEADER LINE.

*-get function
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve  = '1201'
      i_applk  = pv_applk
    TABLES
      t_fbstab = t_fbstab.

*-execute function
  LOOP AT t_fbstab.
    CALL FUNCTION t_fbstab-funcc
      EXPORTING
        i_vtref       = pv_vtref
        i_subap       = pv_subap " note 2766110
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc NE 0.
      MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno  WITH
        sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.
  ENDLOOP.

  SET EXTENDED CHECK OFF.
  IF 1 = 2. CALL FUNCTION 'FKK_SAMPLE_1201'.  ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                    "call_event_1201
** end of PSCD_EHP6D

INCLUDE rfkkma02_release_and_set_ref01.
INCLUDE rfkkma02_user_command_0200i01.
