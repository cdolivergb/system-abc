
PROCESS BEFORE OUTPUT.
  MODULE liste_initialisieren.
  LOOP AT extract WITH CONTROL
  tctrl_v_tfk047l                      CURSOR nextline.
    MODULE liste_show_liste.
  ENDLOOP.
*
PROCESS AFTER INPUT.
  MODULE liste_exit_command AT EXIT-COMMAND.
  MODULE liste_before_loop.
  LOOP AT extract.
    MODULE liste_init_workarea.
    CHAIN.
      FIELD v_tfk047l-actfr.
      FIELD v_tfk047l-actfb.
      FIELD v_tfk047l-actyp.
      FIELD v_tfk047l-atext.
      FIELD v_tfk047l-ackey.
      FIELD v_tfk047l-xunit.
      MODULE set_update_flag ON CHAIN-REQUEST.
      MODULE check_entries_0240.
    ENDCHAIN.
    FIELD vim_marked MODULE liste_mark_checkbox.
    CHAIN.
      FIELD v_tfk047l-ackey.
      MODULE liste_update_liste.
    ENDCHAIN.
  ENDLOOP.
  MODULE liste_after_loop.
