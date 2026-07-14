process before output.
 call subscreen navigation including vim_sbscr_prog vim_sbscr_dnum.
 module liste_initialisieren.
 loop at extract with control tctrl_v_tfk047c  cursor nextline.
   module liste_show_liste.
 endloop.
 module fill_substflds.
 module matxt_init_pbo_130.
 module mstxt_init_pbo_130.
*
process after input.
 module liste_exit_command at exit-command.
 module liste_before_loop.
 loop at extract.
   module liste_init_workarea.
   chain.
    field v_tfk047c-minbt.
    field v_tfk047c-waers.
    module set_update_flag on chain-request.
   endchain.
   field vim_marked module liste_mark_checkbox.
   chain.
    field v_tfk047c-waers.
    module liste_update_liste.
   endchain.
 endloop.
 call subscreen navigation.
 module liste_after_loop.
