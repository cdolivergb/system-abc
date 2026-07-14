FUNCTION fkk_reverse_dunning_data.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_LAUFD) LIKE  FKKMAKO-LAUFD
*"     REFERENCE(I_LAUFI) LIKE  FKKMAKO-LAUFI
*"     REFERENCE(I_GPART) LIKE  FKKMAKO-GPART
*"     REFERENCE(I_VKONT) LIKE  FKKMAKO-VKONT
*"     REFERENCE(I_MAZAE) LIKE  FKKMAKO-MAZAE
*"     REFERENCE(I_SET_MDRKD) TYPE  XFELD OPTIONAL
*"  EXCEPTIONS
*"      NOT_FOUND
*"----------------------------------------------------------------------

* Declarations
  DATA l_fkkmako_to_be_reversed TYPE fkkmako.
  DATA l_fkkmaze_to_be_reversed TYPE fkkmaze.
  DATA l_mdrkd TYPE mdrkd_kk.
  STATICS t_fbstab_0399 LIKE tfkfbc OCCURS 0 WITH HEADER LINE.
  STATICS l_applk TYPE applk_kk.

  IF NOT i_set_mdrkd IS INITIAL.
*   Revesal of not released dunning headers sets print date
    MOVE '99991231' TO l_mdrkd.
  ENDIF.

* Call the event 0399 for customer specific change documents for the
* dunning history
  READ TABLE t_fbstab_0399 INDEX 1.
  IF sy-subrc NE 0.
    IF l_applk IS INITIAL.
      CALL FUNCTION 'FKK_GET_APPLICATION'
        IMPORTING
          e_applk = l_applk
        EXCEPTIONS
          OTHERS  = 0.
    ENDIF.
    CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
      EXPORTING
        i_fbeve  = '0399'
        i_applk  = l_applk
      TABLES
        t_fbstab = t_fbstab_0399
      EXCEPTIONS
        OTHERS   = 0.
  ENDIF.

* Call event 0399 for update on dunning header
  LOOP AT t_fbstab_0399.
    CALL FUNCTION t_fbstab_0399-funcc
      EXPORTING
        i_laufd_header_reversed = i_laufd
        i_laufi_header_reversed = i_laufi
        i_gpart_header_reversed = i_gpart
        i_vkont_header_reversed = i_vkont
        i_mazae_header_reversed = i_mazae.
  ENDLOOP.
* Where-used list
  SET EXTENDED CHECK OFF.
  IF 1 = 0.  CALL FUNCTION 'FKK_SAMPLE_0399'. ENDIF.
  SET EXTENDED CHECK ON.
* Set revesal indicator in the dunning header on the data base
  l_fkkmako_to_be_reversed-laufd = i_laufd.
  l_fkkmako_to_be_reversed-laufi = i_laufi.
  l_fkkmako_to_be_reversed-gpart = i_gpart.
  l_fkkmako_to_be_reversed-vkont = i_vkont.
  l_fkkmako_to_be_reversed-mazae = i_mazae.
  l_fkkmako_to_be_reversed-mdrkd = l_mdrkd.
  APPEND l_fkkmako_to_be_reversed TO gt_fkkmako_to_be_reversed.
* Set the reversal indicator on the data base
  PERFORM update_database_set_xmsto ON COMMIT.
* Old version: do the update directly
*  UPDATE fkkmako SET xmsto = 'X'
*         WHERE laufd = i_laufd   AND laufi = i_laufi
*           AND gpart = i_gpart   AND vkont = i_vkont
*           AND mazae = i_mazae.
*  IF sy-subrc NE 0.
*    RAISE not_found.
*  ENDIF.
  IF i_vkont IS INITIAL.
*   Call event 0399 for update on dunning lines (VKONT unspecific)
    LOOP AT t_fbstab_0399.
      CALL FUNCTION t_fbstab_0399-funcc
        EXPORTING
          i_laufd_lines_reversed = i_laufd
          i_laufi_lines_reversed = i_laufi
          i_gpart_lines_reversed = i_gpart
          i_mazae_lines_reversed = i_mazae.
    ENDLOOP.
*   Where-used list
    SET EXTENDED CHECK OFF.
    IF 1 = 0.  CALL FUNCTION 'FKK_SAMPLE_0399'. ENDIF.
    SET EXTENDED CHECK ON.
*   Database update on dunning lines
    l_fkkmaze_to_be_reversed-laufd = i_laufd.
    l_fkkmaze_to_be_reversed-laufi = i_laufi.
    l_fkkmaze_to_be_reversed-gpart = i_gpart.
    CLEAR l_fkkmaze_to_be_reversed-vkont.
    l_fkkmaze_to_be_reversed-mazae = i_mazae.
    l_fkkmaze_to_be_reversed-mdrkd = l_mdrkd.
*   Special table for lines of dunning notice without VKONT
    APPEND l_fkkmaze_to_be_reversed TO gt_fkkmaze_0_to_be_reversed.
*   The perfom on commit has already been called above
*   Old version was a direct update:
*    UPDATE fkkmaze SET xmsto = 'X'
*           WHERE laufd = i_laufd    AND laufi = i_laufi
*             AND gpart = i_gpart    AND mazae = i_mazae.
*    IF sy-subrc NE 0.
**     Do not make a problem if no line exists!
**      RAISE not_found.
*    ENDIF.
  ELSE.
*   Call event 0399 for update on dunning lines (specific VKONT)
    LOOP AT t_fbstab_0399.
      CALL FUNCTION t_fbstab_0399-funcc
        EXPORTING
          i_laufd_lines_reversed = i_laufd
          i_laufi_lines_reversed = i_laufi
          i_gpart_lines_reversed = i_gpart
          i_vkont_lines_reversed = i_vkont
          i_mazae_lines_reversed = i_mazae.
    ENDLOOP.
*   Where-used list
    SET EXTENDED CHECK OFF.
    IF 1 = 0.  CALL FUNCTION 'FKK_SAMPLE_0399'. ENDIF.
    SET EXTENDED CHECK ON.
*   Database update on dunning lines
    l_fkkmaze_to_be_reversed-laufd = i_laufd.
    l_fkkmaze_to_be_reversed-laufi = i_laufi.
    l_fkkmaze_to_be_reversed-gpart = i_gpart.
    l_fkkmaze_to_be_reversed-vkont = i_vkont.
    l_fkkmaze_to_be_reversed-mazae = i_mazae.
    l_fkkmaze_to_be_reversed-mdrkd = l_mdrkd.
*   Special table for lines of dunning notice without VKONT
    APPEND l_fkkmaze_to_be_reversed TO gt_fkkmaze_to_be_reversed.
*   The perfom on commit has already been called above
*    UPDATE fkkmaze SET xmsto = 'X'
*           WHERE laufd = i_laufd    AND laufi = i_laufi
*             AND gpart = i_gpart    AND vkont = i_vkont
*             AND mazae = i_mazae.
*    IF sy-subrc NE 0.
**     Do not make a problem if no line exists!
**      RAISE not_found.
*    ENDIF.
  ENDIF.


ENDFUNCTION.

*&---------------------------------------------------------------------*
*&      Form  update_database_set_xmsto
*&---------------------------------------------------------------------*
FORM update_database_set_xmsto.

  FIELD-SYMBOLS : <l_fkkmako> TYPE fkkmako,
                  <l_fkkmaze> TYPE fkkmaze.



  DATA lt_fkkmako_without_mdrkd LIKE gt_fkkmako_to_be_reversed.
  DATA lt_fkkmako_with_mdrkd LIKE gt_fkkmako_to_be_reversed.
  DATA lt_fkkmako_update LIKE gt_fkkmako_to_be_reversed.
  DATA lt_fkkmako_update_with_mdrkd LIKE gt_fkkmako_to_be_reversed.
  DATA lv_fkkmako_with_mdrkd TYPE fkkmako.

  DATA lt_fkkmaze_without_mdrkd LIKE gt_fkkmaze_to_be_reversed.
  DATA lt_fkkmaze_with_mdrkd LIKE gt_fkkmaze_to_be_reversed.
  DATA lt_fkkmaze_update LIKE gt_fkkmaze_to_be_reversed.
  DATA lt_fkkmaze_update_with_mdrkd LIKE gt_fkkmaze_to_be_reversed.
  DATA lv_fkkmaze_with_mdrkd TYPE fkkmaze.

  DATA lt_fkkmaze_0_without_mdrkd LIKE gt_fkkmaze_0_to_be_reversed.
  DATA lt_fkkmaze_0_with_mdrkd LIKE gt_fkkmaze_0_to_be_reversed.
  DATA lt_fkkmaze_0_update LIKE gt_fkkmaze_0_to_be_reversed.
  DATA lt_fkkmaze_0_update_with_mdrkd LIKE gt_fkkmaze_0_to_be_reversed.
  DATA lv_fkkmaze_0_with_mdrkd TYPE fkkmaze.

* Set reversal indicator into dunning headers
  LOOP AT gt_fkkmako_to_be_reversed ASSIGNING <l_fkkmako>.
    IF <l_fkkmako>-mdrkd IS INITIAL.
      APPEND  <l_fkkmako> to lt_fkkmako_without_mdrkd.
    ELSE.
      APPEND  <l_fkkmako> to lt_fkkmako_with_mdrkd.
    ENDIF.
  ENDLOOP.
  if lt_fkkmako_without_mdrkd is not INITIAL.
    select * into TABLE lt_fkkmako_update
        FROM fkkmako
        FOR ALL ENTRIES IN lt_fkkmako_without_mdrkd
        WHERE laufd = lt_fkkmako_without_mdrkd-laufd   AND laufi = lt_fkkmako_without_mdrkd-laufi
          AND gpart = lt_fkkmako_without_mdrkd-gpart   AND vkont = lt_fkkmako_without_mdrkd-vkont
          AND mazae = lt_fkkmako_without_mdrkd-mazae.

    LOOP AT lt_fkkmako_update ASSIGNING <l_fkkmako>.
      <l_fkkmako>-xmsto = 'X'.
    ENDLOOP.

    UPDATE fkkmako  FROM table  lt_fkkmako_update.
  ENDIF.

  if lt_fkkmako_with_mdrkd is not INITIAL.
    select * into TABLE lt_fkkmako_update_with_mdrkd
        FROM fkkmako
        FOR ALL ENTRIES IN  lt_fkkmako_with_mdrkd
        WHERE laufd = lt_fkkmako_with_mdrkd-laufd   AND laufi = lt_fkkmako_with_mdrkd-laufi
          AND gpart = lt_fkkmako_with_mdrkd-gpart   AND vkont = lt_fkkmako_with_mdrkd-vkont
          AND mazae = lt_fkkmako_with_mdrkd-mazae.

    SORT lt_fkkmako_with_mdrkd by laufd laufi gpart vkont mazae.
    LOOP AT lt_fkkmako_update_with_mdrkd ASSIGNING <l_fkkmako>.
      READ TABLE lt_fkkmako_with_mdrkd INTO lv_fkkmako_with_mdrkd WITH KEY
          laufd = <l_fkkmako>-laufd   laufi = <l_fkkmako>-laufi
          gpart = <l_fkkmako>-gpart    vkont = <l_fkkmako>-vkont
          mazae = <l_fkkmako>-mazae BINARY SEARCH.
      IF sy-subrc = 0.
        <l_fkkmako>-xmsto = 'X'.
        <l_fkkmako>-mdrkd = lv_fkkmako_with_mdrkd-MDRKD.
      ENDIF.
    ENDLOOP.

    UPDATE fkkmako  FROM table  lt_fkkmako_update_with_mdrkd.
  ENDIF.
  REFRESH gt_fkkmako_to_be_reversed.

* Set reversal indicator into dunning lines
  LOOP AT gt_fkkmaze_to_be_reversed ASSIGNING <l_fkkmaze>.
    IF <l_fkkmaze>-mdrkd IS INITIAL.
      APPEND  <l_fkkmaze> to lt_fkkmaze_without_mdrkd.
    ELSE.
      APPEND  <l_fkkmaze> to lt_fkkmaze_with_mdrkd.
    ENDIF.
  ENDLOOP.
  if lt_fkkmaze_without_mdrkd is not INITIAL.
    select * into TABLE lt_fkkmaze_update
        FROM fkkmaze
        FOR ALL ENTRIES IN lt_fkkmaze_without_mdrkd
        WHERE laufd = lt_fkkmaze_without_mdrkd-laufd   AND laufi = lt_fkkmaze_without_mdrkd-laufi
          AND gpart = lt_fkkmaze_without_mdrkd-gpart   AND vkont = lt_fkkmaze_without_mdrkd-vkont
          AND mazae = lt_fkkmaze_without_mdrkd-mazae.

    LOOP AT lt_fkkmaze_update ASSIGNING <l_fkkmaze>.
      <l_fkkmaze>-xmsto = 'X'.
    ENDLOOP.

    UPDATE fkkmaze  FROM table  lt_fkkmaze_update.
  ENDIF.

  if lt_fkkmaze_with_mdrkd is not INITIAL.
    select * into TABLE lt_fkkmaze_update_with_mdrkd
        FROM fkkmaze
        FOR ALL ENTRIES IN  lt_fkkmaze_with_mdrkd
        WHERE laufd = lt_fkkmaze_with_mdrkd-laufd   AND laufi = lt_fkkmaze_with_mdrkd-laufi
          AND gpart = lt_fkkmaze_with_mdrkd-gpart   AND vkont = lt_fkkmaze_with_mdrkd-vkont
          AND mazae = lt_fkkmaze_with_mdrkd-mazae.

    SORT lt_fkkmaze_with_mdrkd by laufd laufi gpart vkont mazae.
    LOOP AT lt_fkkmaze_update_with_mdrkd ASSIGNING <l_fkkmaze>.
      READ TABLE lt_fkkmaze_with_mdrkd INTO lv_fkkmaze_with_mdrkd WITH KEY
          laufd = <l_fkkmaze>-laufd   laufi = <l_fkkmaze>-laufi
          gpart = <l_fkkmaze>-gpart    vkont = <l_fkkmaze>-vkont
          mazae = <l_fkkmaze>-mazae BINARY SEARCH.
      IF sy-subrc = 0.
        <l_fkkmaze>-xmsto = 'X'.
        <l_fkkmaze>-mdrkd = lv_fkkmaze_with_mdrkd-MDRKD.
      ENDIF.
    ENDLOOP.

    UPDATE fkkmaze  FROM table  lt_fkkmaze_update_with_mdrkd.
  ENDIF.
  REFRESH gt_fkkmaze_to_be_reversed.

** Set reversal indicator into dunning lines from headers without VKONT
  LOOP AT gt_fkkmaze_0_to_be_reversed ASSIGNING <l_fkkmaze>.
    IF <l_fkkmaze>-mdrkd IS INITIAL.
      APPEND  <l_fkkmaze> to lt_fkkmaze_0_without_mdrkd.
    ELSE.
      APPEND  <l_fkkmaze> to lt_fkkmaze_0_with_mdrkd.
    ENDIF.
  ENDLOOP.
  if lt_fkkmaze_0_without_mdrkd is not INITIAL.
    select * into TABLE lt_fkkmaze_0_update
        FROM fkkmaze
        FOR ALL ENTRIES IN lt_fkkmaze_0_without_mdrkd
        WHERE laufd = lt_fkkmaze_0_without_mdrkd-laufd   AND laufi = lt_fkkmaze_0_without_mdrkd-laufi
          AND gpart = lt_fkkmaze_0_without_mdrkd-gpart   AND mazae = lt_fkkmaze_0_without_mdrkd-mazae.

    LOOP AT lt_fkkmaze_0_update ASSIGNING <l_fkkmaze>.
      <l_fkkmaze>-xmsto = 'X'.
    ENDLOOP.

    UPDATE fkkmaze  FROM table  lt_fkkmaze_0_update.
  ENDIF.

  if lt_fkkmaze_0_with_mdrkd is not INITIAL.
    select * into TABLE lt_fkkmaze_0_update_with_mdrkd
        FROM fkkmaze
        FOR ALL ENTRIES IN  lt_fkkmaze_0_with_mdrkd
        WHERE laufd = lt_fkkmaze_0_with_mdrkd-laufd   AND laufi = lt_fkkmaze_0_with_mdrkd-laufi
          AND gpart = lt_fkkmaze_0_with_mdrkd-gpart   AND mazae = lt_fkkmaze_0_with_mdrkd-mazae.

    SORT lt_fkkmaze_0_with_mdrkd by laufd laufi gpart vkont mazae.
    LOOP AT lt_fkkmaze_0_update_with_mdrkd ASSIGNING <l_fkkmaze>.
      READ TABLE lt_fkkmaze_0_with_mdrkd INTO lv_fkkmaze_0_with_mdrkd WITH KEY
          laufd = <l_fkkmaze>-laufd   laufi = <l_fkkmaze>-laufi
          gpart = <l_fkkmaze>-gpart    vkont = <l_fkkmaze>-vkont
          mazae = <l_fkkmaze>-mazae BINARY SEARCH.
      IF sy-subrc = 0.
        <l_fkkmaze>-xmsto = 'X'.
        <l_fkkmaze>-mdrkd = lv_fkkmaze_0_with_mdrkd-MDRKD.
      ENDIF.
    ENDLOOP.

    UPDATE fkkmaze  FROM table  lt_fkkmaze_0_update_with_mdrkd.
  ENDIF.
  REFRESH gt_fkkmaze_0_to_be_reversed.
ENDFORM.                    " update_database_set_xmsto
