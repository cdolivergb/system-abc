
PROCESS BEFORE OUTPUT.
  CALL SUBSCREEN navigation INCLUDING vim_sbscr_prog vim_sbscr_dnum.

  MODULE liste_initialisieren.
  LOOP AT extract WITH CONTROL tctrl_v_tfk047o  CURSOR nextline.

    MODULE liste_show_liste.
  ENDLOOP.

  MODULE fill_substflds.

  MODULE matxt_init_pbo_135.

  MODULE mstxt_init_pbo_135.
*
PROCESS AFTER INPUT.

  MODULE liste_exit_command AT EXIT-COMMAND.

  MODULE liste_before_loop.
  LOOP AT extract.

    MODULE liste_init_workarea.
    CHAIN.
      FIELD v_tfk047o-min_int.
      FIELD v_tfk047o-waers.

      MODULE set_update_flag ON CHAIN-REQUEST.
    ENDCHAIN.
    FIELD vim_marked MODULE liste_mark_checkbox.
    CHAIN.
      FIELD v_tfk047o-waers.

      MODULE liste_update_liste.
    ENDCHAIN.
  ENDLOOP.
  CALL SUBSCREEN navigation.

  MODULE liste_after_loop.
