*----------------------------------------------------------------------*
* INCLUDE rfkkma02_release_and_set_ref01 .
*----------------------------------------------------------------------*
FORM release_and_set_relgroup  USING    i_ucomm        TYPE sy-ucomm
                                        if_selfield    TYPE slis_selfield
                                        i_lines_marked TYPE sy-dbcnt.

  DATA: l_answer,
        l_msg_for_date TYPE boolean,
        l_xrelease     TYPE boolean.


  IF if_selfield-tabindex EQ '0' AND i_lines_marked EQ '0'.
    MESSAGE e315(f4).
  ENDIF.

  IF i_lines_marked >= 1.
    READ TABLE gt_outtab WITH KEY checkbox = 'X' relea = 'X'.
    IF sy-subrc <> 0.
      MESSAGE e027(>w).
    ENDIF.

    READ TABLE gt_outtab WITH KEY checkbox = 'X' xmsto = 'X'.
    IF sy-subrc EQ 0.
      MESSAGE e325(>3).
    ENDIF.

*   Ask user if he wants to reverse several dunnings
    IF i_ucomm EQ 'RELEASE'.
      CALL FUNCTION 'POPUP_TO_CONFIRM_STEP'
        EXPORTING
          defaultoption  = 'N'
          textline1      = text-502
          titel          = text-501
          cancel_display = ' '
        IMPORTING
          answer         = l_answer.

      IF l_answer = 'N'.
        MESSAGE e205(>3).
      ELSE.
        MOVE 'X' TO l_xrelease.
        CLEAR g_relgroup.
      ENDIF.

    ELSEIF i_ucomm EQ 'RELGROUP'.
*     POPUP sets release group
      CALL SCREEN 0200 STARTING AT 25 06 ENDING AT 79 07.
      IF NOT g_exit_command IS INITIAL.
        MESSAGE e205(>3).
      ENDIF.
    ELSE.
      EXIT.
    ENDIF.

    CLEAR l_msg_for_date.
    LOOP AT gt_outtab WHERE checkbox = 'X' AND relea = 'X'.
*     If RELDATE < actual date only reversal possible
      IF gt_outtab-reldate < sy-datum.
        IF l_msg_for_date IS INITIAL.
          MESSAGE i028(>w).
          MOVE 'X' TO l_msg_for_date.
        ENDIF.
        CONTINUE.
      ENDIF.

      CALL FUNCTION 'FKK_RELEASE_DUNNING_HEADER'
        EXPORTING
          i_laufd         = gt_outtab-laufd
          i_laufi         = gt_outtab-laufi
          i_gpart         = gt_outtab-gpart
          i_vkont         = gt_outtab-vkont
          i_mazae         = gt_outtab-mazae
          i_relgroup      = g_relgroup
          i_xrelease      = l_xrelease
        EXCEPTIONS
          not_found       = 1
          locked          = 2
          parameter_error = 3
          OTHERS          = 4.
      IF sy-subrc <> 0 AND NOT sy-msgid IS INITIAL.
        MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
      ELSEIF NOT l_xrelease IS INITIAL.
        MESSAGE s039(>w).
      ENDIF.

      IF sy-subrc IS INITIAL.
        IF i_ucomm EQ 'RELEASE'.
          CLEAR gt_outtab-relea.
        ELSE.
          MOVE g_relgroup TO gt_outtab-relgroup.
        ENDIF.
        MODIFY gt_outtab.
      ENDIF.

      if_selfield-refresh    = 'X'.
      if_selfield-col_stable = 'X'.
      if_selfield-row_stable = 'X'.

    ENDLOOP.

  ELSE.
    MESSAGE e506.
  ENDIF.

ENDFORM.                    " release_and_set_relgroup
