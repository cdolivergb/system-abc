FUNCTION fkk_edit_dunning_history_head.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     REFERENCE(I_APPLK) LIKE  FKKMAHNV-APPLK
*"     REFERENCE(I_SUPPRESS_DIALOG) TYPE  XFELD DEFAULT SPACE
*"     REFERENCE(I_FIKEY_SUPPR_DIALOG) TYPE  FIKEY_KK OPTIONAL
*"     REFERENCE(I_RVRSN) TYPE  RVRSN_KK OPTIONAL
*"  EXPORTING
*"     REFERENCE(E_XMSTO) TYPE  FKKMAKO-XMSTO
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"----------------------------------------------------------------------

* Declaration message variables
  DATA:   l_msgid TYPE sy-msgid, l_msgty TYPE sy-msgty,
          l_msgno TYPE sy-msgno,
          l_msgv1 TYPE sy-msgv1, l_msgv2 TYPE sy-msgv2,
          l_msgv3 TYPE sy-msgv3, l_msgv4 TYPE sy-msgv4.
  DATA:   lt_fkkmako TYPE TABLE OF fkkmako,
          lv_error   TYPE          xfeld,
          lt_message TYPE          fkk_t_msg_text,
          lv_message TYPE          fkk_msg_text,
          lv_notdeleted TYPE       c value ' '. "note 1615726

  STATICS:  sv_mako_active TYPE xfeld,
            s_read         TYPE xfeld.

* BW update active?
  IF s_read IS INITIAL.
    CALL FUNCTION 'FKK_BWDUN_ACTIVE_CHECK'
      CHANGING
        ev_mako_active = sv_mako_active.
    MOVE 'X' TO s_read.
  ENDIF.

*-Nur wenn ein Mahnkopf da ist, kann auch einer storniert weerden------
  IF NOT i_fkkmako IS INITIAL.

*-Mahnkopf sperren-----------------------------------------------------
    CALL FUNCTION 'ENQUEUE_EFKKMAKO2'
      EXPORTING
        mode_fkkmako   = 'E'
        mandt          = sy-mandt
        laufd          = i_fkkmako-laufd
        laufi          = i_fkkmako-laufi
        gpart          = i_fkkmako-gpart
        vkont          = i_fkkmako-vkont
        mazae          = i_fkkmako-mazae
      EXCEPTIONS
        foreign_lock   = 1
        system_failure = 2
        OTHERS         = 3.
    IF sy-subrc <> 0.
      MESSAGE e293(>3).
    ELSE.

*-Übergabe fuer Screen Painter-----------------------------------------
      fkkmako = i_fkkmako.

*-Fuer Table Control Anzeige-------------------------------------------
* Bemerkung: In der FKKMAZE ist das VKONT immer gesetzt, auch wenn es
* in FKKMAKO nicht gesetzt ist.
      CALL FUNCTION 'FKK_DB_FKKMAZE_FORALL_FKKMAKO'
        EXPORTING
          x_laufd    = fkkmako-laufd
          x_laufi    = fkkmako-laufi
          x_gpart    = fkkmako-gpart
          x_vkont    = fkkmako-vkont
          x_mazae    = fkkmako-mazae
        TABLES
          yt_fkkmaze = gt_fkkmaze
        EXCEPTIONS
          OTHERS     = 0.
      DESCRIBE TABLE gt_fkkmaze.
      IF sy-tfill GT 0.
        IF i_suppress_dialog IS INITIAL.
          CLEAR ok-code.
*************************************************************
*         User-Dialog with dunning reversal in PAI
*         of screen 500
          CALL SCREEN 500    STARTING AT 06 15
                             ENDING AT 90 33.
*************************************************************
        ELSE.
*         Non-dialog version of reversal
          CALL FUNCTION 'FKK_REVERSE_DUNNING_HIST_ENTRY'
            EXPORTING
              i_fkkmako           = i_fkkmako
              i_applk             = i_applk
              i_fikey             = i_fikey_suppr_dialog
              i_rvrsn             = i_rvrsn
            TABLES
              it_fkkmaze          = gt_fkkmaze
            EXCEPTIONS
              not_found           = 1
              reverse_error       = 2
              credit_rating_error = 3
              OTHERS              = 4.
          IF sy-subrc <> 0.
*           Merke Nachricht mit allem drum und dran
            l_msgid = sy-msgid. l_msgty = sy-msgty.  l_msgno = sy-msgno.
            l_msgv1 = sy-msgv1. l_msgv2 = sy-msgv2.
            l_msgv3 = sy-msgv3. l_msgv4 = sy-msgv4.
*           Mahnkopf entsperren
            CALL FUNCTION 'DEQUEUE_EFKKMAKO2'
              EXPORTING
                mode_fkkmako = 'E'
                mandt        = sy-mandt
                laufd        = i_fkkmako-laufd
                laufi        = i_fkkmako-laufi
                gpart        = i_fkkmako-gpart
                vkont        = i_fkkmako-vkont
                mazae        = i_fkkmako-mazae
              EXCEPTIONS
                OTHERS       = 0.

            CALL FUNCTION 'FKK_OPEN_ITEM_DEQUEUE'.

*           Sende Nachricht vom storno-Versuch
            MESSAGE ID l_msgid TYPE l_msgty NUMBER l_msgno
                     WITH l_msgv1 l_msgv2 l_msgv3 l_msgv4.
            EXIT.    " Exit from Function module
          ELSE.
*           Reversal was successful. Commit work.
*           Set the reversal indicator in the dunning header
*           (The dynpro field FKKMAKO-XMSTO is used below)
            fkkmako-xmsto = 'X'.
*           ... and in the dunning lines
            LOOP AT gt_fkkmaze.
              gt_fkkmaze-xmsto = 'X'.
              MODIFY gt_fkkmaze.
            ENDLOOP.
*         BW update
            IF NOT sv_mako_active IS INITIAL AND
               NOT fkkmako-mdrkd  IS INITIAL. "Only printed dunning notice relevant for BW
              APPEND fkkmako TO lt_fkkmako.
              CALL FUNCTION 'FKK_BWDUN_DELTA_QUEUE_UPDATE'
                EXPORTING
                  iv_xcommit = ' '
                  iv_xlast   = 'X'
                  it_fkkmako = lt_fkkmako
                IMPORTING
                  ev_error   = lv_error
                  et_message = lt_message.
*           Message if BW update failed
              IF NOT lv_error IS INITIAL.
                LOOP AT lt_message INTO lv_message.
                  MESSAGE ID     lv_message-msgid
                          TYPE   'I'
                          NUMBER lv_message-msgno
                          WITH   lv_message-msgv1 lv_message-msgv2
                                 lv_message-msgv3 lv_message-msgv4.
                ENDLOOP.
              ENDIF.
            ENDIF.

            COMMIT WORK.
*         Check WL deletion
            CALL FUNCTION 'FKK_WL_DELETE_AFTER_REVERSE'
              EXPORTING
                I_LAUFD       = fkkmako-laufd
                I_LAUFI       = fkkmako-laufi.
          ENDIF.

        ENDIF.
*-Anzeige fuer Listtool aktualisieren----------------------------------
        t_fkkmaze[] = gt_fkkmaze[].
*       Aktuelles Stornokennzeichen zurueckgeben
        e_xmsto = fkkmako-xmsto.
      ELSE.
        lv_notdeleted = 'X'. "note 1615726
      ENDIF.
    ENDIF.

*-Mahnkopf entsperren
    CALL FUNCTION 'DEQUEUE_EFKKMAKO2'
      EXPORTING
        mode_fkkmako = 'E'
        mandt        = sy-mandt
        laufd        = i_fkkmako-laufd
        laufi        = i_fkkmako-laufi
        gpart        = i_fkkmako-gpart
        vkont        = i_fkkmako-vkont
        mazae        = i_fkkmako-mazae
      EXCEPTIONS
        OTHERS       = 0.

    CALL FUNCTION 'FKK_OPEN_ITEM_DEQUEUE'.

    IF lv_notdeleted = 'X'.
      MESSAGE e080(>1). "note 1615726
    ENDIF.

  ENDIF.

ENDFUNCTION.
