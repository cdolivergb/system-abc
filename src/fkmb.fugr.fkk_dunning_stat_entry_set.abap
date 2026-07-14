FUNCTION fkk_dunning_stat_entry_set.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"----------------------------------------------------------------------

* MAHN_STAT enthält nur Standard-Felder aus FKKMAKO. Deswegen
* ist der folgende Befehl unkritisch.
  MOVE-CORRESPONDING i_fkkmako TO mahn_stat.                "#EC ENHOK
  mahn_stat-anzahl = 1.
  TRY.                                "note 3097509
      COLLECT mahn_stat.
    CATCH cx_sy_arithmetic_overflow.
      CLEAR: mahn_stat.
      PERFORM message_append USING '>4' 'E' '469' space space
                                   space space '4'.
      SET EXTENDED CHECK OFF.
      IF 1 = 2. MESSAGE e469(>4). ENDIF.
      SET EXTENDED CHECK ON.
  ENDTRY.

ENDFUNCTION.
