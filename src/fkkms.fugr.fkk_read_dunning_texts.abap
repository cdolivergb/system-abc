FUNCTION fkk_read_dunning_texts.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_MAHNV) TYPE  MAHNV_KK OPTIONAL
*"     REFERENCE(I_MAHNS) TYPE  MAHNS_KK OPTIONAL
*"     REFERENCE(I_MSTYP) TYPE  MSTYP_KK OPTIONAL
*"     REFERENCE(I_STRAT) TYPE  STRAT_CM_KK OPTIONAL
*"     REFERENCE(I_STEP) TYPE  STEP_CM_KK OPTIONAL
*"     REFERENCE(I_CHGTY) TYPE  CHGTY_KK OPTIONAL
*"  EXPORTING
*"     REFERENCE(E_MAHNV_TXT) TYPE  TFK047AT-MTEXT
*"     REFERENCE(E_MAHNV_LANGU) TYPE  SY-LANGU
*"     REFERENCE(E_MAHNS_TXT) TYPE  TFK047BT-MTEXT
*"     REFERENCE(E_MAHNS_LANGU) TYPE  SY-LANGU
*"     REFERENCE(E_MSTYP_TXT) TYPE  TFK047GT-MSTXT
*"     REFERENCE(E_MSTYP_LANGU) TYPE  SY-LANGU
*"     REFERENCE(E_STRAT_TXT) TYPE  TFK047XT-STRATTEXT
*"     REFERENCE(E_STRAT_LANGU) TYPE  SY-LANGU
*"     REFERENCE(E_STEP_TXT) TYPE  TFK047UT-STEPT
*"     REFERENCE(E_STEP_LANGU) TYPE  SY-LANGU
*"     REFERENCE(E_CHGTY_TXT) TYPE  TFK047HT-CHTXT
*"     REFERENCE(E_CHGTY_LANGU) TYPE  SY-LANGU
*"----------------------------------------------------------------------

* All texts are read with the system language.
* English is fallback language.

* If no text is found (SPACE texts are ignored)
* then also no language code is returned.

  CONSTANTS con_default_lang_english TYPE sy-langu VALUE 'E'.

  CLEAR: e_mahnv_langu, e_mahnv_txt, e_mahns_langu, e_mahnv_txt.
  CLEAR: e_mstyp_langu, e_mstyp_txt, e_strat_langu, e_strat_txt.
  CLEAR: e_step_langu,  e_step_txt,  e_chgty_langu, e_chgty_txt.

* Dunning procedure
  IF i_mahnv IS NOT INITIAL AND e_mahnv_txt IS REQUESTED.
    SELECT SINGLE mtext FROM tfk047at
                        INTO e_mahnv_txt
                        WHERE spras = sy-langu
                          AND mahnv = i_mahnv
                          AND mtext <> space.
    IF sy-subrc = 0.
      e_mahnv_langu = sy-langu.
    ELSEIF sy-langu <> con_default_lang_english.
      SELECT SINGLE mtext FROM tfk047at
                          INTO e_mahnv_txt
                          WHERE spras = con_default_lang_english
                            AND mahnv = i_mahnv
                            AND mtext <> space.
      IF sy-subrc = 0.
        e_mahnv_langu = con_default_lang_english.
      ENDIF.
    ENDIF.
  ENDIF.

* Dunning level
  IF i_mahns IS NOT INITIAL AND i_mahnv IS NOT INITIAL    AND
    e_mahns_txt IS REQUESTED.
    SELECT SINGLE mtext FROM tfk047bt
                        INTO e_mahns_txt
                        WHERE spras = sy-langu
                          AND mahnv = i_mahnv
                          AND mahns = i_mahns
                          AND mtext <> space.
    IF sy-subrc = 0.
      e_mahns_langu = sy-langu.
    ELSEIF sy-langu <> con_default_lang_english.
      SELECT SINGLE mtext FROM tfk047bt
                          INTO e_mahns_txt
                          WHERE spras = con_default_lang_english
                            AND mahnv = i_mahnv
                            AND mahns = i_mahns
                            AND mtext <> space.
      IF sy-subrc = 0.
        e_mahns_langu = con_default_lang_english.
      ENDIF.
    ENDIF.
  ENDIF.

* Dunning level type
  IF i_mstyp IS NOT INITIAL AND e_mstyp_txt IS REQUESTED.
    SELECT SINGLE mstxt FROM tfk047gt
                        INTO e_mstyp_txt
                        WHERE spras = sy-langu
                          AND mstyp = i_mstyp
                          AND mstxt <> space.
    IF sy-subrc = 0.
      e_mstyp_langu = sy-langu.
    ELSEIF sy-langu <> con_default_lang_english.
      SELECT SINGLE mstxt FROM tfk047gt
                          INTO e_mstyp_txt
                          WHERE spras = con_default_lang_english
                            AND mstyp = i_mstyp
                            AND mstxt <> space.
      IF sy-subrc = 0.
        e_mstyp_langu = con_default_lang_english.
      ENDIF.
    ENDIF.
  ENDIF.

* Dunning strategy
  IF i_strat IS NOT INITIAL AND e_strat_txt IS REQUESTED.
    SELECT SINGLE strattext FROM tfk047xt
                        INTO e_strat_txt
                        WHERE spras = sy-langu
                          AND strat = i_strat
                          AND strattext <> space.
    IF sy-subrc = 0.
      e_strat_langu = sy-langu.
    ELSEIF sy-langu <> con_default_lang_english.
      SELECT SINGLE strattext FROM tfk047xt
                          INTO e_strat_txt
                          WHERE spras = con_default_lang_english
                            AND strat = i_strat
                            AND strattext <> space.
      IF sy-subrc = 0.
        e_strat_langu = con_default_lang_english.
      ENDIF.
    ENDIF.
  ENDIF.

* Dunning step
  IF i_step IS NOT INITIAL AND e_step_txt IS REQUESTED.
    SELECT SINGLE stept FROM tfk047ut
                        INTO e_step_txt
                        WHERE spras = sy-langu
                          AND step = i_step
                          AND stept <> space.
    IF sy-subrc = 0.
      e_step_langu = sy-langu.
    ELSEIF sy-langu <> con_default_lang_english.
      SELECT SINGLE stept FROM tfk047ut
                          INTO e_step_txt
                          WHERE spras = con_default_lang_english
                            AND step = i_step
                            AND stept <> space.
      IF sy-subrc = 0.
        e_step_langu = con_default_lang_english.
      ENDIF.
    ENDIF.
  ENDIF.

* 'Charge type
  IF i_chgty IS NOT INITIAL AND e_chgty_txt IS REQUESTED.
    SELECT SINGLE chtxt FROM tfk047ht
                        INTO e_chgty_txt
                        WHERE spras = sy-langu
                          AND chgty = i_chgty
                          AND chtxt <> space.
    IF sy-subrc = 0.
      e_chgty_langu = sy-langu.
    ELSEIF sy-langu <> con_default_lang_english.
      SELECT SINGLE chtxt FROM tfk047ht
                          INTO e_chgty_txt
                          WHERE spras = con_default_lang_english
                            AND chgty = i_chgty
                            AND chtxt <> space.
      IF sy-subrc = 0.
        e_chgty_langu = con_default_lang_english.
      ENDIF.
    ENDIF.
  ENDIF.

ENDFUNCTION.
