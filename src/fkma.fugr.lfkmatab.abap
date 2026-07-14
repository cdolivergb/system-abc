*----------------------------------------------------------------------*
*   INCLUDE LFKMATAB                                                   *
*----------------------------------------------------------------------*

*------- Key der Parameter ---------------------------------------------
DATA:    VERSION(4)    TYPE N           VALUE 2,
         BEGIN OF LAUFKEY,
           TCODE(4)    TYPE C           VALUE 'FPM1',
           LAUFD       LIKE FKKMAS-LAUFD,
           LAUFI       LIKE FKKMAS-LAUFI,
           OBJKT(4)    TYPE C           VALUE 'PARA',
         END OF LAUFKEY.

DATA:    BEGIN OF LAUFKEY_PRN,
           TCODE(4)    TYPE C           VALUE 'FPM1',
           LAUFD       LIKE FKKMAS-LAUFD,
           LAUFI       LIKE FKKMAS-LAUFI,
           OBJKT(4)    TYPE C           VALUE 'PPRN',
         END OF LAUFKEY_PRN.

*------- Eingrenzung des Datenvolumen ----------------------------------
DATA:    T_BUKRS LIKE IBUKRS OCCURS 0 WITH HEADER LINE,
         T_GPART LIKE IGPART OCCURS 0 WITH HEADER LINE,
         T_VKONT LIKE IVKONT OCCURS 0 WITH HEADER LINE.

*------- Zusatzprotokoll
DATA:    P_GPART   LIKE IGPART OCCURS 0 WITH HEADER LINE,
         P_VKONT   LIKE IVKONT OCCURS 0 WITH HEADER LINE,
         P_FKKPROT LIKE FKKPROT.

*------- Druckparameter für den export
DATA:    P_ITCPO   LIKE ITCPO,
         P_XPRINT  LIKE BOOLE-BOOLE,
         P_UPDATE  LIKE BOOLE-BOOLE.


*------- Weitere Parameter ---------------------------------------------
TABLES:  FKKMA_PARA.


*------- Parameter für Technische Info
DATA:    T_JOBN        LIKE FKKDIJOBN OCCURS 0 WITH HEADER LINE.


*------- Tabellen der Feld-Selektionen ---------------------------------
TYPE-POOLS RSDS.
DATA:    TAB_EXPR            TYPE RSDS_TEXPR,    " zum erneuten Aufruf
         TAB_RANGE           TYPE RSDS_TRANGE,   " für IN-Abfragen
         TAB_WHERE           TYPE RSDS_TWHERE.   " für WHERE-Abfragen

DATA:    TAB_FIELDS    LIKE RSDSFIELDS OCCURS 0 WITH HEADER LINE,
         TAB_TABLES    LIKE RSDSTABS   OCCURS 1 WITH HEADER LINE.

DATA:    H_FGKEY       LIKE RSDSQCAT,        "Freie Selektion
         H_SELID       LIKE RSDYNSEL-SELID.  "Freie Selektion

*---------------------------------------------------------------------*
*        where used list for import, export, move                     *
*---------------------------------------------------------------------*
*        FKK_FPMA_PARAMETERS_COMPARE                                  *
*        FKK_FPMA_PARAMETERS_CONVERT                                  *
*        FKK_FPMA_PARAMETERS_EXPORT (FORM PARAMETER_EXPORT)           *
*        FKK_FPMA_PARAMETERS_IMPORT (FORM PARAMETER_IMPORT)           *
*        FKK_FPMA_PARAMETERS_GET                                      *
*        FKK_FPMA_PARAMETERS_PUT                                      *
*        FKK_FPMA_PARAMETERS_REFRESH                                  *
*        FKK_FPMA_PARAMETERS_RETAIN                                   *
*---------------------------------------------------------------------*


*------- Tabelle für die Feldnamen der Jobstatusanzeigen
DATA:    T_DFIES        LIKE DFIES OCCURS 1 WITH HEADER LINE.
                                       "field name (long texts)
