FUNCTION FKK_DUNNING_GPART_TEXT.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FKKMAKO_PLUS) TYPE  FKKMAKO_PLUS
*"  EXPORTING
*"     REFERENCE(E_TXT1GP) TYPE  FKKMAKO_PLUS-TXT1GP
*"----------------------------------------------------------------------

  STATICS last_gpart TYPE fkkmako_plus-gpart.
  STATICS last_text  TYPE fkkmako_plus-txt1gp.

  IF last_gpart = i_fkkmako_plus-gpart.
    e_txt1gp = last_text.
  ELSE.
    CALL FUNCTION 'FKK_PARTNER_HEADER_DISPLAY'
      EXPORTING
        x_partner = i_fkkmako_plus-gpart
      IMPORTING
        y_text1   = e_txt1gp
      EXCEPTIONS
        OTHERS    = 1.
    IF sy-subrc <> 0.
      CLEAR e_txt1gp.
    ENDIF.
    last_gpart = i_fkkmako_plus-gpart.
    last_text  = e_txt1gp.
  ENDIF.

* change the BP description
  CHECK NOT e_txt1gp IS INITIAL.
  DATA wa_text1 TYPE fkkmako_plus-txt1gp.
  PERFORM call_zp_fb_4700  USING    e_txt1gp
                                    i_fkkmako_plus-gpart
                                    i_fkkmako_plus-vkont
                                    i_fkkmako_plus-vtref
                                    i_fkkmako_plus-subap
                           CHANGING wa_text1.
  e_txt1gp = wa_text1.

ENDFUNCTION.
*&---------------------------------------------------------------------*
*&      Form  call_zp_fb_4700
*&---------------------------------------------------------------------*
*       Event 4700: change the BP description
*----------------------------------------------------------------------*
*      -->P_TEXT1GP   Text to the business partner - original
*      <--P_TEXTCHG   Text to the business partner - changed
*----------------------------------------------------------------------*
FORM call_zp_fb_4700  USING    p_text1gp TYPE text1gp_kk
                               p_gpart   TYPE gpart_kk
                               p_vkont   TYPE vkont_kk
                               p_vtref   TYPE vtref_kk
                               p_subap   type subap_kk
                      CHANGING p_textchg TYPE text1gp_kk.

  STATICS i_fbstab LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
  STATICS w_applk  TYPE applk_kk.

*----------------------------------------------------------------------*
  IF w_applk IS INITIAL.
    CALL FUNCTION 'FKK_GET_APPLICATION'
      IMPORTING
        e_applk = w_applk.
  ENDIF.
*----------------------------------------------------------------------*
  IF i_fbstab[] IS INITIAL.
    CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
      EXPORTING
        i_applk  = w_applk
        i_fbeve  = '4700'
      TABLES
        t_fbstab = i_fbstab.
* ------ for cross reference purpose only -----------------------------*
    SET EXTENDED CHECK OFF.
    IF 1 = 2.
      CALL FUNCTION 'FKK_SAMPLE_4700'.
    ENDIF.
    SET EXTENDED CHECK ON.
  ENDIF.
* ------ end of cross reference ---------------------------------------*
  LOOP AT i_fbstab.
    CALL FUNCTION i_fbstab-funcc
      EXPORTING
        i_text1gp = p_text1gp
        i_gpart   = p_gpart
        i_vkont   = p_vkont
        i_vtref   = p_vtref
        i_subap   = p_subap
      IMPORTING
        e_textchg = p_textchg.
  ENDLOOP.

ENDFORM.                    " call_zp_fb_4700
