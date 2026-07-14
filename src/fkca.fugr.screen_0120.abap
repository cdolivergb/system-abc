
PROCESS BEFORE OUTPUT.

  MODULE detail_init.

  MODULE chg_init_pbo.

  MODULE matxt_init_pbo_120.

  MODULE mttxt_init_pbo_120.
*
PROCESS AFTER INPUT.

  MODULE detail_exit_command AT EXIT-COMMAND.

  MODULE detail_set_pfstatus.

  CHAIN.
    FIELD v_tfk047b-chgid.
    FIELD v_tfk047b-chgt1.
    FIELD v_tfk047b-chgt2.
    FIELD v_tfk047b-chgt3.

    MODULE chg_init_pai.
  ENDCHAIN.

  CHAIN.
    FIELD v_tfk047b-mtext.
    FIELD v_tfk047b-ikey.
    FIELD v_tfk047b-icalc.
    FIELD v_tfk047b-ipost.
* field v_tfk047b-xmsus.
    FIELD v_tfk047b-xnbgm.
    FIELD v_tfk047b-xmfak.
    FIELD v_tfk047b-xextm.
    field v_tfk047b-xdsuc.
    FIELD v_tfk047b-bonig.
    FIELD v_tfk047b-xaend.
    FIELD v_tfk047b-xpost.
    FIELD v_tfk047b-frist.
    FIELD v_tfk047b-rhyth.
    FIELD v_tfk047b-vertg.
    FIELD v_tfk047b-mahns.
    FIELD v_tfk047b-mstyp.
    FIELD v_tfk047b-chgid.
    FIELD v_tfk047b-chgt1.
    FIELD v_tfk047b-chgt2.
    FIELD v_tfk047b-chgt3.
    FIELD v_tfk047b-avert.
    FIELD v_tfk047b-arhyt.
    FIELD v_tfk047b-mempf.
    FIELD v_tfk047b-intfirst.
    FIELD v_tfk047b-minpz.
    FIELD v_tfk047b-newdc.

    MODULE set_update_flag ON CHAIN-REQUEST.
  ENDCHAIN.

  CHAIN.
    FIELD v_tfk047b-mahns.
    FIELD v_tfk047b-mahnv.

    MODULE detail_pai.
  ENDCHAIN.

PROCESS ON VALUE-REQUEST.
  FIELD  v_tfk047b-mahnv MODULE vcl_help_values.


