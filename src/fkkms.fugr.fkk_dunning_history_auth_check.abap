FUNCTION fkk_dunning_history_auth_check .
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_APPLK) TYPE  APPLK_KK DEFAULT SPACE
*"     REFERENCE(I_FKKMAKO) TYPE  FKKMAKO OPTIONAL
*"  EXPORTING
*"     REFERENCE(E_X_LINES_DROPPED) TYPE  BOOLE-BOOLE
*"  TABLES
*"      CT_FKKMAKO STRUCTURE  FKKMAKO_PLUS OPTIONAL
*"----------------------------------------------------------------------

* The coding for this function module has been
* extracted from the dunning history report RFKKMA02.

* Authority-check for each dunning notice
* Berechtigungsobjekt von Beleg wird benutzt
  DATA: l_lines1 LIKE sy-index,
        l_lines2 LIKE sy-index,
        l_diff LIKE sy-index,
        l_fkkvkp TYPE fkkvkp.
  DATA: old_gpart LIKE ct_fkkmako-gpart,
        old_vkont LIKE ct_fkkmako-vkont,
        old_gsber LIKE ct_fkkmako-gsber,
        old_stdbk LIKE ct_fkkmako-stdbk,
        old_opbuk LIKE ct_fkkmako-opbuk,
        old_vtref LIKE ct_fkkmako-vtref.
  DATA: l_rc       LIKE sy-subrc,
        l_rc_vtref LIKE sy-subrc,
        old_rc LIKE l_rc.
  DATA  l_bukrs TYPE bukrs.
  DATA: l_has_full_bukrs_auth TYPE xfeld,
        l_has_full_gsber_auth TYPE xfeld,
        l_has_full_begru_auth TYPE xfeld,
        l_has_full_segmt_auth TYPE xfeld,
        l_has_full_vtref_auth TYPE xfeld.
  DATA: all_bukrs TYPE fkkop-bukrs     VALUE '*',
        all_gsber LIKE ct_fkkmako-gsber VALUE '*',
        all_begru LIKE fkkvkp-begru    VALUE '*',
        all_segmt TYPE fkkmaze-segment VALUE '*'.
  DATA: lt_event_0064 LIKE TABLE OF tfkfbc WITH HEADER LINE.

  CLEAR: l_has_full_bukrs_auth,
         l_has_full_gsber_auth,
         l_has_full_begru_auth,
         l_has_full_vtref_auth,
         e_x_lines_dropped.

  IF LINES( ct_fkkmako ) = 0 AND i_fkkmako IS SUPPLIED.
    APPEND i_fkkmako TO ct_fkkmako[].
  ENDIF.

* Global authorization check for dunning history:
  AUTHORITY-CHECK OBJECT 'F_KKDU'
       ID 'FBTCH' FIELD '03'
       ID 'BEGRU' DUMMY.
  IF sy-subrc NE 0.
    REFRESH ct_fkkmako.
    e_x_lines_dropped = 'X'.
    EXIT.
  ENDIF.

  CALL FUNCTION 'FKK_DOC_AUTHORITY_CHECK'
    EXPORTING
      i_bukrs       = all_bukrs
      i_actvt       = '03'  " 03 is display
    EXCEPTIONS
      error_message = 1.
  IF sy-subrc = 0.
    l_has_full_bukrs_auth = 'X'.
  ENDIF.
  CALL FUNCTION 'FKK_DOC_AUTHORITY_CHECK'
    EXPORTING
      i_gsber       = all_gsber
      i_actvt       = '03'  " 03 is display
    EXCEPTIONS
      error_message = 1.
  IF sy-subrc = 0.
    l_has_full_gsber_auth = 'X'.
  ENDIF.
  CALL FUNCTION 'FKK_DOC_AUTHORITY_CHECK'
    EXPORTING
      i_begru       = all_begru
      i_actvt       = '03'  " 03 is display
    EXCEPTIONS
      error_message = 1.
  IF sy-subrc = 0.
    l_has_full_begru_auth = 'X'.
  ENDIF.
  CALL FUNCTION 'FKK_DOC_AUTHORITY_CHECK'
    EXPORTING
      i_segment     = all_segmt
      i_actvt       = '03'  " 03 is display
    EXCEPTIONS
      error_message = 1.
  IF sy-subrc = 0.
    l_has_full_segmt_auth = 'X'.
  ENDIF.

* Authorization for all contracts
  MOVE 'X' TO l_has_full_vtref_auth.
  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_applk  = i_applk
      i_fbeve  = '0064'
    TABLES
      t_fbstab = lt_event_0064.
* Up to now there are only contract authorization checks for SUBAP = SPACE.
* All authorizations for contracts of SUBAP = SPACE -> no further checks.
  LOOP AT lt_event_0064 WHERE funcc NE space.
    CALL FUNCTION lt_event_0064-funcc
      EXPORTING
        i_vtref         = ' '
        i_subap         = ' '
        i_all_contracts = 'X'
        i_actvt         = '03'
      IMPORTING
        e_subrc         = l_rc_vtref.
    IF NOT l_rc_vtref IS INITIAL.
      CLEAR l_has_full_vtref_auth.
      EXIT.
    ENDIF.
  ENDLOOP.
*------ for where-used-list only
  IF 1 = 2.
    SET EXTENDED CHECK OFF.
    CALL FUNCTION 'FKK_SAMPLE_0064'.
    SET EXTENDED CHECK ON.
  ENDIF.


  IF l_has_full_bukrs_auth = ' ' OR
     l_has_full_gsber_auth = ' ' OR
     l_has_full_begru_auth = ' ' OR
     l_has_full_segmt_auth = ' ' OR
     l_has_full_vtref_auth = ' '.
    DESCRIBE TABLE ct_fkkmako LINES l_lines1.
    CLEAR: old_gpart, old_vkont, old_gsber, old_stdbk, old_opbuk, old_vtref, old_rc.
    LOOP AT ct_fkkmako.
      IF ct_fkkmako-gpart <> old_gpart OR
         ct_fkkmako-vkont <> old_vkont OR
         ct_fkkmako-gsber <> old_gsber OR
         ct_fkkmako-stdbk <> old_stdbk OR
         ct_fkkmako-opbuk <> old_opbuk OR
         ct_fkkmako-vtref <> old_vtref.
        IF NOT ct_fkkmako-vkont IS INITIAL
           AND l_has_full_begru_auth = ' '.
*         Normal case. Determine authorization group from master data:
          CALL FUNCTION 'FKK_ACCOUNT_READ'
            EXPORTING
              i_vkont  = ct_fkkmako-vkont
              i_gpart  = ct_fkkmako-gpart
            IMPORTING
              e_fkkvkp = l_fkkvkp
            EXCEPTIONS
              OTHERS   = 0. " ignore problems with READ
          IF ct_fkkmako-stdbk IS INITIAL.
*           It is an old dunning notice: OPBUK is a real copmany code
            l_bukrs = ct_fkkmako-opbuk.
          ELSE.
*           Since 4.72: company code in dunning notice
            l_bukrs = ct_fkkmako-stdbk.
          ENDIF.
          IF NOT ct_fkkmako-vtref IS INITIAL  AND
                 l_has_full_vtref_auth = ' '.
            CALL FUNCTION 'FKK_DOC_AUTHORITY_CHECK'
              EXPORTING
                i_bukrs       = l_bukrs
                i_gsber       = ct_fkkmako-gsber
                i_begru       = l_fkkvkp-begru
                i_subap       = ct_fkkmako-subap
                i_vtref       = ct_fkkmako-vtref
                i_actvt       = '03'
              EXCEPTIONS
                error_message = 1.
            l_rc = sy-subrc.
          ELSE.
            CALL FUNCTION 'FKK_DOC_AUTHORITY_CHECK'
              EXPORTING
                i_bukrs       = l_bukrs
                i_gsber       = ct_fkkmako-gsber
                i_begru       = l_fkkvkp-begru
                i_actvt       = '03'  " 03 is display
              EXCEPTIONS
                error_message = 1.
            l_rc = sy-subrc.
          ENDIF.
        ELSE.
          IF ct_fkkmako-stdbk IS INITIAL.
*           It is an old dunning notice: OPBUK is a real copmany code
            l_bukrs = ct_fkkmako-opbuk.
          ELSE.
*           Since 4.72: company code in dunning notice
            l_bukrs = ct_fkkmako-stdbk.
          ENDIF.
          IF NOT ct_fkkmako-vtref IS INITIAL  AND
                 l_has_full_vtref_auth = ' '.
            CALL FUNCTION 'FKK_DOC_AUTHORITY_CHECK'
              EXPORTING
                i_bukrs       = l_bukrs
                i_gsber       = ct_fkkmako-gsber
                i_subap       = ct_fkkmako-subap
                i_vtref       = ct_fkkmako-vtref
                i_actvt       = '03'
              EXCEPTIONS
                error_message = 1.
            l_rc = sy-subrc.
          ELSE.
*         Simple solution: no authorization group check
*         for dunning notices with initial VKONT
            CALL FUNCTION 'FKK_DOC_AUTHORITY_CHECK'
              EXPORTING
                i_bukrs       = l_bukrs
                i_gsber       = ct_fkkmako-gsber
                i_actvt       = '03'  " 03 is display
              EXCEPTIONS
                error_message = 1.
            l_rc = sy-subrc.
          ENDIF.
        ENDIF.
        old_rc = l_rc.
        old_gpart = ct_fkkmako-gpart.
        old_vkont = ct_fkkmako-vkont.
        old_gsber = ct_fkkmako-gsber.
        old_stdbk = ct_fkkmako-stdbk.
        old_opbuk = ct_fkkmako-opbuk.
        old_vtref = ct_fkkmako-vtref.
      ELSE.
*       The present dunning header has the same authorization requirem
        l_rc = old_rc.
      ENDIF.

* note for authorization check
      DATA: lt_fkkmaze LIKE TABLE OF fkkmaze WITH HEADER LINE.
      DATA: i_xinfo LIKE fkkmaze-xinfo.

      IF l_rc IS INITIAL               AND (
        ( ct_fkkmako-vkont IS INITIAL AND
         l_has_full_begru_auth = ' ' ) OR
        ( ct_fkkmako-vtref IS INITIAL AND
         l_has_full_vtref_auth = ' ' ) OR
         l_has_full_segmt_auth = ' ').
        IF i_applk = 'V'.
          i_xinfo = 'X'.
        ELSE.
          CLEAR i_xinfo.
        ENDIF.

        REFRESH lt_fkkmaze.
        CALL FUNCTION 'FKK_DB_FKKMAZE_FORALL_FKKMAKO'
          EXPORTING
            x_laufd    = ct_fkkmako-laufd
            x_laufi    = ct_fkkmako-laufi
            x_gpart    = ct_fkkmako-gpart
            x_vkont    = ct_fkkmako-vkont
            x_mazae    = ct_fkkmako-mazae
            x_xinfo    = i_xinfo
          TABLES
            yt_fkkmaze = lt_fkkmaze
          EXCEPTIONS
            OTHERS     = 0.

        LOOP AT lt_fkkmaze.
          IF NOT lt_fkkmaze-vkont IS INITIAL.
            CALL FUNCTION 'FKK_ACCOUNT_READ'
              EXPORTING
                i_vkont  = lt_fkkmaze-vkont
                i_gpart  = lt_fkkmaze-gpart
              IMPORTING
                e_fkkvkp = l_fkkvkp
              EXCEPTIONS
                OTHERS   = 0.  " ignore problems with READ
          ENDIF.

          CHECK NOT l_fkkvkp-begru   IS INITIAL OR
                NOT lt_fkkmaze-vtref IS INITIAL OR
                NOT lt_fkkmaze-segment IS INITIAL.
          CALL FUNCTION 'FKK_DOC_AUTHORITY_CHECK'
            EXPORTING
              i_begru       = l_fkkvkp-begru
              i_subap       = lt_fkkmaze-subap
              i_vtref       = lt_fkkmaze-vtref
              i_segment     = lt_fkkmaze-segment
              i_actvt       = '03'  " 03 is display
            EXCEPTIONS
              error_message = 1.
          l_rc = sy-subrc.
          IF l_rc <> 0.
            EXIT.
          ENDIF.
        ENDLOOP.
      ENDIF.
* note for authorization check
      IF l_rc <> 0.
*       Drop current table entry so it will not be displayed
        DELETE ct_fkkmako.
      ENDIF.
    ENDLOOP.
    DESCRIBE TABLE ct_fkkmako LINES l_lines2.
    l_diff = l_lines1 - l_lines2.
    IF l_diff > 0.
      e_x_lines_dropped = 'X'.
    ENDIF.
  ENDIF.


ENDFUNCTION.
