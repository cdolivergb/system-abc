FUNCTION fkk_dunning_stat_entry_write.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(I_BASICS) TYPE  FKK_MAD_BASICS OPTIONAL
*"----------------------------------------------------------------------

  DATA i_fimsg LIKE fimsg.
  DATA l_probclass TYPE balprobcl.
  DATA l_dp_or_cm  TYPE cm_dp_kk.

  DATA: ausgabe(10).
  DATA: ausgabe2(20).                  " Für den Betrag
  DATA: ausgabe3(10).                  " Für die Anzahl
  IF g_flex_dunn_active IS INITIAL.
    LOOP AT i_basics-ranges-r_bukrs INTO DATA(ls_r_bukrs).
* Check if flexible dunning is active
      CALL FUNCTION 'FKK_DP_OR_CM_DUNNING'
        EXPORTING
          i_bukrs    = ls_r_bukrs-low
        IMPORTING
          e_dp_or_cm = l_dp_or_cm.

      CASE l_dp_or_cm.
        WHEN '1'.
*     Standard dunning procedure
          CLEAR g_flex_dunn_active.
        WHEN '2'.
*     New flexible dunning active
          MOVE 'X' TO g_flex_dunn_active.
        WHEN OTHERS.
          MESSAGE e014(>w).
      ENDCASE.
    ENDLOOP.
  ENDIF.

  DESCRIBE TABLE mahn_stat.
  IF sy-tfill > 0.
    i_fimsg-msgid = '>U'.
    i_fimsg-msgty = 'S'.
    i_fimsg-msgno = '189'.
    i_fimsg-msgpr = '3'.
    i_fimsg-msgv1 = space.
    i_fimsg-msgv2 = space.
    i_fimsg-msgv3 = space.
    i_fimsg-msgv4 = space.

    IF i_basics-appllog-probclass IS INITIAL.
      CALL FUNCTION 'FI_MESSAGE_COLLECT'
        EXPORTING
          i_fimsg = i_fimsg
          i_xappn = 'X'.
    ELSE.
      MOVE: i_basics-appllog-probclass TO l_probclass.
      CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
        EXPORTING
          i_msgty                  = 'S'
          i_msgid                  = '>U'
          i_msgno                  = '189'
          i_msgv1                  = space
          i_msgv2                  = space
          i_msgv3                  = space
          i_msgv4                  = space
          i_probclass_this_message = '3'
        CHANGING
          i_desired_probclass      = l_probclass.
    ENDIF.

* Leerzeile
    i_fimsg-msgv1 = space.

    IF i_basics-appllog-probclass IS INITIAL.
      CALL FUNCTION 'FI_MESSAGE_COLLECT'
        EXPORTING
          i_fimsg = i_fimsg
          i_xappn = 'X'.
    ELSE.
*      MAC_APPL_LOG_MSG 'S' '>2' '998'
*                        SPACE SPACE SPACE SPACE
*                       '3' I_BASICS-APPLLOG-PROBCLASS.
      MOVE: i_basics-appllog-probclass TO l_probclass.
      CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
        EXPORTING
          i_msgty                  = 'S'
          i_msgid                  = '>2'
          i_msgno                  = '998'
          i_msgv1                  = space
          i_msgv2                  = space
          i_msgv3                  = space
          i_msgv4                  = space
          i_probclass_this_message = '3'
        CHANGING
          i_desired_probclass      = l_probclass.
    ENDIF.
* Überschriftszeile
    i_fimsg-msgid = '>W'.
    i_fimsg-msgty = 'S'.
    IF g_flex_dunn_active IS INITIAL.
      i_fimsg-msgno = '051'.
    ELSE.
      i_fimsg-msgno = '054'.
    ENDIF.
    i_fimsg-msgv1 = space.
    i_fimsg-msgv2 = space.
    i_fimsg-msgv3 = space.
    i_fimsg-msgpr = '3'.
    IF i_basics-appllog-probclass IS INITIAL.
      CALL FUNCTION 'FI_MESSAGE_COLLECT'
        EXPORTING
          i_fimsg = i_fimsg
          i_xappn = 'X'.
    ELSE.
      MOVE: i_basics-appllog-probclass TO l_probclass.
      CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
        EXPORTING
          i_msgty                  = i_fimsg-msgty
          i_msgid                  = i_fimsg-msgid
          i_msgno                  = i_fimsg-msgno
          i_msgv1                  = space
          i_msgv2                  = space
          i_msgv3                  = space
          i_msgv4                  = space
          i_probclass_this_message = '3'
        CHANGING
          i_desired_probclass      = l_probclass.

    ENDIF.
  ENDIF.
  SORT mahn_stat BY mahnv mahns waers.
  i_fimsg-msgid = '>W'.
  i_fimsg-msgty = 'S'.
  i_fimsg-msgno = '052'.
  i_fimsg-msgpr = '3'.
  LOOP AT mahn_stat.
    IF g_flex_dunn_active IS INITIAL.
      ausgabe(2)   = mahn_stat-mahnv.
      ausgabe+3(2) = mahn_stat-mahns.
    ELSE.
      ausgabe(4)   = mahn_stat-step.
    ENDIF.
    ausgabe+6(3) = mahn_stat-waers.
    WRITE mahn_stat-msalm TO ausgabe2 NO-SIGN CURRENCY mahn_stat-waers.
    WRITE mahn_stat-anzahl TO ausgabe3 NO-SIGN.
    i_fimsg-msgv1 = ausgabe.
    i_fimsg-msgv2 = ausgabe2.
    i_fimsg-msgv3 = ausgabe3.
    i_fimsg-msgpr = '3'.
    IF i_basics-appllog-probclass IS INITIAL.
      CALL FUNCTION 'FI_MESSAGE_COLLECT'
        EXPORTING
          i_fimsg = i_fimsg
          i_xappn = 'X'.
    ELSE.
*      MAC_APPL_LOG_MSG 'S' '>2' '998'
*                        AUSGABE AUSGABE2 AUSGABE3 SPACE
*                       '3' I_BASICS-APPLLOG-PROBCLASS.
      MOVE: i_basics-appllog-probclass TO l_probclass.
      CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
        EXPORTING
          i_msgty                  = 'S'
          i_msgid                  = '>W'
          i_msgno                  = '052'
          i_msgv1                  = ausgabe
          i_msgv2                  = ausgabe2
          i_msgv3                  = ausgabe3
          i_msgv4                  = space
          i_probclass_this_message = '3'
        CHANGING
          i_desired_probclass      = l_probclass.
    ENDIF.
  ENDLOOP.
  IF 1 = 2.
    MESSAGE s998(>2). MESSAGE s189(>u). MESSAGE s051(>w). "#EC MG_MISSING
    MESSAGE s052(>2). MESSAGE s054(>w).                 "#EC MG_MISSING
  ENDIF.
ENDFUNCTION.
