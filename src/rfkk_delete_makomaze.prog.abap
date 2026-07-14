REPORT rfkk_delete_makomaze.

DATA: basics        TYPE fkk_mad_basics,
      lv_balloghndl TYPE balloghndl,
      lt_messages   TYPE bapiret2_tab,
      ls_message    LIKE LINE OF lt_messages,
      runid2        TYPE fkk_mad_runkey.

PARAMETERS: runid TYPE runid_kk,
            laufd TYPE laufd_kk,
            laufi TYPE laufi_kk.

START-OF-SELECTION.

  CONCATENATE 'MAHN' runid INTO runid2.

  CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_DESTRUCT'
    EXPORTING
      i_runkey = runid2
   IMPORTING
      e_laufd  = basics-runkey-laufd
      e_laufi  = basics-runkey-laufi.

  CALL FUNCTION 'FKKMA_DELETE_MAKOMAZE'
    EXPORTING
      i_basics          = basics
      i_suppress_dialog = 'X'
    IMPORTING
      et_messages       = lt_messages
    EXCEPTIONS
      error_message     = 1.
  IF sy-subrc <> 0.
    ls_message-type       = sy-msgty.
    ls_message-id         = sy-msgid.
    ls_message-number     = sy-msgno.
    ls_message-message_v1 = sy-msgv1.
    ls_message-message_v2 = sy-msgv2.
    ls_message-message_v3 = sy-msgv3.
    ls_message-message_v4 = sy-msgv4.
    APPEND ls_message TO lt_messages.
    CLEAR ls_message.
  ENDIF.

* init protocol for sapj
  PERFORM protocol_init USING 'DUNN_PROP_DEL' CHANGING lv_balloghndl.

* Write protocol
  LOOP AT lt_messages INTO ls_message.
    PERFORM protocol_message_add USING lv_balloghndl
                                       '4'
                                       ls_message-type
                                       ls_message-id
                                       ls_message-number
                                       '1'
                                       ls_message-message_v1 ls_message-message_v2 ls_message-message_v3 ls_message-message_v4.
    CLEAR ls_message.
  ENDLOOP.

* Save the protocol for displaying later in sapj
  PERFORM protocol_save USING lv_balloghndl.

  COMMIT WORK.

* Display the protocol in sapj
  PERFORM protocol_display USING lv_balloghndl.

  INCLUDE rfkk_delete_makomaze_prot_sapj.
