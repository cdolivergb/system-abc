*-------------------------------------------------------------------
***INCLUDE LFKMAFD0 .
*-------------------------------------------------------------------
*&---------------------------------------------------------------------*
*&      Form  DISP_DUN_DATA_FOR_REFERENCE
*&---------------------------------------------------------------------*
*       Zeigt die Mahnhistorie zu einem Beleg an                       *
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM disp_dun_data_for_reference TABLES t_fkkmaze STRUCTURE fkkmaze
                                        i_fkkmako  STRUCTURE fkkmako
                                 USING  i_fkkop   LIKE fkkop.
* declaration
  DATA: char60(60) TYPE c.

* local data of F4 Processing.
  DATA: BEGIN OF field_lauf,
           laufd LIKE fkkmahnv-laufd,
           laufi LIKE fkkmahnv-laufi,
           mahnv LIKE fkkmaze-mahnv,
           mahns LIKE fkkmaze-mahns,
           mstyp LIKE fkkmaze-mstyp,
           mahnn LIKE fkkmaze-mahnn,
           ausdt LIKE fkkmako-ausdt,
           strat LIKE fkkmako-strat,
           step  LIKE fkkmako-step,
        END OF field_lauf,
        tab_lauf LIKE field_lauf OCCURS 50 WITH HEADER LINE.

* fill local table with dunning data
  REFRESH tab_lauf.
  LOOP AT t_fkkmaze.
    MOVE-CORRESPONDING t_fkkmaze TO tab_lauf.               "#EC ENHOK
    READ TABLE i_fkkmako WITH KEY laufd = t_fkkmaze-laufd
                              laufi = t_fkkmaze-laufi
                              gpart = t_fkkmaze-gpart
                              vkont = t_fkkmaze-vkont
                              mazae = t_fkkmaze-mazae.
    IF sy-subrc <> 0.
      READ TABLE i_fkkmako WITH KEY laufd = t_fkkmaze-laufd
                                    laufi = t_fkkmaze-laufi
                                    gpart = t_fkkmaze-gpart
                                    vkont = space
                                    mazae = t_fkkmaze-mazae.
    ENDIF.
    IF tab_lauf-mahnv IS INITIAL.
      tab_lauf-mahnv = i_fkkmako-mahnv.
    ENDIF.
    IF tab_lauf-ausdt IS INITIAL.
      tab_lauf-ausdt = i_fkkmako-ausdt.
    ENDIF.
    IF tab_lauf-mstyp IS INITIAL         AND
       tab_lauf-mahnv EQ i_fkkmako-mahnv AND
       tab_lauf-mahns EQ i_fkkmako-mahns.
      tab_lauf-mstyp = i_fkkmako-mstyp.
    ENDIF.
    IF tab_lauf-mahnv IS INITIAL.
      MOVE i_fkkmako-step  TO tab_lauf-step.
      MOVE i_fkkmako-strat TO tab_lauf-strat.
    ENDIF.
    APPEND tab_lauf.
  ENDLOOP.

  char60 = text-215.
  REPLACE '&' WITH i_fkkop-opbel INTO char60.


  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      retfield        = 'LAUFD'
      window_title    = char60
      value_org       = 'S'
    TABLES
      value_tab       = tab_lauf
    EXCEPTIONS
      parameter_error = 1
      no_values_found = 2
      OTHERS          = 3.

ENDFORM.                               " DISP_DUN_DATA_FOR_REFERENCE
