*-------------------------------------------------------------------
***INCLUDE LFKMAPAR .
*
*  zentrales Include zur Ablage der Mahnparamter
*-------------------------------------------------------------------

**&--------------------------------------------------------------------*
**&      Form  PARAMETER_IMPORT_FROM_RFDT
**&--------------------------------------------------------------------*
**       Importiert die Parameter aus der Standarddatenbank
*
**       mit dem Schlüssel Laufkey und stellt Sie dem Programm zur
**       Verfügung.
**---------------------------------------------------------------------*
*FORM PARAMETER_IMPORT_FROM_RFDT.
*
*  IMPORT P_ITCPO P_XPRINT P_UPDATE
*         FROM DATABASE RFDT(KK) ID LAUFKEY_PRN.
*
*  IMPORT FKKMA_PARA
*         T_GPART T_VKONT T_BUKRS
*         T_JOBN
*         TAB_EXPR TAB_RANGE TAB_WHERE TAB_TABLES TAB_FIELDS
*         P_GPART P_VKONT P_FKKPROT
*         FROM DATABASE RFDT(KK) ID LAUFKEY.
*
*ENDFORM.                    " PARAMETER_IMPORT_FROM_RFDT

**&--------------------------------------------------------------------*
**&      Form  PARAMETER_EXPORT_TO_RFDT
**&--------------------------------------------------------------------*
**       Exportiert die Parameter in die Standarddatenbank
**       mit dem Schlüssel Laufkey.
**---------------------------------------------------------------------*
*FORM PARAMETER_EXPORT_TO_RFDT.
*
*  EXPORT VERSION FKKMA_PARA
*         T_GPART T_VKONT T_BUKRS
*         T_JOBN
*         TAB_EXPR TAB_RANGE TAB_WHERE TAB_TABLES TAB_FIELDS
*         P_GPART P_VKONT P_FKKPROT
*         TO DATABASE RFDT(KK) ID LAUFKEY.
*
*ENDFORM.
