FUNCTION FKK_REVERSE_DUNNING_CORR.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_FKKMAKO) TYPE  FKKMAKO
*"     VALUE(I_UPDATE_TASK) TYPE  XFELD DEFAULT SPACE
*"  EXCEPTIONS
*"      NO_CORRESPONDENCE_FOUND
*"      ALREADY_PRINTED
*"----------------------------------------------------------------------
  DATA:
    LV_DFKKCOHI     TYPE DFKKCOHI.

*------- read correspondence header
  SELECT SINGLE COKEY
                FROM  DFKKCOH
                INTO  CORRESPONDING FIELDS OF LV_DFKKCOHI
                WHERE COTYP = '0003'
                AND   LAUFD = I_FKKMAKO-LAUFD
                AND   LAUFI = I_FKKMAKO-LAUFI
                AND   GPART = I_FKKMAKO-GPART
                AND   VKONT = I_FKKMAKO-VKONT.
  IF SY-SUBRC NE 0.
    MESSAGE E811(>W) WITH I_FKKMAKO-GPART RAISING NO_CORRESPONDENCE_FOUND.
  ENDIF.

*------- read correspondence history record
  SELECT SINGLE * FROM  DFKKCOHI
                  INTO  LV_DFKKCOHI
                  WHERE COTYP = '0003'
                  AND   GPART = I_FKKMAKO-GPART
                  AND   VKONT = I_FKKMAKO-VKONT
                  AND   COKEY = LV_DFKKCOHI-COKEY.
  IF SY-SUBRC NE 0.
    MESSAGE E811(>W) WITH I_FKKMAKO-GPART RAISING NO_CORRESPONDENCE_FOUND.
  ELSEIF LV_DFKKCOHI-TECH_STATUS EQ 'PT'
  OR     LV_DFKKCOHI-TECH_STATUS EQ 'RP'.
    MESSAGE E812(>W) WITH I_FKKMAKO-GPART RAISING ALREADY_PRINTED.
  ENDIF.

*------- call reversal
  CALL FUNCTION 'FKKCORR_DFKKCOH_DELETE_CORR'
    EXPORTING
      I_IN_UPDATE_TASK = I_UPDATE_TASK
    CHANGING
      CS_DFKKCOHI      = LV_DFKKCOHI
    EXCEPTIONS
      OTHERS           = 0.
ENDFUNCTION.
