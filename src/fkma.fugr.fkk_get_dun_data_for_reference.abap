FUNCTION fkk_get_dun_data_for_reference.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(I_FKKOP) LIKE  FKKOP STRUCTURE  FKKOP
*"     VALUE(I_XDIALOG) LIKE  BOOLE-BOOLE OPTIONAL
*"     REFERENCE(I_XFETCH_FIRST) LIKE  BOOLE-BOOLE OPTIONAL
*"     REFERENCE(I_CHECK_OPSTA) TYPE  BOOLE-BOOLE OPTIONAL
*"     REFERENCE(I_READ_ARCHIVE) TYPE  BOOLE-BOOLE OPTIONAL
*"     REFERENCE(I_SORTED) TYPE  XFELD OPTIONAL
*"     REFERENCE(I_ARCH_PERF) TYPE  BOOLE-BOOLE OPTIONAL
*"  EXPORTING
*"     REFERENCE(E_FKKMAZE) LIKE  FKKMAZE STRUCTURE  FKKMAZE
*"     REFERENCE(E_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     REFERENCE(E_MAHNS) LIKE  FKKMAZE-MAHNS
*"     REFERENCE(E_MAHNN) LIKE  FKKMAZE-MAHNN
*"     REFERENCE(E_AUSDT) LIKE  FKKMAKO-AUSDT
*"     REFERENCE(E_MSTYP) LIKE  FKKMAZE-MSTYP
*"     REFERENCE(E_MAHNV) LIKE  FKKMAZE-MAHNV
*"     REFERENCE(E_STEP) TYPE  STEP_CM_KK
*"     REFERENCE(E_STRAT) TYPE  STRAT_CM_KK
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE OPTIONAL
*"  CHANGING
*"     REFERENCE(T_FKKMAZE_SORT) TYPE  FKKMAZE_SORT OPTIONAL
*"  EXCEPTIONS
*"      GPART_NOT_IN_HISTORY
*"      ITEM_NOT_IN_HISTORY
*"----------------------------------------------------------------------

* using internal data for t_fkkmaze
  DATA: it_fkkmaze       LIKE fkkmaze OCCURS 0 WITH HEADER LINE,
        last_line_number LIKE sy-tabix,
        l_sysubrc        TYPE sy-subrc,
        lt_fkkmako       TYPE TABLE OF fkkmako,
        lt_fkkmaze       TYPE TABLE OF fkkmaze.

* reload the dunning history before using it on user demand.
* activate later for performabce
  IF NOT i_xfetch_first IS INITIAL.
    CALL FUNCTION 'FKK_FETCH_DUNNING_HISTORY'
      EXPORTING
        i_gpart              = i_fkkop-gpart
        i_vkont              = i_fkkop-vkont
        i_sorted             = i_sorted                 " Note 2129902
      IMPORTING
        t_fkkmaze_sort       = t_fkkmaze_sort
      EXCEPTIONS
        gpart_not_in_history = 1
        OTHERS               = 2.
    IF sy-subrc = 1 AND i_read_archive IS INITIAL.
      MESSAGE e202 WITH i_fkkop-gpart RAISING gpart_not_in_history.
*       raise gpart_not_in_history.
    ENDIF.
  ENDIF.

  IF i_read_archive IS NOT INITIAL.
    CLEAR l_sysubrc.
    IF i_arch_perf IS INITIAL.
      "Read dunning information for the open item from archive.
    CALL FUNCTION 'FKK_GET_ARC_DUNN_FOR_DOC'
      EXPORTING
        i_opbel                   = i_fkkop-opbel
        i_gpart                   = i_fkkop-gpart               "Note 2047796
        i_vkont                   = i_fkkop-vkont               "Note 2047796
*         I_MAXREC                  = 0
      TABLES
        t_fkkmako                 = lt_fkkmako
        t_fkkmaze                 = lt_fkkmaze
      EXCEPTIONS
        no_entry_found            = 1
        no_infostructure_found    = 2
        no_selection_criteria     = 3
        field_missing_in_fieldcat = 4
        as_error                  = 5
        wrong_selection_criteria  = 6
        OTHERS                    = 7.
      l_sysubrc = sy-subrc.
    ELSE. "Note 2597581
      "FKK_GET_ARC_DUNN_FOR_DOC: dunning archive infostructure do not have OPBEL as crieria anyway
      "The above FM is also retreive all data base on GPART and VKONT everytime
      "We use buffer to save up on performance, but still need to filter by OPBEL
      "DRAFT CORRECTION
      CLEAR: lt_fkkmako[], lt_fkkmaze[].
      PERFORM get_archdata_dunn USING     i_fkkop-gpart
                                          i_fkkop-vkont
                                          i_fkkop-opbel
                                CHANGING  l_sysubrc
                                          lt_fkkmako[]
                                          lt_fkkmaze[].
    ENDIF.

    IF l_sysubrc <> 0.
      IF gt_fkkmako[] IS INITIAL.
        "No dunning history for GPART and no archived dunning notice for OPBEL
        MESSAGE e208 WITH i_fkkop-opbel RAISING item_not_in_history.
      ENDIF.
    ELSE.
      "Append lines from archive to dunning history tables
      APPEND LINES OF lt_fkkmako TO gt_fkkmako.
      APPEND LINES OF lt_fkkmaze TO gt_fkkmaze.
      "Sort tables according to sorting order of FKK_FETCH_DUNNING_HISTORY
      SORT gt_fkkmako BY ausdt DESCENDING mahns DESCENDING.
      SORT gt_fkkmaze BY ausdt DESCENDING mahns DESCENDING.
      IF i_sorted  =  'X'.
        t_fkkmaze_sort[] = gt_fkkmaze[].               " Note 2129902
      ENDIF.
    ENDIF.
  ENDIF.

* read the first entry for opbel in dunning history. the sort
* is descending by AUSDT therefore the result is the last
* dunning item

* init the dunning history header lines
  CLEAR gt_fkkmako.
  CLEAR gt_fkkmaze.
  DATA item_found TYPE xfeld.
  CLEAR item_found.

  CALL FUNCTION 'FKK_GET_PREVIOUS_DUNNING_LEVEL'
    EXPORTING
      i_fkkop           = i_fkkop
      i_sorted          = i_sorted                      " Note 2129902
      i_check_opsta     = i_check_opsta
      t_fkkmaze_sort    = t_fkkmaze_sort                " Note 2129902
    IMPORTING
      e_mahns           = e_mahns
      e_mahnn           = e_mahnn
      e_mstyp           = e_mstyp
      e_mahnd           = e_ausdt
      e_item_found      = item_found
      e_step_last       = e_step
      e_strat_last      = e_strat
    TABLES
      xt_fkkmaze        = gt_fkkmaze
      xt_fkkmako        = gt_fkkmako
    EXCEPTIONS
      parameter_missing = 1
      OTHERS            = 2.

  IF item_found = 'X'.
    e_mahnv = gt_fkkmaze-mahnv.
    LOOP AT gt_fkkmako
      WHERE laufd = gt_fkkmaze-laufd
        AND laufi = gt_fkkmaze-laufi
        AND gpart = gt_fkkmaze-gpart
        AND ( vkont = gt_fkkmaze-vkont OR
              vkont = space )
        AND mazae = gt_fkkmaze-mazae.
      IF e_ausdt IS INITIAL.
        e_ausdt = gt_fkkmako-ausdt.
      ENDIF.
      IF e_mahnv IS INITIAL.
        e_mahnv = gt_fkkmako-mahnv.
      ENDIF.
      IF e_mstyp IS INITIAL          AND
         e_mahnv EQ gt_fkkmako-mahnv AND
         e_mahns EQ gt_fkkmako-mahns.
        e_mstyp = gt_fkkmako-mstyp.
      ENDIF.
      EXIT.
    ENDLOOP.
  ENDIF.

* fill structures with complete dunning data
  e_fkkmaze = gt_fkkmaze.
  e_fkkmako = gt_fkkmako.

* error occured while reading history due to inconsistent history
  IF e_fkkmako IS INITIAL OR e_fkkmaze IS INITIAL.
    MESSAGE e208 WITH i_fkkop-opbel RAISING item_not_in_history.
*    raise item_not_in_history.
  ELSE.

* get dunning history for reference if requested or needed
    IF t_fkkmaze IS REQUESTED OR NOT i_xdialog = space.
      REFRESH it_fkkmaze.
      CLEAR last_line_number.
      LOOP AT gt_fkkmaze
        WHERE opbel = i_fkkop-opbel
          AND opupw = i_fkkop-opupw
          AND opupk = i_fkkop-opupk
          AND opupz = i_fkkop-opupz
          AND xinfo = space.
        it_fkkmaze = gt_fkkmaze.
        last_line_number = sy-tabix.
        APPEND it_fkkmaze.
      ENDLOOP.
      IF i_fkkop-opupz > '000'.
*       Now to the items which are not exactly with this OPUPZ
*       in the table but have been dunned before with a lower OPUPZ
*       (These must be further down in the table because it is sorted
*       by issue date.)
        LOOP AT gt_fkkmaze FROM last_line_number
          WHERE opbel = i_fkkop-opbel
            AND opupw = i_fkkop-opupw
            AND opupk = i_fkkop-opupk
            AND opupz < i_fkkop-opupz
            AND xinfo = space
            AND mbetm > i_fkkop-betrw
            AND mopupz < i_fkkop-opupz.
          it_fkkmaze = gt_fkkmaze.
          APPEND it_fkkmaze.
        ENDLOOP.
*       Brauche nicht zu sortieren, da gt_fkkmaze sortiert
*       ist und die Ursprungspositionen, aus denen die Teilposition
*       entstanden ist, nur früher gemahnt worden sein können als
*       die Teilposition selbst.
      ENDIF.
    ENDIF.
  ENDIF.

* excute event 0390
  PERFORM call_event_0390 TABLES    it_fkkmaze
                          USING     i_fkkop
                          CHANGING  i_xdialog
                                    e_fkkmaze e_fkkmako
                                    e_mahns e_mahnn e_ausdt.

* display dunning historie for that item
  IF NOT i_xdialog IS INITIAL.
    PERFORM disp_dun_data_for_reference TABLES it_fkkmaze
                                               gt_fkkmako
                                        USING  i_fkkop.

  ENDIF.

* fill t_fkkmaze if the parameter is requested
  IF t_fkkmaze IS REQUESTED.
    t_fkkmaze[] = it_fkkmaze[].
  ENDIF.

ENDFUNCTION.

FORM get_archdata_dunn USING    i_gpart       TYPE gpart_kk
                                i_vkont       TYPE vkont_kk
                                i_opbel       TYPE opbel_kk
                       CHANGING e_sysubrc     TYPE sy-subrc
                                et_fkkmako    TYPE tty_fkkmako
                                et_fkkmaze    TYPE tty_fkkmaze.

  DATA: lt_fkkmako       TYPE TABLE OF fkkmako,
        lt_fkkmaze       TYPE TABLE OF fkkmaze,
        ls_arc_dunn      TYPE ty_arc_dunn,
        l_notfound       TYPE char1.

  STATICS: lt_arc_dunn TYPE tty_arc_dunn.

  CLEAR: e_sysubrc, lt_fkkmako[], lt_fkkmaze[].

  "Do not access archive every single time
  "Check if there's similar access before based on gpart/vkont
  IF lt_arc_dunn[] IS NOT INITIAL.
    READ TABLE lt_arc_dunn INTO ls_arc_dunn
                           WITH KEY gpart = i_gpart
                                    vkont = i_vkont.
    IF sy-subrc EQ 0.
      CLEAR: et_fkkmako[], et_fkkmako[].
      PERFORM filter_dunn_opbel USING    ls_arc_dunn
                                         i_opbel
                                CHANGING et_fkkmako[]
                                         et_fkkmaze[].
      IF et_fkkmaze[] IS INITIAL .
        e_sysubrc = 4.
      ENDIF.
    ELSE.
      "gpart/vkont dunn arch was not access yet, access call FKK_GET_ARC_DUNN below
      l_notfound = 'X'.
    ENDIF.
  ENDIF.

  CHECK l_notfound IS NOT INITIAL OR lt_arc_dunn[] IS INITIAL.

  "Get the dunn archive data based on gpart/vkont
  CALL FUNCTION 'FKK_GET_ARC_DUNN'
    EXPORTING
      I_GPART                         = i_gpart
      I_VKONT                         = i_vkont
    CHANGING
      T_FKKMAKO                       = lt_fkkmako
      T_FKKMAZE                       = lt_fkkmaze
    EXCEPTIONS
      NO_ENTRY_FOUND                  = 1
      NO_INFOSTRUCTURE_FOUND          = 2
      NO_SELECTION_CRITERIA           = 3
      FIELD_MISSING_IN_FIELDCAT       = 4
      AS_ERROR                        = 5
      WRONG_SELECTION_CRITERIA        = 6
      error_message                   = 7
      OTHERS                          = 8.
    IF sy-subrc NE 0.
      e_sysubrc = 4.
    ENDIF.
    "Regardless if something was found form archive or not,
    "we still need to register the result that we have access arch
    "so as not to call archive again & again
    ls_arc_dunn-gpart       = i_gpart.
    ls_arc_dunn-vkont       = i_vkont.
    ls_arc_dunn-tfkkmako[]  = lt_fkkmako[].
    ls_arc_dunn-tfkkmaze[]  = lt_fkkmaze[].
    APPEND ls_arc_dunn TO lt_arc_dunn.

    READ TABLE lt_arc_dunn INTO ls_arc_dunn
                           WITH KEY gpart = i_gpart
                                    vkont = i_vkont.
    IF sy-subrc EQ 0.
      CLEAR: et_fkkmako[], et_fkkmako[].
      PERFORM filter_dunn_opbel USING    ls_arc_dunn
                                         i_opbel
                                CHANGING et_fkkmako[]
                                         et_fkkmaze[].
      IF et_fkkmaze[] IS INITIAL .
        e_sysubrc = 4.
      ENDIF.
    ENDIF.

ENDFORM.
FORM filter_dunn_opbel USING    is_arc_dunn TYPE ty_arc_dunn
                                i_opbel     TYPE opbel_kk
                       CHANGING et_fkkmako  TYPE tty_fkkmako
                                et_fkkmaze  TYPE tty_fkkmaze.

  DATA: ls_fkkmaze      LIKE fkkmaze,
        ls_fkkmako      LIKE fkkmako,
        lt_fkkmaze_tmp  TYPE TABLE OF fkkmaze.


  CHECK i_opbel IS NOT INITIAL AND is_arc_dunn-tfkkmaze[] IS NOT INITIAL.
  "Picking up only the OPBEL that interest us
  " FKKMAZE
  LOOP AT is_arc_dunn-tfkkmaze INTO ls_fkkmaze
                               WHERE opbel EQ i_opbel.
    APPEND ls_fkkmaze TO et_fkkmaze.
  ENDLOOP.

  " FKKMAKO
  IF et_fkkmaze[] IS NOT INITIAL.
    lt_fkkmaze_tmp[] = et_fkkmaze[].
    SORT lt_fkkmaze_tmp[] BY laufd laufi gpart vkont mazae.
    DELETE ADJACENT DUPLICATES FROM lt_fkkmaze_tmp COMPARING laufd laufi gpart vkont mazae.
    LOOP AT is_arc_dunn-tfkkmako INTO ls_fkkmako.
      CLEAR ls_fkkmaze.
      READ TABLE lt_fkkmaze_tmp INTO ls_fkkmaze
                                WITH KEY laufd = ls_fkkmako-laufd
                                         laufi = ls_fkkmako-laufi
                                         gpart = ls_fkkmako-gpart
                                         vkont = ls_fkkmako-vkont
                                         mazae = ls_fkkmako-mazae
                                BINARY SEARCH TRANSPORTING NO FIELDS.
      IF sy-subrc EQ 0.
        APPEND ls_fkkmako TO et_fkkmako.
      ENDIF.
    ENDLOOP.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CALL_EVENT_0390
*&---------------------------------------------------------------------*
FORM call_event_0390 TABLES   t_fkkmaze STRUCTURE fkkmaze
                     USING    i_fkkop   LIKE fkkop
                     CHANGING e_xdialog LIKE boole-boole
                              e_fkkmaze LIKE fkkmaze
                              e_fkkmako LIKE fkkmako
                              e_mahns   LIKE fkkmaze-mahns
                              e_mahnn   LIKE fkkmaze-mahnn
                              e_ausdt   LIKE fkkmako-ausdt.
* declaration
  DATA: h_applk  LIKE fkkko-applk,
        t_fbstab LIKE tfkfbc OCCURS 1 WITH HEADER LINE.

  CALL FUNCTION 'FKK_GET_APPLICATION'
    IMPORTING
      e_applk = h_applk
    EXCEPTIONS
      OTHERS  = 0.

  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_applk       = h_applk
      i_fbeve       = '0390'
    TABLES
      t_fbstab      = t_fbstab
    EXCEPTIONS
      error_message = 1
      OTHERS        = 2.
  IF sy-subrc <> 0.
    MESSAGE e209 WITH '0390'.
  ENDIF.
  LOOP AT t_fbstab.
    CALL FUNCTION t_fbstab-funcc
      EXPORTING
        i_fkkop   = i_fkkop
      TABLES
        t_fkkmaze = t_fkkmaze
      CHANGING
        e_xdialog = e_xdialog
        e_fkkmaze = e_fkkmaze
        e_fkkmako = e_fkkmako
        e_mahns   = e_mahns
        e_mahnn   = e_mahnn
        e_ausdt   = e_ausdt
      EXCEPTIONS
        OTHERS    = 0.
  ENDLOOP.

  SET EXTENDED CHECK OFF.
  IF 1 = 0. CALL FUNCTION 'FKK_SAMPLE_0390'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                               " CALL_EVENT_0390
