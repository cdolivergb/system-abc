*---------------------------------------------------------------------*
*   INCLUDE LFKMAFV0                                                  *
*---------------------------------------------------------------------*

**&--------------------------------------------------------------------*
**&      Form  VERARBEITUNG_D0200
**&--------------------------------------------------------------------*
*form verarbeitung_d0200.
*
** Einlesen der Mahnhistorie fuer GPartner
*  call function 'FKK_READ_DUNNING_HISTORY'
*       exporting
*            gpart          = fkkmako-gpart
*            cancelled_also = 'X'
*       tables
*            i_fkkmako      = gt_fkkmako
*            i_fkkmaze      = gt_fkkmaze
*       exceptions
*            not_found      = 01.
*  if sy-subrc ne 0.
*    message e202 with fkkmako-gpart raising history_not_found.
*  else.
*    perform mahnhistorie_anzeigen.
*  endif.
*
*endform.                               " VERARBEITUNG_D0200

**&--------------------------------------------------------------------*
**&      Form  FILL_EXCLUDE_TABLE_0500
**&--------------------------------------------------------------------*
*form fill_exclude_table_0500.
*
*  refresh excltab.
*  if not fkkmako-mdrkd is initial or xdisplay_0500 = 'X'.
*    excltab-okcode = 'EDIT'. append excltab.
*  endif.
*  if h_display_0500 = 'X'.
*    excltab-okcode = 'SAVE'. append excltab.
*  endif.
*
*endform.                               " FILL_EXCLUDE_TABLE_0500

**&--------------------------------------------------------------------*
**&      Form  MODIFY_SCREEN_0500
**&--------------------------------------------------------------------*
*form modify_screen_0500.
*
*  loop at screen.
*    if h_display_0500 = 'X'.
*      screen-input = 0.
*    else.
*      if screen-group1 = 'E'.
*        screen-input = 1.
*      endif.
*    endif.
*    modify screen.
*  endloop.
*
*endform.                               " MODIFY_SCREEN_0500

*&---------------------------------------------------------------------*
*&      Form  COMMAND_SAVE_0500
*&---------------------------------------------------------------------*
form command_save_0500.

*-Prüfung, ob nicht über dem zu stornierenden FKKMAKO-Eintrag
*-noch eine Eintrag mit höherer Mahnstufe existiert
*  break voigtp.
  data: higher_fkkmaze like fkkmaze occurs 10 with header line.
  data: higher_fkkmako like fkkmako occurs 10 with header line.
  clear  higher_fkkmaze.
  clear  higher_fkkmako.
  refresh  higher_fkkmaze.
  refresh  higher_fkkmako.

  loop at gt_fkkmaze.
    select * from fkkmaze into table higher_fkkmaze
                               where gpart = gt_fkkmaze-gpart
                               and   vkont = gt_fkkmaze-vkont
                               and   opbel = gt_fkkmaze-opbel
                               and   opupw = gt_fkkmaze-opupw
                               and   opupk = gt_fkkmaze-opupk
                               and   opupz = gt_fkkmaze-opupz
                               and   mahnv = gt_fkkmaze-mahnv
                               and   mahns > gt_fkkmaze-mahns
                               and   xmsto = space
                               and   mansp = space.
    if sy-subrc = 0.
      loop at  higher_fkkmaze.
        select * from fkkmako into table higher_fkkmako
                                  where laufd = higher_fkkmaze-laufd
                                  and   laufi = higher_fkkmaze-laufi
                                  and   gpart = higher_fkkmaze-gpart
                                  and ( vkont = higher_fkkmaze-vkont
                                   or   vkont = space )
                                  and   mazae = higher_fkkmaze-mazae
                                  and   ausdt > fkkmako-ausdt"21.06.
                                  and   mdrkd <> '00000000'
                                  and   xmsto = ' '.
        if sy-subrc = 0.
          message e324(>3) with  higher_fkkmaze-opbel
                                 higher_fkkmaze-opupw
                                 higher_fkkmaze-opupk
                                 higher_fkkmaze-opupz.
        endif.
      endloop.
    endif.
  endloop.

*-set storno sign
  if fkkmako-xmsto = 'X'.
*-Mahngruppe schon storniert?
    message e325(>3).
*  ELSE.                        "!!!!
*    FKKMAKO-XMSTO = 'X'.       "!!!!
  endif.

*  LOOP AT gt_fkkmaze.           "!!!!
*    gt_fkkmaze-XMSTO = 'X'.     "!!!!
*    MODIFY gt_fkkmaze.          "!!!!
*  ENDLOOP.

  clear gt_fkkmaze.
  gt_fkkmako = fkkmako.
*  MODIFY FKKMAKO FROM I_FKKMAKO.   "!!!!

  call function 'FKK_GET_APPLICATION'
       importing
            e_applk = g_applk.
* FIKEY für Gebührenstorno
  data: fikey like dfkkko-fikey.
  data: subrc like sy-subrc.

*-get and check fikey
  perform get_fikey using g_applk
                          '02'
                    changing fikey.
  perform check_fikey_n using fikey
                              'X'
                     changing subrc.

* Coding jetzt in Funktionsbaustein übernommen
  call function 'FKK_REVERSE_DUNNING_HIST_ENTRY'
       exporting
            i_fkkmako     = gt_fkkmako
            i_applk       = g_applk
            i_fikey       = fikey
       tables
            it_fkkmaze    = gt_fkkmaze
       exceptions
            error_message = 1
            others        = 2.
  if sy-subrc <> 0.
    message id sy-msgid type 'E' number sy-msgno
            with sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    set screen 0.
    leave screen.
  else.
    commit work.
    message i267(>3) with gt_fkkmako-laufd gt_fkkmako-laufi
                          gt_fkkmako-gpart gt_fkkmako-vkont.

* Daten für die Anzeige zurückgeben
    fkkmako-xmsto = 'X'.

    loop at gt_fkkmaze.
      gt_fkkmaze-xmsto = 'X'.
      modify gt_fkkmaze.
    endloop.
  endif.

endform.                               " COMMAND_SAVE_0500

**&-------------------------------------------------------------------*
**&      Form  COMMAND_TTTT
**&-------------------------------------------------------------------*
*form command_tttt.
*
*  data: i_update.
*
**-Parameter Kopiervorlage ?
*  check fkkmahnv-xmust <> 'X'.
*
**-Ein eventuell zuerst erfolgte paralleler Probedruck blockiert noch
**-die Intervalle: Loeschen
*  concatenate fkkmas-laufd fkkmas-laufi into h_progid.
**-erstmal die zeitlich gebildeten Intervalle loeschen
**-Delete Eintraege in DI Jobtable
*  call function 'FKK_JOBTAB_DELETE_ENTRIES'
*      exporting
*           i_progn            = d_progn
*           i_progid           = h_progid
*           i_del_tbtco        = 'X'
*           i_select_from_list = ' '
**    tables
**         T_JOBNO            =
*      exceptions
*           delete_failed      = 1
*           others             = 2.
*
**-Delete the tmp Intervalls
*  call function 'FKK_DI_TMPCOPY_DELETE'
*       exporting
*            i_progn       = d_progn
*            i_progid      = h_progid
*       exceptions
*            enqueue_error = 1
*            invalid_input = 2
*            others        = 3.
*
**-Kein Debugging Modus
*  if xdebug is initial.
*    call function 'FKK_FPM1_START_DISPATCHER_PRIN'
*         exporting
*              i_strdt                 = fkkmas-strdt
*              i_strzt                 = fkkmas-strzt
*              i_xstrf                 = fkkmas-xstrf
*              i_xdialog               = 'X'
*              i_update                = 'X'
**>>>>>> 13.06.99 StGr
**             i_itcpo                 = itcpo
**<<<<<< 13.06.99 StGr
*         exceptions
*              locked                  = 1
*              required_entry_not_made = 2
*              cancelled               = 3
*              system_failure          = 4
*              others                  = 5.
*    if sy-subrc eq 0.
*      message s157(f0).                "Mahndruck ist eingeplant
*    else.
*      if sy-subrc = 3.
**            User cancelled job
**            message id sy-msgid type 'S' number sy-msgno
**                    with sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
*      else.
*        message id sy-msgid type 'E' number sy-msgno
*                with sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
*      endif.
*    endif.
*
**-Debugging Modus
*  else.
*    call function 'FKK_FPM1_START_DISPATCHER_PRIN'
*         exporting
*              i_xstrf   = 'X'
*              i_xdialog = space
*              i_update  = 'X'
*              i_itcpo   = itcpo.
*  endif.
*
*endform.                               " COMMAND_TTTT

*&---------------------------------------------------------------------*
*&      Form  CHECK_FIKEY
*&---------------------------------------------------------------------*
form check_fikey_n using    i_fikey like fkkko-fikey
                          i_open_on_request like boole-boole
                 changing c_subrc like syst-subrc.

  call function 'FKK_FIKEY_CHECK'
       exporting
            i_fikey           = i_fikey
            i_open_on_request = i_open_on_request
       exceptions
            error_message     = 1.
  if sy-subrc = 0.
    c_subrc = sy-subrc.
    exit.
  endif.
  if sy-subrc = 1 and
     sy-msgno = 38.

    call function 'FKK_FIKEY_OPEN'
         exporting
              i_fikey       = i_fikey
         exceptions
              error_message = 1.
    c_subrc = sy-subrc.
    exit.
  else.
    c_subrc = sy-subrc.
  endif.
endform.                               " CHECK_FIKEY

*&---------------------------------------------------------------------*
*&      Form  GET_FIKEY
*&---------------------------------------------------------------------*
form get_fikey using i_applk like fkkop-applk
                     herkf like fkkko-herkf
               changing c_fikey like fkkko-fikey.

*-declaration
*  data: subrc like syst-subrc.
  data: t_fbstab like tfkfbc  occurs 1  with header line.

*-get function
  perform function_module_determine tables t_fbstab
                             using i_applk '1113'.

* for cross reference purpose only
  set extended check off.
  if 1 = 2.
    call function 'FKK_SAMPLE_1113'.
  endif.
  set extended check on.

*-execute function
  loop at t_fbstab.
    call function t_fbstab-funcc
         exporting
              i_herkf = herkf
         importing
              e_fikey = c_fikey
         exceptions
              others  = 1.
*    if sy-subrc ne 0.
*      message id sy-msgid type 'E' number sy-msgno  with
*        sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 raising system_error.
*    endif.
*   RAISING not allowed in form-routine (GD 22.01.2001)
    if sy-subrc ne 0.
      message id sy-msgid type 'E' number sy-msgno  with
        sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    endif.
  endloop.

*-check fikey
* perform check_fikey using c_fikey changing subrc.

endform.

*&---------------------------------------------------------------------*
*&      Form  FUNCTION_DETERMINE
*&---------------------------------------------------------------------*
form function_module_determine tables t_fbstab structure tfkfbc
                        using  i_applk like fkkop-applk
                               i_fbeve like tfkfbm-fbeve.

*-declaration
  clear t_fbstab.
  refresh t_fbstab.

  if i_applk is initial.
*   Determine application
    call function 'FKK_GET_APPLICATION'
         importing
              e_applk = i_applk.
  endif.
* Get the event function module(s)
  call function 'FKK_FUNC_MODULE_DETERMINE'
       exporting
            i_fbeve  = i_fbeve
            i_applk  = i_applk
       tables
            t_fbstab = t_fbstab.
  read table t_fbstab index 1.
  if sy-subrc <> 0.
    message e209(>3) with i_fbeve.
  endif.

endform.                               " FUNCTION_DETERMINE
