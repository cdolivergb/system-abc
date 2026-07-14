FUNCTION fkk_dunning_payment_number.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  TABLES
*"      XT_FKKMAZE STRUCTURE  FKKMAZE
*"      XT_FKKOP STRUCTURE  FKKOP
*"  CHANGING
*"     REFERENCE(C_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"  EXCEPTIONS
*"      NO_PAYMENT_NUMBER
*"----------------------------------------------------------------------

  DATA:
        l_tab_fkkzr LIKE fkkzr_item OCCURS 0 WITH HEADER LINE,
        l_tab_fkkop LIKE fkkop      OCCURS 0 WITH HEADER LINE.
  DATA: h_nrzas TYPE nrzas_kk,
        h_rfzas TYPE rfzas_kk,
        t_fbstab TYPE TABLE OF tfkfbc WITH HEADER LINE.

* Funktion nur im Update-Fall durchführen
  CHECK _update = 'X'.
* Prüfen, ob nicht bereits eine Zahlscheinnummer vergeben wurde
  CHECK c_fkkmako-nrzas IS INITIAL.

  CLEAR l_tab_fkkzr.
  REFRESH l_tab_fkkzr.

* FKKMAZE-Zeilen verarbeiten
  LOOP AT xt_fkkmaze WHERE xinfo IS INITIAL.
    IF xt_fkkmaze-vkont IS INITIAL.
*     Wenn mehrere Vertragskonten
* Auch bei Wiederholungsbelegen: Immer das Muster lesen
      CALL FUNCTION 'FKK_BP_LINE_ITEM_SELECT_SINGLE'
           EXPORTING
                i_opbel        = xt_fkkmaze-opbel
                i_opupw        = '000'           "06.11.98 StGr
                i_opupk        = xt_fkkmaze-opupk
                i_opupz        = '000'           "06.11.98 StGr
       IMPORTING
                e_fkkop        = l_tab_fkkop
*       TABLES
*            PT_SELECTTAB   =
           EXCEPTIONS
                OTHERS         = 0.

    ENDIF.
    MOVE-CORRESPONDING xt_fkkmaze TO l_tab_fkkzr.
    IF xt_fkkmaze-vkont IS INITIAL.
      MOVE l_tab_fkkop-vkont TO l_tab_fkkzr-vkont.
    ENDIF.
    APPEND l_tab_fkkzr.
  ENDLOOP.

* Für Gebühren müssen noch Einträge erzeugt werden
  PERFORM append_fkkzr TABLES l_tab_fkkzr
    USING: c_fkkmako c_fkkmako-mg1bl,
           c_fkkmako c_fkkmako-mg2bl,
           c_fkkmako c_fkkmako-mg3bl.

* Für Zinsen müssen noch Einträge erzeugt werden
  IF NOT c_fkkmako-mibel IS INITIAL.
    LOOP AT xt_fkkop.
      MOVE-CORRESPONDING xt_fkkop TO l_tab_fkkzr.
      l_tab_fkkzr-opbel = c_fkkmako-mibel.
      APPEND l_tab_fkkzr.
    ENDLOOP.
  ENDIF.

* determine number of payform
  CALL FUNCTION 'FKK_PYFORM_GET_NUMBER'
    IMPORTING
      e_nrzas = h_nrzas
    EXCEPTIONS
      OTHERS  = 1.

* determine function module for reference number
  mac_event_modules_get _fkkmahnv-applk '0181' t_fbstab.

* execute event 0181
  LOOP AT t_fbstab.
    CALL FUNCTION t_fbstab-funcc
      EXPORTING
        i_vkont          = c_fkkmako-vkont
        i_gpart          = c_fkkmako-gpart
        i_vtref          = c_fkkmako-vtref
        i_subap          = c_fkkmako-subap
        i_zanr           = h_nrzas
        i_bukrs          = c_fkkmako-stdbk
        i_payform_origin = 'MV'    "gc_payform_origin_dunning
      IMPORTING
        e_rfzas          = h_rfzas.

  ENDLOOP.
  c_fkkmako-rfzas =  h_rfzas.

* Reference for event 0181
  SET EXTENDED CHECK OFF.
  IF 1 = 2.
    CALL FUNCTION 'FKK_SAMPLE_0181'.
  ENDIF.
  SET EXTENDED CHECK ON.

  CALL FUNCTION 'FKK_PYFORM_INSERT'
       EXPORTING
            i_applk      = _fkkmahnv-applk
            i_rfzas      = c_fkkmako-rfzas
*           I_LOEDT      = SY-DATUM
       IMPORTING
            e_nrzas      = c_fkkmako-nrzas
       TABLES
            t_fkkzr_item = l_tab_fkkzr
       EXCEPTIONS
            OTHERS       = 1.
  IF sy-subrc NE 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
            RAISING no_payment_number.

  ENDIF.


ENDFUNCTION.
