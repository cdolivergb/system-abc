FUNCTION fkk_get_enhanced_dunactivities.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(IS_FKKMAKO) TYPE  FKKMAKO OPTIONAL
*"     REFERENCE(IT_FKKMAKO) TYPE  FKKMAKO_T OPTIONAL
*"  EXPORTING
*"     REFERENCE(ET_DUNACT_ENHANCED) TYPE  FKK_DUNACT_ENHANCED_T
*"----------------------------------------------------------------------

*------- refer to fkkmakt_tab instead of fkkmakt_t because the table
*        type fkkmakt_t belongs to an Insurance package
  DATA:
    lt_fkkmako          TYPE fkkmako_t,
    lt_fkkmakt          TYPE fkkmakt_tab,
    lt_fkkmactivities   TYPE fkkmactivities_t,
    lt_tfk047lt         TYPE TABLE OF tfk047lt,
    wa_dunact_enhanced  TYPE fkk_dunact_enhanced_s.

  FIELD-SYMBOLS:
    <fkkmakt>           TYPE fkkmakt,
    <fkkmactivities>    TYPE fkkmactivities,
    <dunact_enhanced>   TYPE fkk_dunact_enhanced_s,
    <tfk047lt>          TYPE tfk047lt.



  lt_fkkmako[] = it_fkkmako[].

  IF NOT is_fkkmako IS INITIAL.
    COLLECT is_fkkmako INTO lt_fkkmako.
  ENDIF.

  CHECK lines( lt_fkkmako ) > 0.


**********************************************************************
* select data from source databases
**********************************************************************

  SELECT * FROM fkkmakt
      INTO TABLE lt_fkkmakt
      FOR ALL ENTRIES IN lt_fkkmako
      WHERE laufd = lt_fkkmako-laufd
        AND laufi = lt_fkkmako-laufi
        AND gpart = lt_fkkmako-gpart
        AND vkont = lt_fkkmako-vkont
        AND mazae = lt_fkkmako-mazae.

  SELECT * FROM fkkmactivities
      INTO TABLE lt_fkkmactivities
      FOR ALL ENTRIES IN lt_fkkmako
      WHERE laufd = lt_fkkmako-laufd
        AND laufi = lt_fkkmako-laufi
        AND gpart = lt_fkkmako-gpart
        AND vkont = lt_fkkmako-vkont
        AND mazae = lt_fkkmako-mazae.




**********************************************************************
* merge database results
**********************************************************************

  CLEAR et_dunact_enhanced.

  LOOP AT lt_fkkmakt ASSIGNING <fkkmakt>.
    MOVE-CORRESPONDING <fkkmakt> TO wa_dunact_enhanced.
    APPEND wa_dunact_enhanced TO et_dunact_enhanced.
  ENDLOOP.


  LOOP AT lt_fkkmactivities ASSIGNING <fkkmactivities>.
    READ TABLE et_dunact_enhanced
        ASSIGNING <dunact_enhanced>
        WITH KEY laufd = <fkkmactivities>-laufd
                 laufi = <fkkmactivities>-laufi
                 gpart = <fkkmactivities>-gpart
                 vkont = <fkkmactivities>-vkont
                 mazae = <fkkmactivities>-mazae
                 akzae = <fkkmactivities>-akzae.

    IF sy-subrc = 0.
*     enhance existing entry
      MOVE-CORRESPONDING <fkkmactivities> TO <dunact_enhanced>.
    ELSE.
*     add new entry.
      CLEAR wa_dunact_enhanced.
      MOVE-CORRESPONDING <fkkmactivities> TO wa_dunact_enhanced.
      APPEND wa_dunact_enhanced TO et_dunact_enhanced.
    ENDIF.
  ENDLOOP.


  CHECK lines( et_dunact_enhanced ) > 0.



**********************************************************************
* finally, get all texts for empty ATEXT fields.
**********************************************************************

  SELECT * FROM tfk047lt
      INTO TABLE lt_tfk047lt
      WHERE spras = sy-langu.


  LOOP AT et_dunact_enhanced ASSIGNING <dunact_enhanced>
      WHERE atext IS INITIAL
        AND NOT ackey IS INITIAL.

    READ TABLE lt_tfk047lt
        ASSIGNING <tfk047lt>
        WITH KEY ackey = <dunact_enhanced>-ackey.

    IF sy-subrc = 0.
      <dunact_enhanced>-atext = <tfk047lt>-atext.
    ENDIF.
  ENDLOOP.
ENDFUNCTION.
