*----------------------------------------------------------------------*
*   INCLUDE LFKMAFC0                                                   *
*----------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Form  COMMAND_SAVE_0400
*&---------------------------------------------------------------------*
FORM command_save_0400.

* Call event 0399 for customer specific change documents
* for the dunning history:
  PERFORM report_modify_event_0399 USING fkkmaze.
* Modify dunning line on data base
  MODIFY fkkmaze.
* No return!
  commit work.
* Global table of function group also has to be updated
  READ TABLE gt_fkkmaze WITH KEY
                       laufd = fkkmaze-laufd
                       laufi = fkkmaze-laufi
                       gpart = fkkmaze-gpart
                       mazae = fkkmaze-mazae
                       opbel = fkkmaze-opbel
                       opupw = fkkmaze-opupw
                       opupk = fkkmaze-opupk
                       opupz = fkkmaze-opupz.
  gt_fkkmaze-mahnn =  fkkmaze-mahnn.           "t_fkkmaze aktualisieren
  MODIFY gt_fkkmaze INDEX sy-tabix.

ENDFORM.                               " COMMAND_SAVE_0400

**&---------------------------------------------------------------------
**&      Form  COMMAND_ALOG
**&---------------------------------------------------------------------
*form command_alog.
*  call function 'FKK_ACTION_LOG_DISPLAY'
*       exporting
*            i_progn  = c_progn
*            i_progid = h_progid.
*endform.                               " COMMAND_ALOG

*&---------------------------------------------------------------------*
*&      Form  COMMAND_EDIT_0400
*&---------------------------------------------------------------------*
FORM command_edit_0400.

  IF xdisplay_0400 = space.
    IF h_display_0400 = 'X'.
      h_display_0400 = space.
    ELSE.
      h_display_0400 = 'X'.
    ENDIF.
  ENDIF.

ENDFORM.                               " COMMAND_EDIT_0400

*&---------------------------------------------------------------------*
*&      Form  report_modify_event_0399
*&---------------------------------------------------------------------*
*   Call event 0399 for customer specific change documents
*   for the dunning history:
*----------------------------------------------------------------------*
*      -->P_FKKMAZE  dunning line
*----------------------------------------------------------------------*
FORM report_modify_event_0399 USING    p_fkkmaze TYPE fkkmaze.

* Data declarations
  STATICS t_fbstab_0399 LIKE tfkfbc OCCURS 0 WITH HEADER LINE.
  STATICS l_applk TYPE applk_kk.

* Get the event function module
  READ TABLE t_fbstab_0399 INDEX 1.
  IF sy-subrc NE 0.
    IF l_applk IS INITIAL.
      CALL FUNCTION 'FKK_GET_APPLICATION'
        IMPORTING
          e_applk = l_applk
        EXCEPTIONS
          OTHERS  = 0.
    ENDIF.
    CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
      EXPORTING
        i_fbeve  = '0399'
        i_applk  = l_applk
      TABLES
        t_fbstab = t_fbstab_0399
      EXCEPTIONS
        OTHERS   = 0.
  ENDIF.
* Call event 0399 for update on dunning header
  LOOP AT t_fbstab_0399.
    CALL FUNCTION t_fbstab_0399-funcc
      EXPORTING
        i_fkkmaze_modify_mahns = p_fkkmaze.
  ENDLOOP.
* Where-used list
  SET EXTENDED CHECK OFF.
  IF 1 = 0.  CALL FUNCTION 'FKK_SAMPLE_0399'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                    " report_modify_event_0399
