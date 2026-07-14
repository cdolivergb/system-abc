*----------------------------------------------------------------------*
*   INCLUDE LFKMAFM0                                                   *
*----------------------------------------------------------------------*
*----------------------------------------------------------------------*
*   FKK_DUNNING_HISTORIE
**----------------------------------------------------------------------
*

**&--------------------------------------------------------------------*
**&      Form  MAHNHISTORIE_ANZEIGEN
**&--------------------------------------------------------------------*
*form mahnhistorie_anzeigen.
*
*  export gt_fkkmako gt_fkkmaze to memory id 'KK'.
*
*  submit rfkkma02 with gpart = fkkmako-gpart
*                  with vkont = fkkmako-vkont
**                 with memory = 'X'
*    and return.
*
*endform.                    " MAHNHISTORIE_ANZEIGEN

**---------------------------------------------------------------------*
**      Form  MAHNDATEN_ENTSPERREN                                     *
**---------------------------------------------------------------------*
**      Entsperren der Mahndaten                                       *
**---------------------------------------------------------------------*
*form mahndaten_entsperren.
*
*
*  call function 'DEQUEUE_ALL'.
*
**  call function 'DEQUEUE_EFKKMAHNV'
**       exporting
**            laufi = enq-laufi
**            laufd = enq-laufd.
*  enq-laufd = space.
*  enq-laufi = space.
*
*endform.

**--------------------------------------------------------------------*
**      Form  MAHNDATEN_SPERREN                                        *
**--------------------------------------------------------------------*
**      Sperren der bearbeiteten Mahndaten                             *
**--------------------------------------------------------------------*
*form mahndaten_sperren using i_xerror like boole-boole.
*
*  call function 'ENQUEUE_EFKKMAHNV'
*       exporting
*            laufi          = fkkmas-laufi
*            laufd          = fkkmas-laufd
*       exceptions
*            foreign_lock   = 4
*            system_failure = 8.
*  rcode = sy-subrc.
*  case rcode.
*    when 4.
*      if i_xerror = space.
*        message s423(>3) with fkkmas-laufd fkkmas-laufi.
*        "Mahnlauf &1 &2 ist von einem Benutzer gesperrt
*      else.
*        message e423(>3) with fkkmas-laufd fkkmas-laufi.
*        "Mahnlauf &1 &2 ist von einem Benutzer gesperrt
*        "die besser Nachricht waere hier: Nur Anzeige moeglich
*      endif.
*    when 8.
*      message e149(f0).
*      "Sperren ist zur Zeit nicht möglich - bitte erneut versuchen
*  endcase.
*  enq-laufd = fkkmas-laufd.
*  enq-laufi = fkkmas-laufi.
*endform.

**&--------------------------------------------------------------------*
**&      Form  MODIFY_SCREEN_0300
**&--------------------------------------------------------------------*
**       Aktivieren bzw. deaktivieren von Dynpro Feldern. Dabbei sind
**       die Push-Buttons immer aktiv und die Felder für laufdatum
**       und laufid immer inaktiv
**---------------------------------------------------------------------*
*form modify_screen_0300.
*  loop at screen.
*    if status-anz = 'X'.
*      if screen-group2 <> 'X'.         "Buttons aktiv lassen
*        screen-input = 0.
*      endif.
*    else.
*      if screen-group1 <> 'X'.         "Laufd + Laufi inaktiv
*        screen-input = 1.
*      endif.
*    endif.
*    if fkkmahnv-xmust <> 'X' and screen-group3 = 'X'.
*      screen-input     = 0.
*      screen-output    = 0.
*      screen-invisible = 1.
*    endif.
*    modify screen.
*  endloop.
** Position Cursor if neccesary
*  if not h_field is initial.
*    set cursor field h_field.
*    clear h_field.
*  endif.
*
*endform.                               " MODIFY_SCREEN_0300

*&---------------------------------------------------------------------*
*&      Form  MODIFY_SCREEN_0400
*&---------------------------------------------------------------------*
form modify_screen_0400.

  data: l_augst like dfkkop-augst,
        l_whgrp like dfkkop-whgrp,
        l_augbl like dfkkopw-augbl.
  data l_fkkmaze like fkkmaze. " old:  occurs 0 with header line.

  loop at screen.
    if h_display_0400 = 'X'.
      screen-input = 0.
    else.
      if screen-group1 = 'E'. " Field FKKMAZE-MAHNN new dunning level
*       screen-input = 1. " <= old version, field always for input
* >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
*       Look if item is in a cancelled dunning notice:
        if fkkmaze-xmsto = 'X'.
*         Dunning notice is cancelled.
          screen-input = 0.
          message i420(>3).
        else.
*         Dunning notice is not cancelled. Further checks neccessary.
*         Look if item is cleared:
          select single augst from dfkkop into l_augst where
                 opbel = fkkmaze-opbel and opupw = fkkmaze-opupw and
                 opupk = fkkmaze-opupk and opupz = fkkmaze-opupz.
          if sy-subrc <> 0.
*         "/ "/ Check repetition as well
            select single whgrp from dfkkop into l_whgrp where
                    opbel = fkkmaze-opbel and opupw = '000' and
                    opupk = fkkmaze-opupk and opupz = fkkmaze-opupz.
            if sy-subrc = 0.
              select single augbl from dfkkopw into l_augbl where
                      opbel = fkkmaze-opbel and whgrp = l_whgrp and
                      opupw = fkkmaze-opupw.
              if NOT l_augbl is INITIAL.
*             For a cleared item new dunning level can not be set:
                screen-input = 0.
                message i421(>3).
              endif.
            endif.
          endif.
          if l_augst = '9'.
*           For a cleared item new dunning level can not be set:
            screen-input = 0.
            message i421(>3).
          else.
*           Look if item is included in a newer dunning notice:
            select single * from fkkmaze into l_fkkmaze where
              ( laufd <> fkkmaze-laufd or  laufi <> fkkmaze-laufi ) and
                  gpart =  fkkmaze-gpart and vkont =  fkkmaze-vkont and
                  opbel =  fkkmaze-opbel and opupw =  fkkmaze-opupw and
                  opupk =  fkkmaze-opupk and opupz =  fkkmaze-opupz and
                  xmsto =  ' '          and ausdt > fkkmaze-ausdt. "EC *
            if sy-subrc = 4.
*             No newer dunning notice available.
*             Look if there is a dunning notice which is not older and
*             has a higher dunning level:
              select single * from fkkmaze into l_fkkmaze where
              ( laufd <> fkkmaze-laufd or  laufi <> fkkmaze-laufi ) and
                  gpart =  fkkmaze-gpart and vkont =  fkkmaze-vkont and
                  opbel =  fkkmaze-opbel and opupw =  fkkmaze-opupw and
                  opupk =  fkkmaze-opupk and opupz =  fkkmaze-opupz and
                  xmsto =  ' '           and ausdt >= fkkmaze-ausdt and
                  mahns > fkkmaze-mahns.  "EC *
              if sy-subrc = 0.
*               There is a dunning notice of this item with a higher
*               dunning level. Therefore new dunning level can
*               not be set:
                screen-input = 0.
                message i422(>3).
              else.
                screen-input = 1.
              endif.
            else.
*             Item from dunning line is included in a dunning notice
*             with a higher date of issue.
*             Therefore new dunning level can not be set:
              screen-input = 0.
              message i422(>3).
            endif.
          endif.
        endif.
* <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
      endif.
    endif.
    modify screen.
  endloop.

endform.                    " MODIFY_SCREEN_0400
