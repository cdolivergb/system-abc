FUNCTION fkk_dunning_transf_chk.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  TABLES
*"      T_UMB STRUCTURE  FKK_UMB
*"      T_MSG STRUCTURE  FKK_UMBMSG
*"  EXCEPTIONS
*"      CHECK_FAILURE
*"----------------------------------------------------------------------
*-Der Funktionsbaustein ueberprueft, ob ein Uebertragen von
*-Posten von I_GPART1 und I_VKONT1 auf I_GPART2 und I_VKONT2 erlaubt
*-ist.
*-Dies ist immer dann erlaubt, wenn zu dem Gpart-Vkont keinerlei
*-Posten in der Mahnhistorie enthalten sind, da sonst Posten, die
*-sich in einer Mahnstufe > 0 befinden ploetzlich bei einem anderen
*-Gpart auftauchen, der nicht weiss, dass die Posten mahnfaellig sind.

*-Interen Tabellen
  DATA: t_fkkmako LIKE fkkmako OCCURS 10 WITH HEADER LINE,
        t_fkkmaze LIKE fkkmaze OCCURS 10 WITH HEADER LINE.
  DATA: l_flag LIKE boole-boole.
*<<< WvG 16.02.01: neue Funktionalität für Insurance
  DATA: applk LIKE fkkko-applk.

  CLEAR applk.

  CALL FUNCTION 'FKK_GET_APPLICATION'
       IMPORTING
            e_applk = applk.
*>>> WvG 16.02.01: neue Funktionalität für Insurance

  CALL FUNCTION 'SAPGUI_PROGRESS_INDICATOR'
       EXPORTING
            text = text-001.
  REFRESH t_msg.
  LOOP AT t_umb.
    REFRESH: t_fkkmako, t_fkkmaze.
*-Mahnhistorie lesen
    CALL FUNCTION 'FKK_READ_DUNNING_HISTORY'
         EXPORTING
              gpart     = t_umb-gpart1
         TABLES
              i_fkkmako = t_fkkmako
              i_fkkmaze = t_fkkmaze
         EXCEPTIONS
              not_found = 1
              OTHERS    = 2.

    IF sy-subrc <> 0.
*<<< WvG 16.02.01: neue Funktionalität für Insurance
      IF APPLK <> 'V'.
        EXIT.
      ENDIF.
*>>> WvG 16.02.01: neue Funktionalität für Insurance
    ELSE.
*-Itabs um fremde Konten bereinigen
      LOOP AT t_fkkmako WHERE vkont <> t_umb-vkont1 AND
                              NOT vkont IS INITIAL.
        DELETE t_fkkmako.
      ENDLOOP.
*     Suche jetzt vertragskontouebergreifende Mahnungen,
*     die nur Posten von anderen Vertragskonten enthalten.
*     Um diese Mahnkoepfe muss die interne Tabelle bereinigt werden.
      LOOP AT t_fkkmako WHERE vkont IS INITIAL.
        l_flag = ' '.
        LOOP AT t_fkkmaze WHERE laufd = t_fkkmako-laufd AND
                                laufi = t_fkkmako-laufi AND
                                gpart = t_fkkmako-gpart AND
                                mazae = t_fkkmako-mazae AND
                                xmvkt = 'X'.
          IF t_fkkmaze-vkont = t_umb-vkont1.
*           Item from specific account found
            l_flag = 'X'.
          ENDIF.
        ENDLOOP.
        IF l_flag = ' '.
*         Dunning notice contains only items from other VKONTs.
          DELETE t_fkkmako.
        ENDIF.
      ENDLOOP.
    ENDIF.

*-Itabs um fremde Vtref bereinigen
    IF NOT t_umb-vtref IS INITIAL.
      LOOP AT t_fkkmako WHERE vtref <> t_umb-vtref.
        DELETE t_fkkmako.
      ENDLOOP.
    ENDIF.

*<<< WvG 16.02.01: neue Funktionalität für Insurance
**>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> PK3K006051 PV 10.11.99
*    DATA: applk LIKE fkkko-applk.
*    CLEAR applk.
*
*    CALL FUNCTION 'FKK_GET_APPLICATION'
*         IMPORTING
*              e_applk = applk.

    CONSTANTS c_fuba TYPE funcname VALUE 'VKKMA6_DUNNING_TRANSF_CHK'.
    data l_fuba type funcname.
    IF applk = 'V'.
* Leider wird hier unsauber Applikationskennzeichen
* programmiert.

      set extended check off." Explicitly call insurance function modul
*-Prüfung auf lfd. MV für neuen GPART/VKONT und auf Verträglichkeit
* von MAHNV und MAGRP
      l_fuba = c_fuba.
      CALL FUNCTION l_fuba
        EXPORTING
          I_GPART          = t_umb-gpart2
          I_VKONT          = t_umb-vkont2
          I_VTREF          = t_umb-vtref
        TABLES
          CT_FKKMAKO       = t_fkkmako
        EXCEPTIONS
          INPUT_ERROR      = 1
          DUNN_PROC_EXIST  = 2
          WRONG_DUNN_PROC  = 3
          WRONG_DUNN_GRP   = 4
          OTHERS           = 5.

      IF SY-SUBRC <> 0.
*       MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*         WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
        t_msg-type   = 'E'.
        t_msg-id     = '>3'.
        t_msg-msgv1  = t_umb-gpart2.
        t_msg-msgv2  = t_umb-vkont2.
        t_msg-msgv3  = space.
        t_msg-msgv4  = space.
        IF sy-subrc = 2.
          t_msg-number = 282.
        ENDIF.
        IF sy-subrc = 3.
          t_msg-number = 357.
        ENDIF.
        IF sy-subrc = 4.
          t_msg-number = 356.
        ENDIF.
        APPEND t_msg.
        IF 1 = 2.
          MESSAGE e282(>3) WITH t_umb-gpart2 t_umb-vkont2.
          MESSAGE e356(>3) WITH t_umb-gpart2 t_umb-vkont2.
          MESSAGE e357(>3) WITH t_umb-gpart2 t_umb-vkont2.
        ENDIF.
      ENDIF.
      set extended check on.

*   ENDIF.
    ELSE.
*>>> WvG 16.02.01: neue Funktionalität für Insurance
*<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<


    DESCRIBE TABLE t_fkkmako LINES sy-tfill.

*-mindestens ein Posten befindet sich in Mahnung
    IF sy-tfill > 0.
      t_msg-type   = 'E'.
      t_msg-id     = '>3'.
      t_msg-number = 282.
      t_msg-msgv1  = t_umb-gpart1.
      t_msg-msgv2  = t_umb-vkont1.
      t_msg-msgv3  = space.
      t_msg-msgv4  = space.
      APPEND t_msg.
      IF 1 = 2.
        MESSAGE e282(>3) WITH t_umb-gpart1 t_umb-vkont1.
      ENDIF.
    ENDIF.
*<<< WvG 15.02.01
    ENDIF.
*>>> WvG 15.02.01

  ENDLOOP.

*-- mindestens eine Meldung ---
  IF NOT t_msg[] IS INITIAL.
    SORT t_msg BY msgv1 msgv2.
    DELETE ADJACENT DUPLICATES FROM t_msg COMPARING msgv1 msgv2.
    MESSAGE e282(>3) WITH t_msg-msgv1 t_msg-msgv2 RAISING check_failure.
  ENDIF.

ENDFUNCTION.
