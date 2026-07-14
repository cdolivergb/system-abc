
PROCESS BEFORE OUTPUT.
  MODULE detail_init.

* modification begin
  MODULE matxt_init_pbo_101.
  MODULE mvtxt_init_pbo_101.
  MODULE screen_tvs047a_pbo.
* modification end

PROCESS AFTER INPUT.
  MODULE detail_exit_command AT EXIT-COMMAND.
  MODULE detail_set_pfstatus.
  CHAIN.
    FIELD v_tfk047a-mahnv .
    FIELD v_tfk047a-mvtyp .
    FIELD v_tfk047a-altmv .
    FIELD v_tfk047a-altmv2 .
    FIELD v_tfk047a-vlmst .
    FIELD v_tfk047a-xdlod .
    FIELD v_tfk047a-xmfac .
    FIELD v_tfk047a-mfcid .
    FIELD v_tfk047a-mtext .
    FIELD v_tfk047a-not_lower_dl .
    FIELD v_tfk047a-vbgut .
    MODULE set_update_flag ON CHAIN-REQUEST.
  ENDCHAIN.
  CHAIN.
    FIELD v_tfk047a-mahnv .
    MODULE detail_pai.
  ENDCHAIN.
