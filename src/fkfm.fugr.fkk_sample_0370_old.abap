FUNCTION FKK_SAMPLE_0370_OLD.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"       TABLES
*"              T_FKKMAZE STRUCTURE  FKKMAZE
*"              T_FKKMAKT STRUCTURE  FKKMAKT
*"              T_FKKOP STRUCTURE  FKKOP
*"              T_FKKOPK STRUCTURE  FKKOPK
*"              T_FIMSG STRUCTURE  FIMSG
*"              T_FKKIA STRUCTURE  FKKIA OPTIONAL
*"              T_FKKIH STRUCTURE  FKKIH OPTIONAL
*"       CHANGING
*"             VALUE(C_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"             VALUE(C_FKKKO) LIKE  FKKKO STRUCTURE  FKKKO
*"----------------------------------------------------------------------

*-declaration----------------------------------------------------------
  CONSTANTS: true  TYPE boole VALUE 'X',
             false TYPE boole VALUE ' '.
  DATA: h_tfk047b LIKE tfk047b,
        lt_tfk047o LIKE tfk047o OCCURS 10 WITH HEADER LINE,
        h_stakz   LIKE rfki1-stakz,
        l_post_interest TYPE boole,
        h_blart   LIKE rfki1-blart,
        h_tfk033d LIKE tfk033d,
        ht_fkkop  LIKE fkkop OCCURS 10 WITH HEADER LINE.
*-Hilfstabelle fuer Messages des Verzinsungsbausteinenes---------------
  DATA: t_fimsg2 LIKE fimsg OCCURS 1 WITH HEADER LINE.
* Text variables for amount output
  data: sum_text(15), int_text(15).

*-Message--------------------------------------------------------------
  PERFORM message_append USING '>3' 'S' '270' '2'
                              'FKK_SAMPLE_0370' space space space '5'
                         CHANGING t_fimsg.
  APPEND t_fimsg.
*-Verwendungsnachweis--------------------------------------------------
  SET EXTENDED CHECK OFF.
  IF 1 = 2.   MESSAGE s270(>3). ENDIF.
  SET EXTENDED CHECK ON.

*-determine customizing------------------------------------------------
  CALL FUNCTION 'FKK_GET_TFK047'
       EXPORTING
            i_mahnv   = c_fkkmako-mahnv
            i_mahns   = c_fkkmako-mahns
       IMPORTING
            e_tfk047b = h_tfk047b
       TABLES
            t_tfk047o = lt_tfk047o
       exceptions
            others    = 4.
*-check if interest must be calculated---------------------------------
  IF sy-subrc <> 0 or h_tfk047b-icalc = ' '.
*   No interest must or can be calculated. Leave funtion module:
    EXIT.
  ENDIF.

*-Message---------------------------------------------------------------
  PERFORM message_append USING '>3' 'S' '146' '2'
                          space space space space '5'
                       CHANGING t_fimsg.
  APPEND t_fimsg.
*-Verwendungsnachweis--------------------------------------------------
  SET EXTENDED CHECK OFF.
  IF 1 = 2. MESSAGE s146(>3).  ENDIF.
  SET EXTENDED CHECK ON.

*-determine applikation------------------------------------------------
  CALL FUNCTION 'FKK_GET_APPLICATION'
       IMPORTING
            e_applk = h_tfk033d-applk.

*-determine posting settings-------------------------------------------
  h_tfk033d-buber = '1085'.
  CALL FUNCTION 'FKK_ACCOUNT_DETERMINE'
       EXPORTING
            i_tfk033d = h_tfk033d
       IMPORTING
            e_tfk033d = h_tfk033d.
  h_blart = h_tfk033d-fun01.

*-determine posting variant--------------------------------------------
  CASE h_tfk047b-ipost.
*---do not post interest 147-------------------------------------------
    WHEN space.
      l_post_interest = false.
      h_stakz = 'G'.

*-Message--------------------------------------------------------------
      PERFORM message_append USING '>3' 'S' '147' '2'
                              space space space space '5'
                           CHANGING t_fimsg.
      APPEND t_fimsg.
*-Verwendungsnachweis--------------------------------------------------
      SET EXTENDED CHECK OFF.
      IF 1 = 2. MESSAGE s147(>3).  ENDIF.
      SET EXTENDED CHECK ON.

*---post as stat. interest 148-----------------------------------------
    WHEN '1'.
      l_post_interest = true.
      h_stakz = 'G'.

*-Message--------------------------------------------------------------
      PERFORM message_append USING '>3' 'S' '148' '2'
                              space space space space '5'
                           CHANGING t_fimsg.
      APPEND t_fimsg.
*-Verwendungsnachweis--------------------------------------------------
      SET EXTENDED CHECK OFF.
      IF 1 = 2. MESSAGE s148(>3).  ENDIF.
      SET EXTENDED CHECK ON.

*---post interest 149--------------------------------------------------
    WHEN '2'.
      l_post_interest = true.
      h_stakz = space.

*-Message--------------------------------------------------------------
      PERFORM message_append USING '>3' 'S' '149' '2'
                              space space space space '5'
                           CHANGING t_fimsg.
      APPEND t_fimsg.
*-Verwendungsnachweis--------------------------------------------------
      SET EXTENDED CHECK OFF.
      IF 1 = 2. MESSAGE s149(>3).  ENDIF.
      SET EXTENDED CHECK ON.

    WHEN OTHERS.
*     Should not occur. Other values are not defined for the data
*     element behind TFK047B-IPOST.

  ENDCASE.

*-determine open items-------------------------------------------------
  LOOP AT t_fkkmaze.
    SELECT * FROM dfkkop INTO CORRESPONDING FIELDS OF ht_fkkop
                        WHERE opbel = t_fkkmaze-opbel
                        AND   opupw = t_fkkmaze-opupw
                        AND   opupk = t_fkkmaze-opupk.
*------set ikey if open item has no ikey-------------------------------
      IF ht_fkkop-ikey = space.
        ht_fkkop-ikey = h_tfk047b-ikey.
      ENDIF.
      APPEND ht_fkkop.
    ENDSELECT.
  ENDLOOP.

* Calculate and post interest ---------------------------------------
  CALL FUNCTION 'FKK_OPENITEM_POST_INTEREST_DOC'
       EXPORTING
            i_applk                 = h_tfk033d-applk
            i_herkf                 = '28'
            i_budat                 = sy-datum
            i_bldat                 = sy-datum
            i_ausdt                 = c_fkkmako-ausdt
            i_blart                 = h_blart
            i_waers                 = c_fkkmako-waers
            i_stakz                 = h_stakz
            i_fikey                 = _fikey
            i_xeibh                 = ' '
            i_gpart                 = c_fkkmako-gpart
            i_vkont                 = c_fkkmako-vkont
*           I_VTREF                 = ' '
            i_vzbis                 = sy-datum
       IMPORTING
             x_fkkko                 = c_fkkko
       TABLES
             x_fkkop                 = t_fkkop
             x_fkkopk                = t_fkkopk
             x_fkkia                 = t_fkkia
             x_fkkih                 = t_fkkih
             y_fkkop                 = ht_fkkop
             e_message               = t_fimsg2
       EXCEPTIONS
*           error_message           = 1
            no_position_from_caller = 2
            no_interest             = 3
            not_complete            = 4.
*           serious_error           = 5
*           others                  = 6.

*-log error and leave function-----------------------------------------
  IF sy-subrc <> 0.
    LOOP AT t_fimsg2.
      MOVE-CORRESPONDING t_fimsg2 TO t_fimsg.
      APPEND t_fimsg.
    ENDLOOP.
*    perform log_symsg using space changing t_fimsg.
*    append t_fimsg.
    EXIT.
  ENDIF.

*-Übergabe der Nachrichten aus Verzinsungsbaustein---------------------
  LOOP AT t_fimsg2.
    MOVE-CORRESPONDING t_fimsg2 TO t_fimsg.
    APPEND t_fimsg.
  ENDLOOP.

*-determine sum of interst---------------------------------------------
  data l_interest_sum type fkkmako-mintm.
  clear l_interest_sum.
  LOOP AT t_fkkop.
    add t_fkkop-betrw to l_interest_sum.
  ENDLOOP.

* Determine minimum amount for interest
  DATA l_min_int TYPE tfk047o-min_int.
  READ TABLE lt_tfk047o WITH KEY mahnv = c_fkkmako-mahnv
                                 mahns = c_fkkmako-mahns
                                 waers = c_fkkmako-waers.
  IF sy-subrc = 0.
    l_min_int = lt_tfk047o-min_int.
  ELSE.
    CLEAR l_min_int.
  ENDIF.

  if l_interest_sum >= l_min_int.
    c_fkkmako-mintm = l_interest_sum.
*   interest must not be posted delete all posting information but keep
*   the calculated amounts---------------------------------------------
    IF l_post_interest = false.
      CLEAR c_fkkko.
      REFRESH t_fkkop.
      REFRESH t_fkkopk.
    ENDIF.
  else.
*   Interest sum is not high enough
*   Set interest value in header to zero
    clear c_fkkmako-mintm.
*   Drop interest document
    CLEAR c_fkkko.
    REFRESH t_fkkop.
    REFRESH t_fkkopk.
*   Give information message
    write l_interest_sum to sum_text currency c_fkkmako-waers
          left-justified.
    write l_min_int      to int_text currency c_fkkmako-waers
          left-justified.
    PERFORM message_append
            USING     '>3' 'S' '350' '2'
                      sum_text int_text
                      c_fkkmako-waers  space '2'
            CHANGING  t_fimsg.
    append t_fimsg.
*   Where-used for message
    set extended check off.
    if 0 = 1. message e350(>3). endif.
    set extended check on.
  endif.

ENDFUNCTION.
