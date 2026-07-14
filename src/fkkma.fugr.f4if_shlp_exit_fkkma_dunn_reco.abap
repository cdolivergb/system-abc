FUNCTION f4if_shlp_exit_fkkma_dunn_reco.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  TABLES
*"      SHLP_TAB TYPE  SHLP_DESCR_TAB_T
*"      RECORD_TAB STRUCTURE  SEAHLPRES
*"  CHANGING
*"     VALUE(SHLP) TYPE  SHLP_DESCR_T
*"     VALUE(CALLCONTROL) LIKE  DDSHF4CTRL STRUCTURE  DDSHF4CTRL
*"----------------------------------------------------------------------

* Set maximum
  callcontrol-maxrecords = gc_shlp_maxrecords.

* EXIT immediately, if you do not want to handle this step
  IF callcontrol-step <> 'SELONE'  AND
     callcontrol-step <> 'SELECT'  AND
     callcontrol-step <> 'PRESEL'  AND
     callcontrol-step <> 'PRESEL1' AND
                                       " AND SO ON
     callcontrol-step <> 'DISP'.
    EXIT.
  ENDIF.

*"----------------------------------------------------------------------
* STEP PRESEL1  (Fill additional column for AUSFVM)
*"----------------------------------------------------------------------
  IF callcontrol-step = 'PRESEL1'.

    DATA: wa_dfies     TYPE dfies,
          wa_fieldprop TYPE ddshfprop,
          t_tfk090a    TYPE TABLE OF tfk090a WITH HEADER LINE,
          l_aktyp      TYPE aktyp_kk.


    CALL FUNCTION 'FKK_AKTIV_GET_ALLOWD_FOR_TCODE'
      EXPORTING
        i_tcode   = sy-tcode
      TABLES
        t_tfk090a = t_tfk090a
      EXCEPTIONS
        OTHERS    = 1.
    READ TABLE t_tfk090a INDEX 1.
    MOVE t_tfk090a-aktyp TO l_aktyp.

    IF  sy-tcode EQ 'FPDM01' OR
      ( sy-tcode EQ 'SE38' AND sy-cprog EQ 'RFKKDM01' ).
      MOVE g_aktyp_dun_activity_fica TO l_aktyp.
    ENDIF.

*   Add execution variant columns for FI-CA dunning proposal (MAHN)
    CHECK l_aktyp EQ g_aktyp_dun_activity_fica OR
          l_aktyp EQ 'MAST'                    OR
          l_aktyp EQ 'MAEB'.

*   Add fields to SHLP tables
    CALL FUNCTION 'DDIF_FIELDINFO_GET'
      EXPORTING
        tabname    = 'FKKMA_DYNP_1260'
        langu      = sy-langu
        lfieldname = 'AUSFV'
      IMPORTING
        dfies_wa   = wa_dfies
      EXCEPTIONS
        OTHERS     = 1.

    CHECK sy-subrc IS INITIAL.
    MOVE '72' TO wa_dfies-offset.
    APPEND wa_dfies TO shlp-fielddescr.

    MOVE: 'AUSFV'  TO wa_fieldprop-fieldname,
          'X'      TO wa_fieldprop-shlpoutput,
          '00'     TO wa_fieldprop-shlpselpos,
          '05'     TO wa_fieldprop-shlplispos.
    APPEND wa_fieldprop TO shlp-fieldprop.

    CALL FUNCTION 'DDIF_FIELDINFO_GET'
      EXPORTING
        tabname    = 'FKKMA_DYNP_1260'
        langu      = sy-langu
        lfieldname = 'AUSFVTEXT'
      IMPORTING
        dfies_wa   = wa_dfies
      EXCEPTIONS
        OTHERS     = 1.

    CHECK sy-subrc IS INITIAL.
    MOVE '74' TO wa_dfies-offset.
    APPEND wa_dfies TO shlp-fielddescr.

    MOVE: 'AUSFVTEXT' TO wa_fieldprop-fieldname,
          'X'      TO wa_fieldprop-shlpoutput,
          '00'     TO wa_fieldprop-shlpselpos,
          '06'     TO wa_fieldprop-shlplispos.
    APPEND wa_fieldprop TO shlp-fieldprop.


    EXIT.
  ENDIF.
*"----------------------------------------------------------------------
* STEP SELONE  (Select one of the elementary searchhelps)
*"----------------------------------------------------------------------
* This step is only called for collective searchhelps. It may be used
* to reduce the amount of elementary searchhelps given in SHLP_TAB.
* The compound searchhelp is given in SHLP.
* If you do not change CALLCONTROL-STEP, the next step is the
* dialog, to select one of the elementary searchhelps.
* If you want to skip this dialog, you have to return the selected
* elementary searchhelp in SHLP and to change CALLCONTROL-STEP to
* either to 'PRESEL' or to 'SELECT'.
  IF callcontrol-step = 'SELONE'.
*   PERFORM SELONE .........
    EXIT.
  ENDIF.

*"----------------------------------------------------------------------
* STEP PRESEL  (Enter selection conditions)
*"----------------------------------------------------------------------
* This step allows you, to influence the selection conditions either
* before they are displayed or in order to skip the dialog completely.
* If you want to skip the dialog, you should change CALLCONTROL-STEP
* to 'SELECT'.
* Normaly only SHLP-SELOPT should be changed in this step.
  IF callcontrol-step = 'PRESEL'.
    callcontrol-step = 'SELECT'.
    MESSAGE i174(>6).
*   PERFORM PRESEL ..........
    EXIT.
  ENDIF.
*"----------------------------------------------------------------------
* STEP SELECT    (Select values)
*"----------------------------------------------------------------------
* This step may be used to overtake the data selection completely.
* To skip the standard seletion, you should return 'DISP' as following
* step in CALLCONTROL-STEP.
* Normally RECORD_TAB should be filled after this step
  IF callcontrol-step = 'SELECT'.
*   PERFORM STEP_SELECT TABLES RECORD_TAB USING SHLP CHANGING RC.
*   IF RC = 0.
*     CALLCONTROL-STEP = 'DISP'.
*   ELSE.
*     CALLCONTROL-STEP = 'EXIT'.
*   ENDIF.
    EXIT. "Don't process STEP DISP additionally in this call.
  ENDIF.
*"----------------------------------------------------------------------
* STEP DISP     (Display values)
*"----------------------------------------------------------------------
* This step is called, before the selected data is displayed.
* You can e.g. modify or reduce the data in RECORD_TAB
* according to the users authority.
* If you want to get the standard display dialog afterwards, you
* should not change CALLCONTROL-STEP.
* If you want to overtake the dialog on you own, you must return
* the following values in CALLCONTROL-STEP:
* - "RETURN" if one line was selected. The selected line must be
*   the only record left in RECORD_TAB. The corresponding fields of
*   this line are entered into the screen.
* - "EXIT" if the values request should be aborted
* - "PRESEL" if you want to return to the selection dialog
  IF callcontrol-step = 'DISP'.
*   PERFORM AUTHORITY_CHECK TABLES RECORD_TAB USING SHLP.
    PERFORM f4if_complete_fkkcoccv TABLES   shlp_tab record_tab
                                   CHANGING shlp callcontrol.
    EXIT.
  ENDIF.
ENDFUNCTION.
*&---------------------------------------------------------------------*
*&      Form  F4IF_COMPLETE_FKKCOCCV
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_SHLP_TAB  text                                             *
*      -->P_RECORD_TAB  text                                           *
*      <--P_SHLP  text                                                 *
*      <--P_CALLCONTROL  text                                          *
*----------------------------------------------------------------------*
FORM f4if_complete_fkkcoccv TABLES   t_shlp   TYPE  shlp_descr_tab_t
                                     t_record STRUCTURE seahlpres
                            CHANGING e_shlp   TYPE shlp_descr_t
                                     e_cntrl  LIKE ddshf4ctrl.


* declaration
*  data:  h_interface  like ddshiface,
  DATA: h_fkkcoccv   LIKE fkkcoccv.
  DATA: t_tfk090a LIKE tfk090a OCCURS 0 WITH HEADER LINE.
  DATA: h_txt60 LIKE fkkcocc-statu.
  DATA: h_interface LIKE ddshiface.
  DATA: h_fielddescr LIKE dfies.
  DATA: h_fieldprop LIKE ddshfprop.
  DATA: h_like_string(10) TYPE c.

* declaration of source table
  DATA: BEGIN OF run_source,
*          txt60 LIKE fkkcocc-statu,
          txt50 TYPE txt50,
          aktyp LIKE fkkcoccv-aktyp,
          laufd LIKE fkkcoccv-laufd,
          laufi LIKE fkkcoccv-laufi,
          ausfv TYPE tfk048c-ausfv,
          ausfvtext TYPE txt50,
        END OF run_source,
        t_source LIKE run_source OCCURS 10 WITH HEADER LINE.
  DATA: BEGIN OF hlp_str,
          mandt LIKE fkkcoccv-mandt,
          aktyp LIKE fkkcoccv-aktyp,
          laufd LIKE fkkcoccv-laufd,
          laufi LIKE fkkcoccv-laufi,
        END OF hlp_str.
  DATA: h_tcode      TYPE sytcode,
        h_laufd      TYPE sy-datlo,
        h_aktyp_orig TYPE aktyp_kk.

  h_tcode = sy-tcode.
* for report RFKK_MA_SCHEDULER
  IF ( sy-tcode = 'SE38' AND sy-cprog = 'RFKK_MA_SCHEDULER' ) OR
       sy-tcode = 'FPDM01' OR
     ( sy-tcode EQ 'SE38' AND sy-cprog EQ 'RFKKDM01' ).
    h_tcode = 'FPVB'.
  ENDIF.

*-- TR: ER9K624499 for Fiori app, tcode is empty
  if h_tcode is initial.
   IMPORT tcode TO h_tcode FROM MEMORY ID 'FKK_MA_TCODE'.
  endif.
*-- TR: ER9K624499

* get activity_customizing
  CALL FUNCTION 'FKK_AKTIV_GET_ALLOWD_FOR_TCODE'
    EXPORTING
      i_tcode   = h_tcode
    TABLES
      t_tfk090a = t_tfk090a
    EXCEPTIONS
      OTHERS    = 1.
  READ TABLE t_tfk090a INDEX 1.

* Set activity for dunning recommendation
  CASE t_tfk090a-aktyp.

    WHEN g_aktyp_dun_activity_fica or 'MAST' or 'MAEB'.
      MOVE g_aktyp_dun_proposal_fica TO h_aktyp_orig.

    WHEN 'VMAK'.
      MOVE 'VMAH' TO h_aktyp_orig.

    WHEN 'V026'.
*   Maklermahnstatus
      MOVE 'VMAK' TO h_aktyp_orig.

    WHEN OTHERS.
      EXIT.

  ENDCASE.

*<< correction: make filter laufd/laufd available
  DATA:
    interf         TYPE ddshiface,
    laufd          TYPE laufd_kk,
    laufi          TYPE laufi_kk,
    laufd1         TYPE laufd_kk,
    laufi1         TYPE laufi_kk,
    h_like_str(10) TYPE c,
    ls_shlp        TYPE SHLP_DESCR,
    interface      TYPE ddshifaces,
    selopt         TYPE ddshselopt.

* assume that t_shlp contains only one record
  READ TABLE t_shlp INDEX 1 INTO ls_shlp.
  interface = ls_shlp-interface.
  IF NOT ls_shlp-selopt IS INITIAL.  " from a selection dialog
    LOOP AT interface INTO interf
       WHERE shlpfield = 'LAUFD' OR shlpfield = 'LAUFI'.
      interf-value = '?'.
      MODIFY interface FROM interf INDEX sy-tabix.
    ENDLOOP.
    LOOP AT ls_shlp-selopt INTO selopt
        WHERE sign = 'I' AND ( option = 'EQ' OR option = 'CP' ).
      READ TABLE interface INTO interf
        WITH KEY shlpfield = selopt-shlpfield.
      IF sy-subrc = 0.
        interf-value = selopt-low.
        IF interf-shlpfield = 'LAUFD'.
          laufd = selopt-low.
          CALL FUNCTION 'CONVERT_DATE_TO_EXTERNAL'
            EXPORTING
              date_internal            = laufd
            IMPORTING
              date_external            = interf-value
            EXCEPTIONS
              date_internal_is_invalid = 1
              OTHERS                   = 2.
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.
        ENDIF.
        MODIFY interface FROM interf INDEX sy-tabix.
      ENDIF.
    ENDLOOP.
  ENDIF.
  LOOP AT interface INTO interf.
    IF interf-shlpfield = 'LAUFD' AND
       interf-value <> '?'.
      h_like_str = interf-value.
    ENDIF.
    IF interf-shlpfield = 'LAUFI' AND
       interf-value <> '?'.
      laufi = interf-value.
    ENDIF.
  ENDLOOP.
  IF NOT h_like_str IS INITIAL AND NOT laufi IS INITIAL.
    IF laufi NA '*?'.
      CLEAR: laufi, h_like_string.
    ENDIF.
  ENDIF.
  IF NOT h_like_str IS INITIAL.
    CALL FUNCTION 'CONVERT_DATE_TO_INTERNAL'
      EXPORTING
        date_external            = h_like_str
      IMPORTING
        date_internal            = laufd
      EXCEPTIONS
        date_external_is_invalid = 1
        OTHERS                   = 2.
    IF sy-subrc <> 0.
      CLEAR: laufd, laufi.
    ENDIF.
    CLEAR h_like_str.
  ENDIF.
*>>

* fill t_record with relevant data sets from rfdt

* ensure empty t_record
  CLEAR t_record.
  REFRESH t_record.

* Select relevant entries from rfdt
  CONCATENATE h_aktyp_orig '%' INTO h_like_string.
  SELECT * FROM rfdt
         WHERE relid = gc_rfdt_relid
         AND   srtfd LIKE h_like_string.
    CONCATENATE rfdt-mandt rfdt-srtfd INTO t_record-string.
    APPEND t_record.
  ENDSELECT.

* Sort entries descending
  SORT t_record DESCENDING.

* fill source table found runs
  LOOP AT t_record.
    CLEAR t_source.
    CLEAR hlp_str.
    hlp_str = t_record.
    IF t_tfk090a-aktyp EQ 'MAEB'.
      h_laufd = sy-datlo - 365.
      IF hlp_str-laufd < h_laufd.
        CONTINUE.
      ENDIF.
    ENDIF.
*<< correction
    laufd1 = t_record+7(8).
    laufi1 = t_record+15(6).
    IF laufd1 IS INITIAL OR laufi1 IS INITIAL.
        CONTINUE.
    ENDIF.
    IF NOT laufd IS INITIAL.
      IF laufd <> laufd1.
        CONTINUE.
      ENDIF.
    ENDIF.
    IF NOT laufi IS INITIAL.
      IF laufi1 NP laufi.
        CONTINUE.
      ENDIF.
    ENDIF.
*>>
    MOVE-CORRESPONDING hlp_str TO t_source.
    APPEND t_source.
  ENDLOOP.


* complete source tab with status value
  LOOP AT t_source.

    CALL FUNCTION 'FKK_AKTIV2_RUN_STATUS_TEXT_LIN'
      EXPORTING
        i_aktyp  = t_source-aktyp
        i_laufd  = t_source-laufd
        i_laufi  = t_source-laufi
      IMPORTING
        e_status = h_txt60
      EXCEPTIONS
        OTHERS   = 1.

    t_source-txt50 = h_txt60(50).

*   Execution variant for dunning proposal
    IF h_aktyp_orig EQ 'MAHN'.
      CALL FUNCTION 'FKK_MAHN_READ_EXECUTION_VAR'
        EXPORTING
          i_aktyp     = t_source-aktyp
          i_laufd     = t_source-laufd
          i_laufi     = t_source-laufi
        IMPORTING
          e_ausfv     = t_source-ausfv
          e_ausfvtext = t_source-ausfvtext.
    ENDIF.

    MODIFY t_source.
  ENDLOOP.

  CALL FUNCTION 'F4UT_RESULTS_MAP'
    TABLES
      shlp_tab    = t_shlp
      record_tab  = t_record
      source_tab  = t_source
    CHANGING
      shlp        = e_shlp
      callcontrol = e_cntrl
    EXCEPTIONS
      OTHERS      = 1.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

* fill result table
  e_cntrl-sortoff = 'X'.
** Set values correct for help
*  READ TABLE E_SHLP-INTERFACE INDEX 3 INTO H_INTERFACE.
*  H_INTERFACE-SHLPFIELD = 'TXT40'.
*  MODIFY E_SHLP-INTERFACE FROM H_INTERFACE INDEX 3.
*
*  READ TABLE E_SHLP-FIELDDESCR INDEX 4 INTO H_FIELDDESCR.
*  H_FIELDDESCR-FIELDNAME = 'TXT40'.
*  H_FIELDDESCR-DOMNAME = 'TEXT40'.
*  H_FIELDDESCR-ROLLNAME = 'TXT40'.
*  H_FIELDDESCR-LENG = '000040'.
*  H_FIELDDESCR-INTLEN = '000040'.
*  H_FIELDDESCR-OUTPUTLEN = '000040'.
*  H_FIELDDESCR-HEADLEN = 40.
*  MODIFY E_SHLP-FIELDDESCR FROM H_FIELDDESCR INDEX 4.
*
*  READ TABLE E_SHLP-FIELDPROP INDEX 4 INTO H_FIELDPROP.
*  H_FIELDPROP-FIELDNAME = 'TXT40'.
*  MODIFY E_SHLP-FIELDPROP FROM H_FIELDPROP INDEX 4.

  CALL FUNCTION 'F4UT_PARAMETER_RESULTS_PUT'
    EXPORTING
      parameter         = 'TXT50'
      fieldname         = 'TXT50'
    TABLES
      shlp_tab          = t_shlp
      record_tab        = t_record
      source_tab        = t_source
    CHANGING
      shlp              = e_shlp
      callcontrol       = e_cntrl
    EXCEPTIONS
      parameter_unknown = 1
      OTHERS            = 2.

ENDFORM.                               " F4IF_COMPLETE_FKKCOCCV
