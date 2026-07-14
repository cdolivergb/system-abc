FUNCTION fkk_dunning_pf_no_det_0350.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_TFK047L) TYPE  TFK047L
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"      T_FKKMAKT STRUCTURE  FKKMAKT
*"      T_FKKOP STRUCTURE  FKKOP
*"      T_FIMSG STRUCTURE  FIMSG
*"  CHANGING
*"     REFERENCE(C_FKKMAKO) TYPE  FKKMAKO
*"----------------------------------------------------------------------

  DATA: l_tab_fkkzr LIKE fkkzr_item OCCURS 0 WITH HEADER LINE.
  DATA: l_nrzas LIKE dfkkzr-nrzas,
        l_rfzas LIKE dfkkzr-rfzas.
  STATICS   func_module_0181 LIKE tfkfbc-funcc.
  DATA: lt_dunning_int type fkk_dunning_interest_t.

* Funktion nur im Update-Fall durchführen
* Das Kennzeichen
  CHECK _update = 'X'.

* Prüfen, ob nicht bereits eine Zahlscheinnummer vergeben wurde
  CHECK c_fkkmako-nrzas IS INITIAL.

* Get Application indicator if still missing
  IF _applk IS INITIAL.
    CALL FUNCTION 'FKK_GET_APPLICATION'
      IMPORTING
        e_applk = _applk
      EXCEPTIONS
        OTHERS  = 2.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.
  ENDIF.

  DATA: l_vkont TYPE fkkmako-vkont.
* In case of dunning different VKONT in one dunning letter
* we need a VKONT for insert in FKKZR
  IF c_fkkmako-vkont IS INITIAL.
    IF c_fkkmako-vknt1 IS INITIAL.
      MESSAGE e413(>3).
    ELSE.
      l_vkont = c_fkkmako-vknt1.
    ENDIF.
  ELSE.
    l_vkont = c_fkkmako-vkont.
*    READ TABLE gt_fbstab_0363 INDEX 1.
*    IF sy-subrc <> 0.
*      CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
*           EXPORTING
*                i_fbeve  = gc_event_0363
*                i_applk  = _applk
*           TABLES
*                t_fbstab = gt_fbstab_0363
*           EXCEPTIONS
*                OTHERS   = 0.
*    ENDIF.
*    LOOP AT gt_fbstab_0363.
*      CALL FUNCTION gt_fbstab_0363-funcc
*           EXPORTING
*                i_fkkmako = c_fkkmako
*           IMPORTING
*                e_vkont   = l_vkont
*           TABLES
*                t_fkkmaze = t_fkkmaze
*           EXCEPTIONS
*                OTHERS    = 1.
*      IF sy-subrc = 0.
*        c_fkkmako-vkont = l_vkont.
*      ENDIF.
*    ENDLOOP.
**   Where-used list
*    SET EXTENDED CHECK OFF.
*    IF 0 = 1. CALL FUNCTION 'FKK_SAMPLE_0363'. ENDIF.
*    SET EXTENDED CHECK ON.
  ENDIF.

  DATA lt_deactivated_IP  TYPE TABLE OF RFKINST.
  DATA lv_opbel_ip LIKE t_fkkmaze-opbel.
  DATA lv_exist_dea_ip TYPE abap_bool.

  CALL FUNCTION 'FKK_S_INSTPLAN_GET_CURRENT_DEA'
         IMPORTING E_RPBEL = lv_opbel_ip
         TABLES
                T_RFKINST = lt_deactivated_IP.
** All the deactivated installment plan are filter so they not part of a payment form
  IF lt_deactivated_IP is NOT INITIAL.
   lv_exist_dea_ip = abap_true.
   sort lt_deactivated_IP BY OPBEL.
  endif.

* FKKMAZE-Zeilen verarbeiten
  LOOP AT t_fkkmaze WHERE xinfo IS INITIAL AND
                          dalin IS INITIAL AND "Appending charges and interest see next lines
*                         No payment form numbers for inbound correspondence
                          stakz NE 'K'.        "Note 2168473
    IF t_fkkmaze-stakz = 'R' AND lv_exist_dea_ip = abap_true.
      "*Make sure that deactivated installment plan are not considered in the payment form
      READ TABLE lt_deactivated_IP WITH KEY opbel = t_fkkmaze-opbel INTO lv_opbel_ip BINARY SEARCH.
      IF sy-subrc <> 0.
        MOVE-CORRESPONDING t_fkkmaze TO l_tab_fkkzr.
        APPEND l_tab_fkkzr.
      ENDIF.

    ELSE.
      MOVE-CORRESPONDING t_fkkmaze TO l_tab_fkkzr.
      APPEND l_tab_fkkzr.
    ENDIF.
  ENDLOOP.


* Für Gebühren müssen noch Einträge erzeugt werden (drei Performs!)
* Hier wird vorausgesetzt, dass die Gebühren auf FKKMAKO-VKONT
* gebucht wurden. Die aufrufende Stelle des vorliegenden Fubas ist
* dafür verantwortlich.
  PERFORM append_fkkzr TABLES l_tab_fkkzr
            USING: c_fkkmako c_fkkmako-mg1bl,
                   c_fkkmako c_fkkmako-mg2bl,
                   c_fkkmako c_fkkmako-mg3bl.

* Für Zinsen müssen noch Einträge erzeugt werden
  CALL FUNCTION 'FKK_INTEREST_DOC_GET'
    IMPORTING
      et_dunning_int = lt_dunning_int.

  IF lt_dunning_int IS INITIAL.
    IF NOT c_fkkmako-mibel IS INITIAL.
    LOOP AT t_fkkop.
      MOVE-CORRESPONDING t_fkkop TO l_tab_fkkzr.
      l_tab_fkkzr-opbel = c_fkkmako-mibel.
        APPEND l_tab_fkkzr.
      ENDLOOP.
    ENDIF.
  ELSE.
    LOOP AT lt_dunning_int ASSIGNING FIELD-SYMBOL(<ls_dunning_int>).
      LOOP AT <ls_dunning_int>-fkkop ASSIGNING FIELD-SYMBOL(<ls_fkkop>).
        MOVE-CORRESPONDING <ls_fkkop> TO l_tab_fkkzr.
        l_tab_fkkzr-opbel = <ls_dunning_int>-fkkko-opbel.
        APPEND l_tab_fkkzr.
      ENDLOOP.
    ENDLOOP.
  ENDIF.

  CHECK l_tab_fkkzr[] IS NOT INITIAL.               "Note 2168473

* Zahlscheinnummer ermitteln
  CALL FUNCTION 'FKK_PYFORM_GET_NUMBER'
    IMPORTING
      e_nrzas = l_nrzas
    EXCEPTIONS
      OTHERS  = 0.

  DATA  fbstab_0181 LIKE tfkfbc OCCURS 0 WITH HEADER LINE.
  IF func_module_0181 IS INITIAL.
    CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
      EXPORTING
        i_fbeve  = gc_event_0181
        i_applk  = _applk
      TABLES
        t_fbstab = fbstab_0181
      EXCEPTIONS
        OTHERS   = 1.
    IF sy-subrc = 0.
      READ TABLE fbstab_0181 INDEX 1.
      func_module_0181 = fbstab_0181-funcc.
    ELSE.
      MESSAGE e405(>4) WITH _applk gc_event_0181.
    ENDIF.
  ENDIF.
* Verwendungsnachweis ...
  SET EXTENDED CHECK OFF.
  IF 1 = 2. CALL FUNCTION 'FKK_SAMPLE_0181'. ENDIF.
  SET EXTENDED CHECK ON.
* With the following constant the function module of the event
* knows that it is called from the Dunning program:
  CONSTANTS: g_c_origin_dunn TYPE payform_origin_kk VALUE 'MV'.
  CALL FUNCTION func_module_0181
       EXPORTING
            i_vkont          = l_vkont
            i_gpart          = c_fkkmako-gpart
            i_vtref          = c_fkkmako-vtref
            i_subap          = c_fkkmako-subap
            i_zanr           = l_nrzas
* Im Mahnkopf steht Buchungskreisgruppe und Standardbuchungkreis!
            i_bukrs          = c_fkkmako-stdbk
            i_payform_origin = g_c_origin_dunn
       IMPORTING
            e_rfzas          = l_rfzas.
* Insert payform into database
  CALL FUNCTION 'FKK_PYFORM_INSERT'
       EXPORTING
            i_applk      = _applk
            i_rfzas      = l_rfzas
*         I_LOEDT      =
       IMPORTING
            e_nrzas      = l_nrzas
       TABLES
            t_fkkzr_item = l_tab_fkkzr
       EXCEPTIONS
            error_message        = 1.
  IF sy-subrc = 1.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
             WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.
*   Put payment form number and reference number into dunning header
    c_fkkmako-rfzas = l_rfzas.
    c_fkkmako-nrzas = l_nrzas.
  ENDIF.


ENDFUNCTION.
