FUNCTION FKK_DUNNING_EXC_AUTH_CHECK .
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_APPLK) TYPE  APPLK_KK DEFAULT SPACE
*"  TABLES
*"      CT_FKKMAEX STRUCTURE  FKKMAEX_PLUS OPTIONAL
*"----------------------------------------------------------------------

* The coding for this function module has been
* extracted from FKK_DUNNING_HISTORY_AUTH_CHECK

* Authority-check for each dunning exception
  DATA: l_fkkvkp TYPE fkkvkp.
  DATA: old_gpart LIKE ct_fkkmaex-gpart,
        old_vkont LIKE ct_fkkmaex-vkont,
        old_gsber LIKE ct_fkkmaex-gsber,
        old_bukrs LIKE ct_fkkmaex-bukrs,
        old_segmt LIKE ct_fkkmaex-segment,
        old_vtref LIKE ct_fkkmaex-vtref.
  DATA: l_rc       LIKE sy-subrc,
        l_rc_vtref LIKE sy-subrc,
        old_rc LIKE l_rc.
  DATA  l_bukrs TYPE bukrs.
  DATA: l_has_full_bukrs_auth TYPE xfeld,
        l_has_full_gsber_auth TYPE xfeld,
        l_has_full_begru_auth TYPE xfeld,
        l_has_full_segmt_auth TYPE xfeld,
        l_has_full_vtref_auth TYPE xfeld.
  DATA: all_bukrs TYPE fkkmaex_plus-bukrs VALUE '*',
        all_gsber LIKE fkkmaex_plus-gsber VALUE '*',
        all_begru LIKE fkkvkp-begru       VALUE '*',
        all_segmt TYPE fkkmaex-segment    VALUE '*'.
  DATA: lt_event_0064 LIKE TABLE OF tfkfbc WITH HEADER LINE.

  CLEAR: l_has_full_bukrs_auth,
         l_has_full_gsber_auth,
         l_has_full_begru_auth,
         l_has_full_segmt_auth,
         l_has_full_vtref_auth.

  CHECK LINES( ct_fkkmaex ) > 0.

* Global authorization check for dunning exceptions:
  AUTHORITY-CHECK OBJECT 'F_KKDU'
       ID 'FBTCH' FIELD '03'
       ID 'BEGRU' DUMMY.
  IF sy-subrc NE 0.
    REFRESH ct_fkkmaex.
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
    CLEAR: old_gpart, old_vkont, old_gsber, old_bukrs, old_segmt, old_vtref, old_rc.
    LOOP AT ct_fkkmaex.
      IF ct_fkkmaex-gpart <> old_gpart OR
         ct_fkkmaex-vkont <> old_vkont OR
         ct_fkkmaex-gsber <> old_gsber OR
         ct_fkkmaex-bukrs <> old_bukrs OR
         ct_fkkmaex-segment <> old_segmt OR
         ct_fkkmaex-vtref <> old_vtref.
        l_bukrs = ct_fkkmaex-bukrs.
        IF NOT ct_fkkmaex-vkont IS INITIAL
           AND l_has_full_begru_auth = ' '.
*         Normal case. Determine authorization group from master data:
          CALL FUNCTION 'FKK_ACCOUNT_READ'
            EXPORTING
              i_vkont  = ct_fkkmaex-vkont
              i_gpart  = ct_fkkmaex-gpart
            IMPORTING
              e_fkkvkp = l_fkkvkp
            EXCEPTIONS
              OTHERS   = 0. " ignore problems with READ
          IF NOT ct_fkkmaex-vtref IS INITIAL  AND
                 l_has_full_vtref_auth = ' '.
            CALL FUNCTION 'FKK_DOC_AUTHORITY_CHECK'
              EXPORTING
                i_bukrs       = l_bukrs
                i_gsber       = ct_fkkmaex-gsber
                i_begru       = l_fkkvkp-begru
                i_subap       = ct_fkkmaex-subap
                i_vtref       = ct_fkkmaex-vtref
                i_segment     = ct_fkkmaex-segment
                i_actvt       = '03'
              EXCEPTIONS
                error_message = 1.
            l_rc = sy-subrc.
          ELSE.
            CALL FUNCTION 'FKK_DOC_AUTHORITY_CHECK'
              EXPORTING
                i_bukrs       = l_bukrs
                i_gsber       = ct_fkkmaex-gsber
                i_segment     = ct_fkkmaex-segment
                i_begru       = l_fkkvkp-begru
                i_actvt       = '03'  " 03 is display
              EXCEPTIONS
                error_message = 1.
            l_rc = sy-subrc.
          ENDIF.
        ELSE.
          IF NOT ct_fkkmaex-vtref IS INITIAL  AND
                 l_has_full_vtref_auth = ' '.
            CALL FUNCTION 'FKK_DOC_AUTHORITY_CHECK'
              EXPORTING
                i_bukrs       = l_bukrs
                i_gsber       = ct_fkkmaex-gsber
                i_subap       = ct_fkkmaex-subap
                i_vtref       = ct_fkkmaex-vtref
                i_segment     = ct_fkkmaex-segment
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
                i_gsber       = ct_fkkmaex-gsber
                i_segment     = ct_fkkmaex-segment
                i_actvt       = '03'  " 03 is display
              EXCEPTIONS
                error_message = 1.
            l_rc = sy-subrc.
          ENDIF.
        ENDIF.
        old_rc = l_rc.
        old_gpart = ct_fkkmaex-gpart.
        old_vkont = ct_fkkmaex-vkont.
        old_gsber = ct_fkkmaex-gsber.
        old_bukrs = ct_fkkmaex-bukrs.
        old_segmt = ct_fkkmaex-segment.
        old_vtref = ct_fkkmaex-vtref.
      ELSE.
*       The present dunning header has the same authorization requirem
        l_rc = old_rc.
      ENDIF.
      IF l_rc <> 0.
*       Drop current table entry so it will not be displayed
        DELETE ct_fkkmaex.
      ENDIF.
    ENDLOOP.
  ENDIF.

ENDFUNCTION.
