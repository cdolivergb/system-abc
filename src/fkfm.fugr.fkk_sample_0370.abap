FUNCTION fkk_sample_0370.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"      T_FKKMAKT STRUCTURE  FKKMAKT
*"      T_FKKOP STRUCTURE  FKKOP
*"      T_FKKOPL STRUCTURE  FKKOPL OPTIONAL
*"      T_FKKOPK STRUCTURE  FKKOPK
*"      T_FIMSG STRUCTURE  FIMSG
*"      T_FKKIA STRUCTURE  FKKIA OPTIONAL
*"      T_FKKIH STRUCTURE  FKKIH OPTIONAL
*"  CHANGING
*"     VALUE(C_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     VALUE(C_FKKKO) LIKE  FKKKO STRUCTURE  FKKKO
*"----------------------------------------------------------------------

  CONSTANTS co_herkf_int_dunn TYPE dfkkko-herkf VALUE '28'.

* Declaration
  DATA:
     h_btr(40),
     h_datum   LIKE fkkko-budat,
     h_subrc   LIKE sy-subrc,
     stakz     LIKE fkkop-stakz,
     l_blart   TYPE fkkko-blart,
     l_applk   TYPE applk_kk,
     l_debcred LIKE rfki1-debcred,
     l_ipost   TYPE ipost_kk,
     l_ikey    TYPE ikey_kk.

  DATA:
    l_tfk047b  TYPE tfk047b,
    l_tfk047u  TYPE tfk047u,
    lt_tfk047o LIKE tfk047o OCCURS 10 WITH HEADER LINE,
    lt_tfk047w TYPE TABLE OF tfk047w  WITH HEADER LINE,
    i_fimsg    LIKE fimsg   OCCURS 0  WITH HEADER LINE,
    i_fkkop    LIKE fkkop OCCURS 0.

* Declaration for FKKGRINTR fields
  DATA: l_doc_for_group TYPE xfeld.
  DATA: h_sort1  LIKE dfies-fieldname,
        h_sort2  LIKE dfies-fieldname,
        h_sort3  LIKE dfies-fieldname,
        h_sort4  LIKE dfies-fieldname,
        h_sort5  LIKE dfies-fieldname,
        h_sort6  LIKE dfies-fieldname,
        h_sort7  LIKE dfies-fieldname,
        h_sort8  LIKE dfies-fieldname,
        h_sort9  LIKE dfies-fieldname,
        h_sort10 LIKE dfies-fieldname,
        h_sort11 LIKE dfies-fieldname,
        h_sort12 LIKE dfies-fieldname,
        h_sort13 LIKE dfies-fieldname,
        h_sort14 LIKE dfies-fieldname,
        h_sort15 LIKE dfies-fieldname,
        h_sort16 LIKE dfies-fieldname.

  DATA: ls_fkkgrintr_old TYPE fkkgrintr,
        ls_fkkgrintr_new TYPE fkkgrintr,
        lt_fkkop_of_group LIKE fkkop OCCURS 0,
        lt_dunning_int TYPE fkk_dunning_interest_t,
        l_mimul TYPE mimul_kk,
        lv_fkkop_total type i,
        lv_multiple_int_groups type abap_bool.

  FIELD-SYMBOLS: <fkkop> TYPE fkkop,
                 <ls_dunning_int> TYPE fkk_dunning_interest.

  CALL FUNCTION 'FKK_GET_APPLICATION'
    IMPORTING
      e_applk = l_applk.

* Determine customizing
  IF c_fkkmako-step IS INITIAL.
    CALL FUNCTION 'FKK_GET_TFK047'
      EXPORTING
        i_mahnv   = c_fkkmako-mahnv
        i_mahns   = c_fkkmako-mahns
      IMPORTING
        e_tfk047b = l_tfk047b
      TABLES
        t_tfk047o = lt_tfk047o
      EXCEPTIONS
        OTHERS    = 4.
*   check if interest has to be calculated
    IF sy-subrc <> 0 OR l_tfk047b-icalc = ' '.
*     No interest must or can be calculated. Leave funtion module:
      PERFORM message_append USING '>W' 'S' '318' '4'
                                   space space space space
                                   '5'
                             CHANGING t_fimsg.
      APPEND t_fimsg.
      IF 1 = 0. MESSAGE s318(>w). ENDIF.
      EXIT.
    ELSE.
      MOVE: l_tfk047b-ipost TO l_ipost,
            l_tfk047b-ikey  TO l_ikey.
    ENDIF.

  ELSE.
*   Flexible dunning
    CALL FUNCTION 'FKK_GET_TFK047U'
      EXPORTING
        i_step          = c_fkkmako-step
      IMPORTING
        e_tfk047u       = l_tfk047u
        et_tfk047w      = lt_tfk047w[]
      EXCEPTIONS
        not_found       = 1
        parameter_error = 2
        OTHERS          = 3.
*   check if interest has to be calculated
    IF sy-subrc <> 0 OR l_tfk047u-icalc = ' '.
*     No interest must or can be calculated. Leave funtion module:
      PERFORM message_append USING '>W' 'S' '318' '4'
                                   space space space space
                                   '5'
                             CHANGING t_fimsg.
      APPEND t_fimsg.
      IF 1 = 0. MESSAGE s318(>w). ENDIF.
      EXIT.
    ELSE.
      MOVE: l_tfk047u-ipost TO l_ipost,
            l_tfk047u-ikey  TO l_ikey.
    ENDIF.
  ENDIF.

* Read open items from global memory
  CALL FUNCTION 'FKK_ITEMS_FOR_INTEREST_GET'
    TABLES
      et_fkkop = i_fkkop.

********************************************************************
  IF lines( i_fkkop ) = 0.
* No items in the form of FKKOP have not been handed over by global
* memory. (Event 0340 may be used for that purpose.)
* Preparation to tansform T_FKKMAZE into I_FKKOP has to be done here:
    DATA: lt_fkkepos  LIKE fkkepos OCCURS 1,
          lt_dummy    LIKE fkkvkp1 OCCURS 1.
    FIELD-SYMBOLS <fkkepos> TYPE fkkepos.
    CALL FUNCTION 'FKK_DUNNING_OPEN_ITEMS'
      EXPORTING
        i_fkkmako        = c_fkkmako
        i_x_convert_curr = 'X'
        i_check_subitem  = 'X'               "Note 1319215
      TABLES
        t_fkkmaze        = t_fkkmaze
        t_fkkepos        = lt_fkkepos
        t_fkkvkp1        = lt_dummy.
    REFRESH i_fkkop[].
    DATA l_fkkop LIKE LINE OF i_fkkop.
    LOOP AT lt_fkkepos ASSIGNING <fkkepos>.
      MOVE-CORRESPONDING <fkkepos> TO l_fkkop.
      APPEND l_fkkop TO i_fkkop.
    ENDLOOP.

    "Drop the "info" items:
    LOOP AT t_fkkmaze WHERE xinfo NE space.
      DELETE i_fkkop WHERE opbel EQ t_fkkmaze-opbel AND
                           opupw EQ t_fkkmaze-opupw AND
                           opupk EQ t_fkkmaze-opupk AND
                           opupz EQ t_fkkmaze-opupz.
    ENDLOOP.
  ENDIF.
  IF lines( i_fkkop ) = 0.
    PERFORM message_append USING '>W' 'S' '318' '4'
                                 space space space space
                                 '5'
                           CHANGING t_fimsg.
    APPEND t_fimsg.
    IF 1 = 0. MESSAGE s318(>w). ENDIF.
    EXIT.
  ENDIF.
********************************************************************

* Determine statistical key from what is customized on dunning level
  IF l_ipost = '2'.
    stakz = space.
  ELSE.
    stakz = 'G'.
  ENDIF.

* determine document type according to posting area 1085:
* Belegart ermitteln, Soll-haben kennzeichen für Zinsen und Kennzeichen für mehrere Zinsbelege ermitteln
  PERFORM determine_doc_type_interest TABLES t_fimsg
                                    USING l_applk
                                    CHANGING l_blart l_debcred l_mimul.
  IF l_blart IS INITIAL.
    EXIT.                   " Exit from function module
  ENDIF.

  IF c_fkkmako-ausdt > sy-datum.
    h_datum = sy-datum.
  ELSE.
    h_datum = c_fkkmako-ausdt.
  ENDIF.

* set ikey if open item has no ikey
  IF NOT l_ikey IS INITIAL.
    LOOP AT i_fkkop ASSIGNING <fkkop> WHERE ikey = space.
      <fkkop>-ikey = l_ikey.
*      MODIFY i_fkkop. wegen ASSIGN nicht mehr
    ENDLOOP.
  ENDIF.

* Determine interest
  CALL FUNCTION 'FKK_OPENITEM_POST_INTEREST_DOC'
    EXPORTING
      i_applk           = l_applk
      i_herkf           = co_herkf_int_dunn                 " = '28'
      i_budat           = c_fkkmako-ausdt
      i_bldat           = c_fkkmako-ausdt
      i_ausdt           = c_fkkmako-ausdt
      i_blart           = l_blart
      i_waers           = c_fkkmako-waers
      i_fikey           = _fikey
      i_xeibh           = space
      i_gpart           = c_fkkmako-gpart
      i_vkont           = c_fkkmako-vkont
      i_faedn           = c_fkkmako-ausdt                  " Note 1400307
      i_vzbis           = h_datum
      i_stakz           = stakz
      i_debcred         = l_debcred
      i_no_curr_convert = space
    IMPORTING
      x_fkkko           = c_fkkko
    TABLES
      x_fkkop           = t_fkkop
      x_fkkopk          = t_fkkopk
      x_fkkia           = t_fkkia
      x_fkkih           = t_fkkih
      y_fkkop           = i_fkkop
      e_message         = i_fimsg
    EXCEPTIONS
      error_message     = 1
      no_interest       = 2
      OTHERS            = 3.
  h_subrc = sy-subrc.
* Where-used for document source key 'dunning interest'
  IF 0 = 1. CALL FUNCTION 'FKK_HERKF_28'. ENDIF.

* Set all messages to type "success"/"additional info" for protocol
  LOOP AT i_fimsg INTO t_fimsg.
    t_fimsg-msgty = 'S'.
    t_fimsg-msgpr = '4'.
    APPEND t_fimsg.
  ENDLOOP.

* Handle differnt error levels of interest function module
  CASE h_subrc.
    WHEN 2.
      PERFORM message_append USING sy-msgid 'S' sy-msgno '2'
                                   sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
                                   '5'
                             CHANGING t_fimsg.
      APPEND t_fimsg.
      PERFORM message_append USING '>3' 'S' '776' '2'
                                   space space space space
                                   '5'
                             CHANGING t_fimsg.
      APPEND t_fimsg.
      IF 1 = 0. MESSAGE s776(>3). ENDIF.
    WHEN 1 OR 3.
* Folgende Meldung wird als zweite ins Protokoll geschrieben.
      PERFORM message_append USING sy-msgid 'S' sy-msgno space
                                   sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
                                   '5'
                             CHANGING t_fimsg.
      APPEND t_fimsg.
* Meldung, die zum Abbruch führt, kommt als erstes ins Protokoll.
      MESSAGE e319(>w).
    WHEN 0.
*     Determine sum of interst
      DATA l_interest_sum TYPE fkkmako-mintm.
      CLEAR l_interest_sum.
      LOOP AT t_fkkop ASSIGNING <fkkop>.
        ADD <fkkop>-betrw TO l_interest_sum.
      ENDLOOP.
*     Determine minimum amount for interest
      DATA l_min_int TYPE tfk047o-min_int.
      IF c_fkkmako-step IS INITIAL.
        READ TABLE lt_tfk047o WITH KEY mahnv = c_fkkmako-mahnv
                                       mahns = c_fkkmako-mahns
                                       waers = c_fkkmako-waers.
        IF sy-subrc = 0.
          l_min_int = lt_tfk047o-min_int.
        ELSE.
*         If no correct entry with currency found use no minimum limit
          CLEAR l_min_int.
        ENDIF.
      ELSE.
        READ TABLE lt_tfk047w WITH KEY step  = c_fkkmako-step
                                       waers = c_fkkmako-waers.
        IF sy-subrc = 0.
          l_min_int = lt_tfk047w-min_int.
        ELSE.
*         If no correct entry with currency found use no minimum limit
          CLEAR l_min_int.
        ENDIF.
      ENDIF.

*     Amount check
      IF l_interest_sum >= l_min_int.
        WRITE l_interest_sum TO h_btr
              LEFT-JUSTIFIED CURRENCY c_fkkmako-waers.
        PERFORM message_append USING '>W' 'S' '317' '4'
                                     h_btr c_fkkmako-waers
                                     space space '5'
                             CHANGING t_fimsg.
        APPEND t_fimsg.
        SET EXTENDED CHECK OFF.
        IF 1 = 0. MESSAGE s317(>w). ENDIF.
        SET EXTENDED CHECK ON.
*       Put total interest amount into dunning header
        c_fkkmako-mintm = l_interest_sum.
*       Handle differnt each posting types and give message
        CASE l_ipost.
          WHEN space.
*           Do not post interest
*           Drop interest lines
            REFRESH: t_fkkop, t_fkkopk.
            CLEAR c_fkkko.
            PERFORM message_append
                     USING '>3' 'S' '147' '2'
                            space space space space '5'
                     CHANGING t_fimsg.
            APPEND t_fimsg.
            SET EXTENDED CHECK OFF.
            IF 1 = 2. MESSAGE s147(>3).  ENDIF.
            SET EXTENDED CHECK ON.
          WHEN '1'.
*           Post as statistical interest
            IF l_applk <> 'V'.
              PERFORM message_append
                     USING '>3' 'S' '148' '2'
                           space space space space '5'
                     CHANGING t_fimsg.
              APPEND t_fimsg.
              SET EXTENDED CHECK OFF.
              IF 1 = 2. MESSAGE s148(>3).  ENDIF.
              SET EXTENDED CHECK ON.
            ENDIF.
          WHEN '2'.
*           Full booking of interest
            IF l_applk <> 'V'.
              PERFORM message_append
                       USING '>3' 'S' '149' '2'
                             space space space space '5'
                       CHANGING t_fimsg.
              APPEND t_fimsg.
              SET EXTENDED CHECK OFF.
              IF 1 = 2. MESSAGE s149(>3).  ENDIF.
              SET EXTENDED CHECK ON.
            ENDIF.
        ENDCASE.

      IF l_mimul = abap_true AND l_ipost <> space.
*-- Logic for multiple interest documents
        REFRESH lt_dunning_int.
        lv_multiple_int_groups = abap_false.
        PERFORM get_fields_for_post  CHANGING h_sort1  h_sort2  h_sort3  h_sort4
                                              h_sort5  h_sort6  h_sort7  h_sort8
                                              h_sort9  h_sort10 h_sort11 h_sort12
                                              h_sort13 h_sort14 h_sort15 h_sort16
                                              l_doc_for_group.
        IF l_doc_for_group = abap_true.
          SORT i_fkkop BY (h_sort1)  (h_sort2)  (h_sort3)  (h_sort4)
          (h_sort5)  (h_sort6)  (h_sort7)  (h_sort8)
          (h_sort9)  (h_sort10) (h_sort11) (h_sort12)
          (h_sort13) (h_sort14) (h_sort15) (h_sort16).

          lv_fkkop_total = LINES( i_fkkop ).
          READ TABLE i_fkkop ASSIGNING FIELD-SYMBOL(<ls_fkkop>) INDEX 1.
          MOVE-CORRESPONDING <ls_fkkop> TO ls_fkkgrintr_old.
          LOOP AT i_fkkop ASSIGNING <ls_fkkop>.
            MOVE-CORRESPONDING <ls_fkkop> TO ls_fkkgrintr_new.
            IF ls_fkkgrintr_new <> ls_fkkgrintr_old OR sy-tabix = lv_fkkop_total. "build interest doc if new group or end of table is reached.
              IF sy-tabix = lv_fkkop_total.
                IF ls_fkkgrintr_new <> ls_fkkgrintr_old. "if the last fkkop is a new group, an additional interest doc is needed
                  APPEND INITIAL LINE TO lt_dunning_int ASSIGNING <ls_dunning_int>.
                  CALL FUNCTION 'FKK_OPENITEM_POST_INTEREST_DOC'
                  EXPORTING
                    i_applk           = l_applk
                    i_herkf           = co_herkf_int_dunn
                    i_budat           = c_fkkmako-ausdt
                    i_bldat           = c_fkkmako-ausdt
                    i_ausdt           = c_fkkmako-ausdt
                    i_blart           = l_blart
                    i_waers           = c_fkkmako-waers
                    i_fikey           = _fikey
                    i_xeibh           = space
                    i_gpart           = c_fkkmako-gpart
                    i_vkont           = c_fkkmako-vkont
                    i_faedn           = c_fkkmako-ausdt
                    i_vzbis           = h_datum
                    i_stakz           = stakz
                    i_debcred         = l_debcred
                    i_no_curr_convert = space
                  IMPORTING
                    x_fkkko           = <ls_dunning_int>-fkkko
                  TABLES
                    x_fkkop           = <ls_dunning_int>-fkkop
                    x_fkkopk          = <ls_dunning_int>-fkkopk
                    x_fkkia           = <ls_dunning_int>-fkkia
                    x_fkkih           = <ls_dunning_int>-fkkih
                    y_fkkop           = lt_fkkop_of_group
                    e_message         = i_fimsg
                  EXCEPTIONS
                    error_message     = 1
                    no_interest       = 2
                    OTHERS            = 3.
                  h_subrc = sy-subrc.
* Where-used for document source key 'dunning interest'
                  IF 0 = 1. CALL FUNCTION 'FKK_HERKF_28'. ENDIF.
*-- Something went wrong
                  IF h_subrc <> 0.
                    CLEAR: <ls_dunning_int>.
                  ENDIF.
* Handle differnt error levels of interest function module
                  CASE h_subrc.
                  WHEN 2.
                    PERFORM message_append USING sy-msgid 'S' sy-msgno '2'
                          sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
                          '5'
                    CHANGING t_fimsg.
                    APPEND t_fimsg.
                    PERFORM message_append USING '>3' 'S' '776' '2'
                          space space space space
                          '5'
                    CHANGING t_fimsg.
                    APPEND t_fimsg.
                    IF 1 = 0. MESSAGE s776(>3). ENDIF.
                  WHEN 1 OR 3.
* Folgende Meldung wird als zweite ins Protokoll geschrieben.
                    PERFORM message_append USING sy-msgid 'S' sy-msgno space
                          sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
                          '5'
                    CHANGING t_fimsg.
                    APPEND t_fimsg.
* Meldung, die zum Abbruch führt, kommt als erstes ins Protokoll.
                    MESSAGE e319(>w).
                  ENDCASE.
                  lv_multiple_int_groups = abap_true.
                  REFRESH lt_fkkop_of_group.
                ENDIF.
                APPEND <ls_fkkop> TO lt_fkkop_of_group.
              ENDIF.

* if only a single interest doc is needed, the interest doc does not have to be built again
              IF lv_multiple_int_groups = abap_true OR sy-tabix < lv_fkkop_total.
                APPEND INITIAL LINE TO lt_dunning_int ASSIGNING <ls_dunning_int>.
                CALL FUNCTION 'FKK_OPENITEM_POST_INTEREST_DOC'
                EXPORTING
                  i_applk           = l_applk
                  i_herkf           = co_herkf_int_dunn
                  i_budat           = c_fkkmako-ausdt
                  i_bldat           = c_fkkmako-ausdt
                  i_ausdt           = c_fkkmako-ausdt
                  i_blart           = l_blart
                  i_waers           = c_fkkmako-waers
                  i_fikey           = _fikey
                  i_xeibh           = space
                  i_gpart           = c_fkkmako-gpart
                  i_vkont           = c_fkkmako-vkont
                  i_faedn           = c_fkkmako-ausdt
                  i_vzbis           = h_datum
                  i_stakz           = stakz
                  i_debcred         = l_debcred
                  i_no_curr_convert = space
                IMPORTING
                  x_fkkko           = <ls_dunning_int>-fkkko
                TABLES
                  x_fkkop           = <ls_dunning_int>-fkkop
                  x_fkkopk          = <ls_dunning_int>-fkkopk
                  x_fkkia           = <ls_dunning_int>-fkkia
                  x_fkkih           = <ls_dunning_int>-fkkih
                  y_fkkop           = lt_fkkop_of_group
                  e_message         = i_fimsg
                EXCEPTIONS
                  error_message     = 1
                  no_interest       = 2
                  OTHERS            = 3.
                h_subrc = sy-subrc.
* Where-used for document source key 'dunning interest'
                IF 0 = 1. CALL FUNCTION 'FKK_HERKF_28'. ENDIF.
*-- Something went wrong
                IF h_subrc <> 0.
                  CLEAR: <ls_dunning_int>.
                ENDIF.
* Handle differnt error levels of interest function module
                CASE h_subrc.
                WHEN 2.
                  PERFORM message_append USING sy-msgid 'S' sy-msgno '2'
                        sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
                        '5'
                  CHANGING t_fimsg.
                  APPEND t_fimsg.
                  PERFORM message_append USING '>3' 'S' '776' '2'
                        space space space space
                        '5'
                  CHANGING t_fimsg.
                  APPEND t_fimsg.
                  IF 1 = 0. MESSAGE s776(>3). ENDIF.
                WHEN 1 OR 3.
* Folgende Meldung wird als zweite ins Protokoll geschrieben.
                  PERFORM message_append USING sy-msgid 'S' sy-msgno space
                        sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
                        '5'
                  CHANGING t_fimsg.
                  APPEND t_fimsg.
* Meldung, die zum Abbruch führt, kommt als erstes ins Protokoll.
                  MESSAGE e319(>w).
                ENDCASE.
                lv_multiple_int_groups = abap_true.
                REFRESH lt_fkkop_of_group.
              ENDIF.
            ENDIF.
            APPEND <ls_fkkop> TO lt_fkkop_of_group.
            ls_fkkgrintr_old = ls_fkkgrintr_new.
          ENDLOOP.
          DELETE lt_dunning_int WHERE fkkko IS INITIAL.
        ENDIF.
        IF lv_multiple_int_groups = abap_false.
          "Only one interest doc is required, we do not have to calculate the interests again
          APPEND INITIAL LINE TO lt_dunning_int ASSIGNING <ls_dunning_int>.
          <ls_dunning_int>-fkkko  = c_fkkko.
          <ls_dunning_int>-fkkopk = t_fkkopk[].
          <ls_dunning_int>-fkkop  = t_fkkop[].
          <ls_dunning_int>-fkkia  = t_fkkia[].
          <ls_dunning_int>-fkkih  = t_fkkih[].
        ENDIF.
        CALL FUNCTION 'FKK_INTEREST_DOC_SET'
        EXPORTING
          it_dunning_int = lt_dunning_int.
        CLEAR c_fkkko.
        REFRESH: t_fkkop, t_fkkopk, t_fkkia, t_fkkih.
      ENDIF.
      ELSE.
*       Interest sum is not high enough
*       Set interest value in header to zero
        CLEAR c_fkkmako-mintm.
*       Drop interest document
        CLEAR c_fkkko.
        REFRESH t_fkkop.
        REFRESH t_fkkopk.
*       Give information message
        DATA: sum_text(15), int_text(15).
        WRITE l_interest_sum TO sum_text CURRENCY c_fkkmako-waers
              LEFT-JUSTIFIED.
        WRITE l_min_int      TO int_text CURRENCY c_fkkmako-waers
              LEFT-JUSTIFIED.
        PERFORM message_append
                USING     '>3' 'S' '350' '4'
                          sum_text int_text
                          c_fkkmako-waers  space '5'
                 CHANGING t_fimsg.
        APPEND t_fimsg.
*       Where-used for message
        SET EXTENDED CHECK OFF.
        IF 0 = 1. MESSAGE e350(>3). ENDIF.
        SET EXTENDED CHECK ON.
      ENDIF.
  ENDCASE.

ENDFUNCTION.

*&---------------------------------------------------------------------*
*&      Form  DETERMINE_DOC_TYPE_INTEREST
*&---------------------------------------------------------------------*
FORM determine_doc_type_interest TABLES i_fimsg STRUCTURE fimsg
                                 USING p_applk
                               CHANGING c_blart   LIKE tfk003-blart
                                        c_debcred LIKE rfki1-debcred
                                        c_mimul   TYPE mimul_kk.

  DATA l_tfk033d TYPE tfk033d.

  l_tfk033d-applk = p_applk.
  l_tfk033d-buber = '1085'.

  CALL FUNCTION 'FKK_ACCOUNT_DETERMINE'
    EXPORTING
      i_tfk033d           = l_tfk033d
    IMPORTING
      e_tfk033d           = l_tfk033d
    EXCEPTIONS
      error_in_input_data = 1
      nothing_found       = 2
      OTHERS              = 3.
  IF sy-subrc NE 0 OR l_tfk033d-fun01 IS INITIAL.
    IF sy-subrc = 2 OR l_tfk033d-fun01 IS INITIAL.
      PERFORM message_append USING '>W' 'E' '315' '1'
                                    space space space space '5'
                             CHANGING i_fimsg.
      APPEND i_fimsg.
      IF 1 = 0. MESSAGE s315(>w). ENDIF.
      EXIT.  " Exit from FORM determine_doc_type_interest
    ELSE.
      PERFORM message_append USING sy-msgid sy-msgty sy-msgno space
                                   sy-msgv1 sy-msgv2
                                   sy-msgv3 sy-msgv4 '5'
                             CHANGING i_fimsg.
      APPEND i_fimsg.
      EXIT.  " Exit from FORM determine_doc_type_interest
    ENDIF.
  ENDIF.
  IF 1 = 2. CALL FUNCTION 'FKK_ACCOUNT_DETERMINE_1085'. ENDIF.

  c_blart    = l_tfk033d-fun01.
  c_debcred  = l_tfk033d-fun05.
  c_mimul    = l_tfk033d-fun06.

  CALL FUNCTION 'FKK_BLART_CHECK'
    EXPORTING
      i_applk          = p_applk
      i_blart          = c_blart
      i_for_background = 'X'
    EXCEPTIONS
      error_message    = 1.
  IF sy-subrc NE 0.
    PERFORM message_append USING '>W' 'E' '316' '1'
                                 c_blart space space space '5'
                          CHANGING i_fimsg.
    APPEND i_fimsg.
    SET EXTENDED CHECK OFF.
    IF 1 = 0. MESSAGE s316(>w). ENDIF.
    SET EXTENDED CHECK ON.
    CLEAR c_blart.
  ENDIF.

ENDFORM.                               " DETERMINE_DOC_TYPE_INTEREST

 "Form  GET_FIELDS_FOR_POST
FORM get_fields_for_post  CHANGING p_sort1
                                   p_sort2
                                   p_sort3
                                   p_sort4
                                   p_sort5
                                   p_sort6
                                   p_sort7
                                   p_sort8
                                   p_sort9
                                   p_sort10
                                   p_sort11
                                   p_sort12
                                   p_sort13
                                   p_sort14
                                   p_sort15
                                   p_sort16
                                   p_doc_for_group.

  DATA: lt_fieldtab LIKE dfies OCCURS 0 WITH HEADER LINE.

  CALL FUNCTION 'GET_FIELDTAB'
    EXPORTING
      tabname             = 'FKKGRINTR'
      withtext            = ' '
    TABLES
      fieldtab            = lt_fieldtab
    EXCEPTIONS
      internal_error      = 1
      no_texts_found      = 2
      table_has_no_fields = 3
      table_not_activ     = 4
      OTHERS              = 5.
  IF sy-subrc NE 0.
    EXIT.
  ENDIF.

  DELETE lt_fieldtab WHERE fieldname EQ 'DUMMY'.

  LOOP AT lt_fieldtab.
    CASE sy-tabix.
      WHEN 1.
        p_sort1 = lt_fieldtab-fieldname.
      WHEN 2.
        p_sort2 = lt_fieldtab-fieldname.
      WHEN 3.
        p_sort3 = lt_fieldtab-fieldname.
      WHEN 4.
        p_sort4 = lt_fieldtab-fieldname.
      WHEN 5.
        p_sort5 = lt_fieldtab-fieldname.
      WHEN 6.
        p_sort6 = lt_fieldtab-fieldname.
      WHEN 7.
        p_sort7 = lt_fieldtab-fieldname.
      WHEN 8.
        p_sort8 = lt_fieldtab-fieldname.
      WHEN 9.
        p_sort9 = lt_fieldtab-fieldname.
      WHEN 10.
        p_sort10 = lt_fieldtab-fieldname.
      WHEN 11.
        p_sort11 = lt_fieldtab-fieldname.
      WHEN 12.
        p_sort12 = lt_fieldtab-fieldname.
      WHEN 13.
        p_sort13 = lt_fieldtab-fieldname.
      WHEN 14.
        p_sort14 = lt_fieldtab-fieldname.
      WHEN 15.
        p_sort15 = lt_fieldtab-fieldname.
      WHEN 16.
        p_sort16 = lt_fieldtab-fieldname.
    ENDCASE.
  ENDLOOP.
  IF sy-subrc EQ 0.
    p_doc_for_group = 'X'.
  ENDIF.

ENDFORM.                    " GET_FIELDS_FOR_POST
