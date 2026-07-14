FUNCTION fkk_get_bp_items_for_key.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(IT_KEYS) TYPE  FKK_DUNNING_BP_ITEM_KEY_T
*"  EXPORTING
*"     REFERENCE(ET_FKKOP) TYPE  FKKOP_T
*"  EXCEPTIONS
*"      ERROR
*"----------------------------------------------------------------------
  DATA:
    lv_count                    TYPE sydbcnt,
    ls_fkkop                    TYPE fkkop,
    lt_where                    TYPE STANDARD TABLE OF sdit_qry,
    lt_fkkop_sel                TYPE STANDARD TABLE OF fkkop,
    lt_fkkop_sel2               TYPE STANDARD TABLE OF fkkop,
    lt_fkkopw                   TYPE STANDARD TABLE OF fkkopw.
  FIELD-SYMBOLS:
    <fs_key>                    TYPE fkk_dunning_bp_item_key_s,
    <fs_where>                  TYPE sdit_qry,
    <fs_fkkop_sel>              TYPE fkkop,
    <fs_fkkopw>                 TYPE fkkopw.

  LOOP AT it_keys ASSIGNING <fs_key>.
    CALL FUNCTION 'FKK_BP_LINE_ITEMS_SELECT'
      EXPORTING
        i_opbel  = <fs_key>-opbel
        ix_opbel = 'X'
        i_opupw  = <fs_key>-opupw
        ix_opupw = 'X'
        i_opupk  = <fs_key>-opupk
        ix_opupk = 'X'
        i_opupz  = <fs_key>-opupz
        ix_opupz = 'X'
      IMPORTING
        e_count  = lv_count
      TABLES
        pt_fkkop = lt_fkkop_sel
      EXCEPTIONS
        OTHERS   = 2.
    IF sy-subrc <> 0.
      RAISE error.
    ENDIF.
    IF lv_count = 0.
      CALL FUNCTION 'FKK_BP_LINE_ITEMS_SELECT'
        EXPORTING
          i_opbel  = <fs_key>-opbel
          ix_opbel = 'X'
          i_opupk  = <fs_key>-opupk
          ix_opupk = 'X'
          i_opupz  = <fs_key>-opupz
          ix_opupz = 'X'
        IMPORTING
          e_count  = lv_count
        TABLES
          pt_fkkop = lt_fkkop_sel
        EXCEPTIONS
          OTHERS   = 2.
      IF sy-subrc <> 0.
        RAISE error.
      ENDIF.
      READ TABLE lt_fkkop_sel INTO ls_fkkop INDEX 1.
      CALL FUNCTION 'FKK_REPEAT_LINE_ITEMS_SELECT'
        EXPORTING
          i_opbel   = <fs_key>-opbel
          ix_opbel  = 'X'
          i_opupw   = <fs_key>-opupw
          ix_opupw  = 'X'
        IMPORTING
          e_count   = lv_count
        TABLES
          pt_fkkopw = lt_fkkopw
        EXCEPTIONS
          OTHERS    = 2.
      IF sy-subrc <> 0.
        RAISE error.
      ENDIF.
      LOOP AT lt_fkkopw ASSIGNING <fs_fkkopw>.
        MOVE-CORRESPONDING <fs_fkkopw> TO ls_fkkop.         "#EC ENHOK
        APPEND ls_fkkop TO et_fkkop.
      ENDLOOP.
    ELSE.
      APPEND LINES OF lt_fkkop_sel TO et_fkkop.

      WHILE NOT lt_fkkop_sel IS INITIAL.
        READ TABLE lt_fkkop_sel INDEX 1 ASSIGNING <fs_fkkop_sel>.
        FREE: lt_where.
        APPEND INITIAL LINE TO lt_where ASSIGNING <fs_where>.
        CONCATENATE <fs_where> 'OPUPZ > ''' <fs_key>-mopupz ''' AND' INTO <fs_where>.
        APPEND INITIAL LINE TO lt_where ASSIGNING <fs_where>.
        CONCATENATE <fs_where> 'ORUPZ = ''' <fs_fkkop_sel>-opupz '''' INTO <fs_where>.

        FREE lt_fkkop_sel2.
        CALL FUNCTION 'FKK_BP_LINE_ITEMS_SELECT'
          EXPORTING
            i_opbel     = <fs_key>-opbel
            ix_opbel    = 'X'
            i_opupw     = <fs_key>-opupw
            ix_opupw    = 'X'
            i_opupk     = <fs_key>-opupk
            ix_opupk    = 'X'
          IMPORTING
            e_count     = lv_count
          TABLES
            pt_fkkop    = lt_fkkop_sel2
            pt_wheretab = lt_where.
        IF sy-subrc <> 0.
          RAISE error.
        ENDIF.
        IF lv_count > 0.
          APPEND LINES OF lt_fkkop_sel2 TO et_fkkop.
          APPEND LINES OF lt_fkkop_sel2 TO lt_fkkop_sel.
        ENDIF.
        DELETE lt_fkkop_sel INDEX 1.
      ENDWHILE.
    ENDIF.
  ENDLOOP.
ENDFUNCTION.
