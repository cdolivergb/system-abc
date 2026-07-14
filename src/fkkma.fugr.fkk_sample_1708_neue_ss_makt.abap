FUNCTION fkk_sample_1708_neue_ss_makt.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_LOW) TYPE  C
*"     VALUE(I_HIGH) TYPE  C
*"     REFERENCE(I_BASICS) TYPE  FKK_MAD_BASICS
*"  CHANGING
*"     VALUE(C_TEST_NUM) TYPE  I
*"     VALUE(C_SUCCESS_NUM) TYPE  I
*"----------------------------------------------------------------------

* No longer used. Coding has been copied into FKK_SAMPLE_1708
* on August 6, 2002 by GD

*  DATA: ko_cursor     TYPE cursor,
*        curs_valid    LIKE boole-boole,
*        h_applk       LIKE tfkfbc-applk,
*        op_index      LIKE sy-tabix,
*        dbcnt         LIKE sy-dbcnt,
*        i_request_ok  LIKE boole-boole,
*        i_comrq       LIKE boole-boole,
*        lin           TYPE p,
*        last_vkont    LIKE fkkvkp-vkont,
*        belcnt        TYPE i,
*        l_faedn_high  LIKE fkkop-faedn.
*
**-Typkonvertierungsdata------------------------------------------------
*  DATA: vkont_low LIKE fkkvk-vkont.
*  DATA: vkont_high LIKE fkkvk-vkont.
*  DATA: gpart_low LIKE fkkop-gpart.
*  DATA: gpart_high LIKE fkkop-gpart.
*  data: lt_fkkvkp like fkkvkp occurs 10 with header line.
*
*  DATA: i_fkkvkp LIKE fkkvkp OCCURS 0 WITH HEADER LINE.
*  DATA: count_dunnings TYPE p.
*
**-Neutrale Schnittstelle in Abhaengigkeit vom Paralleleisierungsobjekt-
**-ermitteln (Typkonvertierung)-----------------------------------------
*  IF i_basics-tech-object = 'GPART'.
*    gpart_low  = i_low.
*    gpart_high = i_high.
*    i_low      = gpart_low.
*    i_high     = gpart_high.
*  ELSE.
*    IF i_basics-tech-object  = 'VKONT'.
*      vkont_low  = i_low.
*      vkont_high = i_high.
*      i_low      = vkont_low.
*      i_high     = vkont_high.
*    ENDIF.
*  ENDIF.
*
**-T_vkont/T_gpart in andere Struktur fuer FKK_DI_INTERVAL_INTERSECTION
**-umwandeln
*  DATA: l_igpart LIKE igpart OCCURS 0 WITH HEADER LINE,
*        l_ivkont LIKE ivkont OCCURS 0 WITH HEADER LINE,
*        l_ivtref LIKE ivtref OCCURS 0 WITH HEADER LINE.
*  DATA: wa_r_vkont TYPE fkkr_vkont.
*  DATA: wa_r_gpart TYPE fkkr_gpart.
*  DATA: wa_r_vtref TYPE fkkr_vtref.
*  LOOP AT i_basics-ranges-r_vkont INTO wa_r_vkont.
*    MOVE-CORRESPONDING wa_r_vkont TO l_ivkont.
*    APPEND l_ivkont.
*  ENDLOOP.
*  LOOP AT i_basics-ranges-r_gpart INTO wa_r_gpart.
*    MOVE-CORRESPONDING wa_r_gpart TO l_igpart.
*    APPEND l_igpart.
*  ENDLOOP.
*  LOOP AT i_basics-ranges-r_vtref INTO wa_r_vtref.
*    MOVE-CORRESPONDING wa_r_vtref TO l_ivtref.
*    APPEND l_ivtref.
*  ENDLOOP.
*
**-Schnittmenge eines Intervalls mit den Parametertabellen ermitteln
*  CALL FUNCTION 'FKK_DI_INTERVAL_INTERSECTION'
*       EXPORTING
*            i_intlo  = i_low
*            i_inthi  = i_high
*            i_object = i_basics-tech-object  "StGr 12.07.00
*       TABLES
*            t_gpart  = l_igpart
*            t_vkont  = l_ivkont
*            t_vtref  = l_ivtref
*       EXCEPTIONS
*            is_empty = 1
*            OTHERS   = 2.
*
*  CHECK sy-subrc = 0.
*
** XGK >>>> XXXX
** sort and look for duplicates/intersections
*  DATA: TABIX          LIKE SY-TABIX.      "pointer in tables
*  data: l_iGPART_TMP   LIKE IGPART,
*        l_ivkont_TMP   LIKE Ivkont,
*        l_ivtref_TMP   like ivtref.
*
*  sort l_igpart.
*  sort l_ivkont.
*  sort l_ivtref.
*
*  loop at l_igpart.
*    tabix = sy-tabix.
*    l_igpart_tmp = l_igpart.
*    loop at l_igpart.
*      check tabix ne sy-tabix.
*      if  l_igpart-low ge l_igpart_tmp-low
*      and l_igpart-low le l_igpart_tmp-high.
*        message a183(>2) with l_igpart l_igpart_tmp.
*      endif.
*    endloop.
*  endloop.
*
*  loop at l_ivkont.
*    tabix = sy-tabix.
*    l_ivkont_tmp = l_ivkont.
*    loop at l_ivkont.
*      check tabix ne sy-tabix.
*      if  l_ivkont-low ge l_ivkont_tmp-low
*      and l_ivkont-low le l_ivkont_tmp-high.
*        message a184(>2) with l_ivkont l_ivkont_tmp.
*      endif.
*    endloop.
*  endloop.
*
*  loop at l_ivtref.
*    tabix = sy-tabix.
*    l_ivtref_tmp = l_ivtref.
*    loop at l_ivtref.
*      check tabix ne sy-tabix.
*      if  l_ivtref-low ge l_ivtref_tmp-low
*      and l_ivtref-low le l_ivtref_tmp-high.
*        message a184(>2) with l_ivtref l_ivtref_tmp.
*      endif.
*    endloop.
*  endloop.
**XGK <<<< XXXX
*
** 1. Vorbereitende Taetigkeiten ***************************************
*
*  DATA: h_runkey TYPE fkk_mad_runkey.
*  DATA: h_fkk_mad_mahn TYPE fkk_mad_mahn.
** construct runkey.
*  CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
*       EXPORTING
*            i_aktyp  = i_basics-runkey-aktyp
*            i_laufd  = i_basics-runkey-laufd
*            i_laufi  = i_basics-runkey-laufi
*       IMPORTING
*            e_runkey = h_runkey.
*
** Pick up add-on parameters
*  IMPORT addons TO h_fkk_mad_mahn FROM DATABASE rfdt(kk) ID h_runkey.
*  IF sy-subrc <> 0.
*    EXIT.
*  ENDIF.
*
*  CALL FUNCTION 'FKK_GET_APPLICATION'
*       IMPORTING
*            e_applk          = para_0300-applk
*       EXCEPTIONS
*            no_appl_selected = 1
*            OTHERS           = 2.
*  IF sy-subrc <> 0.
*    mac_appl_log_msg 'I' '>3' '211'
*                 space space space space
*                 '4' i_basics-appllog-probclass.
*    SET EXTENDED CHECK OFF.
*    IF 1 = 2. MESSAGE s211(>3). ENDIF.
*    SET EXTENDED CHECK ON.
*    EXIT.
*  ENDIF.
*
**-Uebergabestruktur fuer Zeitpunktschnittstelle fuellen----------------
*  para_0300-laufd     = i_basics-runkey-laufd.
*  para_0300-laufi     = i_basics-runkey-laufi.
*  para_0300-ausdt     = i_basics-dates-ausdt.
*  para_0300-xextm     = '1'.                                "Mahnlauf
*  para_0300-aktyp     = i_basics-runkey-aktyp.
*  para_0300-probclass = i_basics-appllog-probclass.
** get range for dunning procedure
**  para_0300-r_mahnv   = h_fkk_mad_mahn-r_mahnv.
*
**-get name of function module for applikation exits--------------------
*  PERFORM get_function_module_name:
*    TABLES t_fbstab_0300 USING '0300',
*    TABLES t_fbstab_0301 USING '0301',
*    TABLES t_fbstab_0302 USING '0302',
*    tables t_fbstab_0366 using '0366'.
*
** Customizing für EURO als Transaktionswährung beschaffen:
*  DATA: t_tfk042c LIKE tfk042c OCCURS 0 WITH HEADER LINE.
*  PERFORM read_tfk042c_customizing TABLES t_tfk042c.
*
**  2. Eigentliche Mahnfunktionalitaet ***************************
**-Massenselektion vorbereiten------------------------------------------
*  IF i_basics-dates-faedn_high IS INITIAL.
*    l_faedn_high =  '99991231'.
*  ELSE.
*    l_faedn_high = i_basics-dates-faedn_high.
*  ENDIF.
*
** Event 0366 decides whether items from payment orders ahould also be
** selected (items with DFKKOP-XPYOR = 'X' are normally not relevant
** for dunning)
*  data l_check_xpyor type boole-boole value 'X'.
*  perform event_0366 tables t_fbstab_0366
*                     using  i_basics h_fkk_mad_mahn
*                     changing l_check_xpyor.
*
*  CALL FUNCTION 'FKK_OPEN_ITEM_MASS_SELECT_INIT'
*       EXPORTING
*            i_applk       = para_0300-applk
*            i_faedn_high  = l_faedn_high
*            i_faedn_low   = i_basics-dates-faedn_low
*            i_check_xmanl = 'X'
*            i_limit       = i_basics-tech-limit
*            t_where       = i_basics-freesel-t_where
*            i_object      = i_basics-tech-object
*            I_CHECK_XPYOR = l_check_xpyor
*       TABLES
*            t_bukrs       = i_basics-ranges-r_bukrs
*            t_gpart       = l_igpart
*            t_vkont       = l_ivkont
*            t_vtref       = l_ivtref
*       EXCEPTIONS
*            OTHERS        = 1.
*
******** Hier beginnt die eigentliche Verarbeitung ****************
*
*  DO.
**-Massenselektion durchfuehren-----------------------------------------
*    CALL FUNCTION 'FKK_OPEN_ITEM_MASS_SELECT_GET'
*         TABLES
*              t_fkkop       = t_fkkop
*         EXCEPTIONS
*              no_more_found = 1.
*    IF sy-subrc = 1.
**     The full interval I_LOW - I_HIGH has been processed
*      EXIT.                            " Exit from DO loop
*    ENDIF.
** Der FuBa gibt alle offenen Posten genau eines Gpart/Vkont zurueck
** (je nach Parallelisierungsobjekt). Bei jedem Aufruf wird der jeweils
** nächste Gpart/Vkont bearbeitet
** Auch bei Parallelisierungsobj VKONT gehoeren alle Posten in T_FKKOP
** zu genau einem Geschaeftspartner
**   In t_fkkop are open_items of one customer or one account
*    READ TABLE t_fkkop INDEX 1.
**   Message which GPART (or VKONT) we are dealing with
*    IF i_basics-tech-object = 'GPART'.
*      mac_appl_log_msg 'I' '>3' '239'
*                 space space space space
*                 '4' i_basics-appllog-probclass.
*      mac_appl_log_msg 'I' '>2' '003'
*                       t_fkkop-gpart space space space
*                       '4' i_basics-appllog-probclass.
*      SET EXTENDED CHECK OFF.
*      IF 1 = 2. MESSAGE s003(>2). ENDIF.
*      SET EXTENDED CHECK ON.
*    ELSE.
*      IF i_basics-tech-object = 'VKONT'.
*        mac_appl_log_msg 'I' '>3' '239'
*             space space space space
*             '4' i_basics-appllog-probclass.
*        mac_appl_log_msg 'I' '>2' '004'
*                           t_fkkop-vkont space space space
*                           '4' i_basics-appllog-probclass.
*        SET EXTENDED CHECK OFF.
*        IF 1 = 2. MESSAGE s004(>2). ENDIF.
*        SET EXTENDED CHECK ON.
*      ENDIF.
*    ENDIF.
*
***   Check if there are any negative items
**    data flag_continue type xfeld.
**    clear flag_continue.
**    loop at t_fkkop where betrw < 0.
**      mac_appl_log_msg 'E' '>3' '347'
**                         t_fkkop-GPART t_fkkop-vkont space space
**                         '1' i_basics-appllog-probclass.
**      set extended check off.
**      if 0 = 1. message e347(>3). endif.
**      set extended check on.
**      flag_continue = 'X'.
**      exit.                              " Exit from loop over table
**    endloop.
**    if flag_continue = 'X'.
**      continue. " Go to next item selection
**(next GPART or GPART/VKONT)
**    endif.
*
** Umrechnung der Währungen und Beträge gemaess TFK042C
** (für EURO-Umstellung)
*    CALL FUNCTION 'EWU_FICA_ITEMS_CONVERT_CURR'
*         EXPORTING
*              x_date           = i_basics-dates-ausdt
*              x_proid          = '0002'
*         TABLES
*              tx_tfk042c       = t_tfk042c
*              txy_fkkop        = t_fkkop
*         EXCEPTIONS
*              e_currency_error = 1
*              OTHERS           = 2.
*    IF sy-subrc <> 0.
*      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
*              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
*    ENDIF.
** as there are alway open items for one bp/ca, count here
*    ADD 1 TO c_test_num.
*
** wurde nach Vertragskonto parallelisiert, dann genügt es auch die
** Mahnhistorie zu einem Vertragskonto zu ermittlen
*    DATA l_vkont LIKE fkkop-vkont.
*    IF i_basics-tech-object = 'GPART'.
*      CLEAR l_vkont.                     " all contract accounts
**     Get list of all contract accounts for GPART
*      SELECT * FROM fkkvkp INTO TABLE lt_fkkvkp  "needed for event 0301
*        WHERE gpart = t_fkkop-gpart.
*    ELSE.
**     Parallelizition object 'VKONT'
*      l_vkont = t_fkkop-vkont.        " one specific contract account
*      SELECT * FROM fkkvkp INTO TABLE lt_fkkvkp  " needed for evnt 0301
*        WHERE vkont = t_fkkop-vkont
*          AND gpart = t_fkkop-gpart.
*    ENDIF.
**   Get the dunning history of the customer/contract account
*    CALL FUNCTION 'FKK_READ_DUNNING_HISTORY'
*         EXPORTING
*              gpart     = t_fkkop-gpart
*              vkont     = l_vkont
*         TABLES  " Tables are exported from FKK_READ
*              i_fkkmako = t_fkkmako
*              i_fkkmaze = t_fkkmaze
*         EXCEPTIONS
*              not_found = 1
*              OTHERS    = 2.
** Die Mahnhistorie des Gpart wird benötigt, um zu den OPs jeweils
** die letzte Mahnstufe und das letzte Mahndatum, sowie eine eventuell
** manuell gesetzte Mahnstufe zu ermitteln
*
**-create a dunning suggestion------------------------------------------
*    PERFORM event_0301 tables lt_fkkvkp.
*    IF flag = 'X'. CONTINUE. ENDIF.
** Im event 301 erfolgt die Abmischung der OPs mit den Mahnstufen.
** Die Mahnsperren werden geprüft und die Mahnverfahren ermittelt.
** Außerdem werden die OPs bereits in Mahngruppen einsortiert
*
*    PERFORM event_0302.
*    IF flag = 'X'. CONTINUE. ENDIF.
** Im event 302 werden die Verzugstage, Grenzbeträge usw geprüft und
** die Mahnstufen der OPs festgelegt.
*
*    PERFORM event_0300.
*    IF flag = 'X'. CONTINUE. ENDIF.
** Im event 300 wird kein Standardcoding ausgeliefert, hier kann der
** Anwender eigene weitere Prüfungen ablegen
*
**-build dunning history from dunning suggestion------------------------
** Aufbau der FKKMAKO und FKKMAZE aus dem (internen) Mahnvorschlag,
** der in den Tabellen T_FKKMAGRP T_FKKMAVS gehalten wird
*    CALL FUNCTION 'FKK_DETERMINE_DUNNING_HISTORY'
*         EXPORTING
*              i_laufd        = i_basics-runkey-laufd
*              i_laufi        = i_basics-runkey-laufi
*              i_ausdt        = i_basics-dates-ausdt
*         TABLES
*              i_fkkmako_old  = t_fkkmako
*              i_fkkmavs      = t_fkkmavs
*              i_fkkmagrp     = t_fkkmagrp
*              i_fkkmako      = n_fkkmako
*              i_fkkmaze      = n_fkkmaze
*         CHANGING
*              count_dunnings = count_dunnings
*         EXCEPTIONS
*              OTHERS         = 1.
*    DESCRIBE TABLE n_fkkmaze.
*    IF sy-tfill > 0.
**     Put TODAT in all dunning headers.
*      loop at n_fkkmako.
*        n_fkkmako-todat = h_fkk_mad_mahn-todat.
*        modify n_fkkmako.
*      endloop.
**     Write dunning proposal/history to database
*      CALL FUNCTION 'FKK_WRITE_DUNNING_HISTORY'
*           TABLES
*                i_fkkmako = n_fkkmako
*                i_fkkmaze = n_fkkmaze
*           EXCEPTIONS
*                OTHERS    = 1.
*    ENDIF.
*    REFRESH: n_fkkmako, n_fkkmaze.
*  ENDDO.
*
************************************************************************
*
*
** For the protocol
*  c_success_num = count_dunnings.
*
** After each packet do a COMMIT, thus one will
** be able to determine the commit intervall via
** the limit parameters from the technical settings.
*  COMMIT WORK.
*  mac_appl_log_msg 'I' '>3' '239' space space space space
*                   '4' i_basics-appllog-probclass.
*  mac_appl_log_msg 'I' '00' '018' space space space space
*                   '4' i_basics-appllog-probclass.
** Where-used
*  IF 1 = 2. Message i239(>3). MESSAGE i018(00). ENDIF.

ENDFUNCTION.
