FUNCTION FKK_SAMPLE_0350_SBHINWEIS.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_TFK047L) LIKE  TFK047L STRUCTURE  TFK047L
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"      T_FKKMAKT STRUCTURE  FKKMAKT
*"      T_FKKOP STRUCTURE  FKKOP
*"      T_FKKOPK STRUCTURE  FKKOPK
*"      T_FIMSG STRUCTURE  FIMSG
*"  CHANGING
*"     VALUE(C_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     VALUE(C_FKKKO) LIKE  FKKKO STRUCTURE  FKKKO
*"----------------------------------------------------------------------

*-Funktionsbaustein dient als Muster zum Versenden von Sachbearbeiter-
*-nachrichten. Zur Zeit wird ein fest vorgegebener Text an den Starter
*-des Mahnlaufes geschickt.

*-Deklaration----------------------------------------------------------
*-Einfache Liste mit Spaltentraeger 255--------------------------------
DATA: OBJCONT LIKE SOLISTI1 OCCURS 20 WITH HEADER LINE.
*-Struktur der API Empfaengerliste-------------------------------------
DATA: RECLIST LIKE SOMLRECI1 OCCURS 5 WITH HEADER LINE.
*-Daten, die bei einem Objekt geaendert werden koennen-----------------
*-Diese Struktur muss die Eigenschaften des zu versendenden Dokuments--
*-enthalten
DATA: DOC_CHNG LIKE SODOCCHGI1.
*-aktuelle Zeile-------------------------------------------------------
DATA: ENTRIES LIKE SY-TABIX.
DATA  RETURN_CODE LIKE SY-SUBRC.

*-Programmbeginn-------------------------------------------------------
*-fill the document----------------------------------------------------
*-Name des Dokumentes
DOC_CHNG-OBJ_NAME = I_TFK047L-ACTFR.
*-Titel des Dokuments
CONCATENATE text-001                  " 'SB-Hinweis: Mahnlauf'
             C_FKKMAKO-LAUFD
             C_FKKMAKO-LAUFI
             INTO DOC_CHNG-OBJ_DESCR
             SEPARATED BY SPACE.

*-Vertrauliches Dokument
*doc_chng-sensitivty = 'P'.

*-Inhalt des Dokuments-------------------------------------------------
*-zur Zeit fest vorgegeben
* 'Folgendes Vertragsverhältnis wurde in o.g. Mahnlauf gemahnt:'.
OBJCONT = text-002.
APPEND OBJCONT.
OBJCONT = '   '.
APPEND OBJCONT.
CONCATENATE text-003                       " 'Geschäftspartner:'
             C_FKKMAKO-GPART  INTO OBJCONT SEPARATED BY SPACE.
APPEND OBJCONT.
CONCATENATE text-004                       " 'Vertragkonto    :'
             C_FKKMAKO-VKONT  INTO OBJCONT SEPARATED BY SPACE.
APPEND OBJCONT.
CONCATENATE text-005                       " 'Vertragsnummer  :'
             C_FKKMAKO-VTREF  INTO OBJCONT SEPARATED BY SPACE.
APPEND OBJCONT.
OBJCONT = '   '.
APPEND OBJCONT.
OBJCONT = text-006.
* Bitte überprüfen Sie, ob das Ergebnis des Mahnlaufes in Ordnung ist.
APPEND OBJCONT.
OBJCONT = text-007.
* Hierbei ist besonders wichtig, daß alle vorgesehenen Mahnaktivitäten
APPEND OBJCONT.
OBJCONT = text-008.
* korrekt durchgeführt wurden.
APPEND OBJCONT.
OBJCONT = '   '.
APPEND OBJCONT.
OBJCONT = text-009.
* Mit freundlichen Grüßen
APPEND OBJCONT.
OBJCONT = text-010.
* Ihr Mahnlauf im FICA
APPEND OBJCONT.
DESCRIBE TABLE OBJCONT LINES ENTRIES.
READ TABLE OBJCONT INDEX ENTRIES.

*-Größe eines SAPoffice Dokumentes (für API1)--------------------------
DOC_CHNG-DOC_SIZE = ( ENTRIES - 1 ) * 255 + STRLEN( OBJCONT ).

*-fill the receiver list-----------------------------------------------
*-Name des Empfaengers
RECLIST-RECEIVER = SY-UNAME.
*-Kennzeichen fuer einen Adressaten B = SAP-Benutzer, U = Internetadress
RECLIST-REC_TYPE = 'B'.
*-expressversand
RECLIST-EXPRESS = ' '.
APPEND RECLIST.

*-send the document----------------------------------------------------
CALL FUNCTION 'SO_NEW_DOCUMENT_SEND_API1'
     EXPORTING
          DOCUMENT_DATA              = DOC_CHNG
          DOCUMENT_TYPE              = 'RAW'
          PUT_IN_OUTBOX              = ' '
*    IMPORTING
*         SENT_TO_ALL                =
*         NEW_OBJECT_ID              =
     TABLES
*         OBJECT_HEADER              =
          OBJECT_CONTENT             = OBJCONT
*         OBJECT_PARA                =
*         OBJECT_PARB                =
          RECEIVERS                  = RECLIST
     EXCEPTIONS
          TOO_MANY_RECEIVERS         = 1
          DOCUMENT_NOT_SENT          = 2
          OPERATION_NO_AUTHORIZATION = 4
          OTHERS                     = 99.

CASE SY-SUBRC.
  WHEN 0.
    LOOP AT RECLIST.
      IF RETURN_CODE = 0.

*-Message--------------------------------------------------------------
  PERFORM MESSAGE_APPEND USING '>3' 'S' '274' '2'
          RECLIST-RECEIVER SPACE SPACE SPACE '8'
          CHANGING T_FIMSG.
  APPEND T_FIMSG.
*-Verwendungsnachweis---------------------------------------------------
  SET EXTENDED CHECK OFF.
  IF 1 = 2. MESSAGE S274(>3). ENDIF.
  SET EXTENDED CHECK ON.

      ELSE.

*-Message--------------------------------------------------------------
  PERFORM MESSAGE_APPEND USING '>3' 'S' '275' '2'
          RECLIST-RECEIVER SPACE SPACE SPACE '8'
          CHANGING T_FIMSG.
  APPEND T_FIMSG.
*-Verwendungsnachweis---------------------------------------------------
  SET EXTENDED CHECK OFF.
  IF 1 = 2. MESSAGE S275(>3). ENDIF.
  SET EXTENDED CHECK ON.

      ENDIF.
    ENDLOOP.
  WHEN 1.

*-Message--------------------------------------------------------------
  PERFORM MESSAGE_APPEND USING '>3' 'S' '276' '2'
          SPACE SPACE SPACE SPACE '8'
          CHANGING T_FIMSG.
  APPEND T_FIMSG.
*-Verwendungsnachweis---------------------------------------------------
  SET EXTENDED CHECK OFF.
  IF 1 = 2. MESSAGE S276(>3). ENDIF.
  SET EXTENDED CHECK ON.

  WHEN 2.

*-Message--------------------------------------------------------------
  PERFORM MESSAGE_APPEND USING '>3' 'S' '277' '2'
          SPACE SPACE SPACE SPACE '8'
          CHANGING T_FIMSG.
  APPEND T_FIMSG.
*-Verwendungsnachweis---------------------------------------------------
  SET EXTENDED CHECK OFF.
  IF 1 = 2. MESSAGE S277(>3). ENDIF.
  SET EXTENDED CHECK ON.

  WHEN 4.

*-Message--------------------------------------------------------------
  PERFORM MESSAGE_APPEND USING '>3' 'S' '278' '2'
          SPACE SPACE SPACE SPACE '8'
          CHANGING T_FIMSG.
  APPEND T_FIMSG.
*-Verwendungsnachweis---------------------------------------------------
  SET EXTENDED CHECK OFF.
  IF 1 = 2. MESSAGE S278(>3). ENDIF.
  SET EXTENDED CHECK ON.

  WHEN OTHERS.
    MESSAGE S279(>3).
*-Message--------------------------------------------------------------
  PERFORM MESSAGE_APPEND USING '>3' 'S' '279' '2'
          SPACE SPACE SPACE SPACE '8'
          CHANGING T_FIMSG.
  APPEND T_FIMSG.
*-Verwendungsnachweis---------------------------------------------------
  SET EXTENDED CHECK OFF.
  IF 1 = 2. MESSAGE S279(>3). ENDIF.
  SET EXTENDED CHECK ON.


ENDCASE.


ENDFUNCTION.
