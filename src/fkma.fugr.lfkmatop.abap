function-pool fkma message-id >3.

*---------------------------------------------------------------------*
* Tabellen
*---------------------------------------------------------------------*
tables: dfkkop.                        "Positionen z.Kontokorrrentbeleg
*        fkkditext,                     "Statustexte für Service
*        messa,                         "messagestruktur
*        fkkdijobt,                     "texte für statusanzeige
*        fkkdivari,                     "varianten zur parallelisierung
*        itcpo.                         "druckeroptionen

tables: fkkmahnv.                      "Mahnverwaltungssatz
*        fkkmas,                        "Arbeitsfelder
*        rfdt,                          "Indexdatei RF (Parameter)
*        usr01.                         "Vorschlagswerte für den User

tables: fkkmako,                       "Mahnhistorie Kopf
        fkkmaze.                       "Mahnhistorie Zeilen
*        fkkvkp.                        "Geschäftspartner im Konto
*
** Tabellen für die Parameterpflege
*tables: ibukrs,                        "Ranges für Buchungskreise
*        igpart,                        "selektion Geschäftspartner
*        ivkont.                        "selektion Vertragskonten
*
** Steuertabellen
tables: t001,                          "Buchungskreis
*        tbtco,                         "Job Zustandstabelle
*        tfk047a,                       "Mahnverfahren
*        tfk047b,                       "Mahnstufen
*        tfk047c,                       "Grenzbeträge
*        tfk047i,                       "Mahngebühren
*        tfk047f,                       "Mahngruppen
        tfk047l.                       "Aktivitätendefinition
*        tfk047m,                       "Aktivitätenzuordnung
*        tfk047n,                       "Mahngruppierung
*        tfk047s.                       "Mahnsperren
*
* Hilfsfelder

*---------------------------------------------------------------------*
* TYPES
*---------------------------------------------------------------------*
TYPES: tty_fkkmako TYPE fkkmako occurs 0,
       tty_fkkmaze TYPE fkkmaze occurs 0.

TYPES: BEGIN OF ty_arc_dunn,
         gpart      TYPE gpart_kk,
         vkont      TYPE vkont_kk,
         tfkkmako   TYPE tty_fkkmako,
         tfkkmaze   TYPE tty_fkkmaze,
       END OF  ty_arc_dunn,
       tty_arc_dunn TYPE TABLE OF ty_arc_dunn.

data: " h_fbtch(2) type n,                    "activity for auth.check
*      h_answer(1),
*      xvarigen like boole-boole,          "Variable für Tech. Settings
*      h_field(36) type c,                   "Für Get Cursor
*      xupdate(1),                           "mahnparameter geändert
      g_applk like fkkop-applk,            "application
*      h_ok_code(4),                         "OK-code Param-Dialog
*      h_date(10) type c,                    "Datum in der Meldung 207
*      h_time(10) type c,                     "Variable für zeiten
*      h_calc type p,                        "Berechnungen
*      tfill like sy-tfill,                 "Anzahl der Zeilen einer Tab
*      msgty like sy-msgty,                  "Messagetype
*      h_jobname like tbtcjob-jobname,       "Jobname d. Dispatchers
*      h_jobcount like tbtcjob-jobcount,
*      h_progid like fkkdihdtmp-progid,
*      h_print_aborted like boole-boole,
*      h_text006(6)   type c,                "text fields
*      h_text030(30)  type c,
*      xdebug         like boole-boole,      "flag for debugging
      xdisplay_0400  like boole-boole,      "nur anzeigen dynp 400(para)
      h_display_0400 like boole-boole.      "toggle edit/disp
*     xdisplay_0500  like boole-boole,      "nur anzeigen dynp 500(para)
*     h_display_0500 like boole-boole.      "toggle edit/disp
*data  lin type i.                           "Zaehler fuer fkkmako

* Hilfsfelder Customizing
  data: " _tfk047a   like tfk047a,
*         _tfk047b   like tfk047b,
        _t_tfk047b  like tfk047b  occurs 10 with header line,
        _t_tfk047c  like tfk047c  occurs 10 with header line,
        _t_tfk047o  like tfk047o  occurs 10 with header line,
        _t_tfk047l  like tfk047l  occurs 10 with header line,
        _t_tfk047lt like tfk047lt occurs 1  with header line,
        _t_tfk047m  like tfk047m  occurs 10 with header line,
        _t_tfk047n  like tfk047n  occurs 10 with header line.

* Constanten
constants: c_progn like fkkdihdtmp-progn value 'RFKKMA01'.
constants: d_progn like fkkdihdtmp-progn value 'RFKKMA03'.        "P

data:      akt_progn like fkkdihdtmp-progn.

* Buttons with dynamic icons
*data: bkmore like rscsel-sop_i,             "more icon for company
*      pmore  like rscsel-sop_i,             "more icon for partner
*      vmore  like rscsel-sop_i,             "more icon for account
*      sel_ic like rscsel-sop_i,             "icon für select optionen

* Constant Buttons
*      icon_enter like rscsel-sop_i,
*      icon_more  like rscsel-sop_i.

* TC for History -Storno Header-
controls tfkkmaze type tableview using screen 500.

*---------------------------------------------------------------------*
* Tabellen      ( BEGIN OF ... OCCURS )
*---------------------------------------------------------------------*
data: t_fbstab_0770   like tfkfbc occurs 1 with header line.
data  t_fbstab_0304   like tfkfbc occurs 1 with header line.

data  g_para_0300 type fkkma_0300.

include lfkmatab.

* Enqueue Argumente
data:    begin of enq,
           laufd   like f150v-laufd,
           laufi   like f150v-laufi,
         end of enq.

* Tabelle der nicht zulaessigen OK-Codes
data:    begin of excltab occurs 5,
           okcode(5) type c,
         end of excltab.

* Texttabelle fuer Statustexte (ersetzt durch fkkdijobt
* data:    begin of stttab occurs 5,
*            text    like f150v-stext,
*          end of stttab.

* Lokale Kopie der internen Jobtabelle
*data:    t_fkkdijob  like fkkdijob   occurs 0 with header line,
*         stttab      like fkkdijobt  occurs 0 with header line,
*         t_vari      like fkkdivari  occurs 0 with header line.

* Tabelle der Mahnparameter
*data tfkkmahnv like fkkmahnv occurs 10 with header line.

*---------------------------------------------------------------------*
* Strukturen
*---------------------------------------------------------------------*

* Lesebereich fuer Parameter
*data:    begin of param,
*           laufd   like fkkmas-laufd,
*           laufi   like fkkmas-laufi,
*         end of param.

*data:    begin of param_status,
*            has_parameters(1) type c,
*            can_edit(1) type c,
*         end of param_status.

*data:    begin of jobs,
*           aborted      like fkkdipotmp-intnr,
*           deleted      like fkkdipotmp-intnr,
*           finished     like fkkdipotmp-intnr,
*           preliminary  like fkkdipotmp-intnr,
*           ready        like fkkdipotmp-intnr,
*           running      like fkkdipotmp-intnr,
*           scheduled    like fkkdipotmp-intnr,
*           sum          like fkkdipotmp-intnr,
*         end of jobs.

*---------------------------------------------------------------------*
* Einzelfelder
*---------------------------------------------------------------------*
data: " dynnr         like sy-dynnr,     "Dynpronummer
      ok-code       like sy-ucomm.     "Benutzereingabe
*      ok-code-old   like sy-ucomm,     "Puffer letzte Benutzereingabe
*      ok-code-dlg   like sy-ucomm,     "Puffer ok-code für dialoge
*      rcode         like sy-subrc,     "Returncode
*      refe(8)       type p,            "Rechenfeld
*      status-anz    type c,            "Nur anzeigen  --SF--
*      xstart(1)     type c value 'X',  "X - Startdynpro ausgeben
*      global_update.

* Arbeitsfelder fuer FKK_COMPUTE_CREDIT_RATING
*data: hlp_datum   like sy-datum,
*      hlp_bonit   type f,
*      count_bonit type p.


* Indexverwaltung fuer die einzelnen Tabellen
*data:    first-tfkkmahnv        like sy-index,
*         last-tfkkmahnv         like sy-index.

*---------------------------------------------------------------------*
*           copy of parameters                                        *
*---------------------------------------------------------------------*
data:       cp_bukrs       like ibukrs     occurs 0 with header line,
            cp_expr        type rsds_texpr,
            cp_fields      like rsdsfields occurs 0 with header line,
            cp_fkkma_para  like fkkma_para,
            cp_gpart       like igpart     occurs 0 with header line,
            cp_jobn        like fkkdijobn  occurs 0 with header line,
            cp_range       type rsds_trange,
            cp_tables      like rsdstabs   occurs 1 with header line,
            cp_sgpart      like igpart     occurs 0 with header line,
            cp_svkont      like ivkont     occurs 0 with header line,
            cp_vkont       like ivkont     occurs 0 with header line,
            cp_pgpart      like igpart     occurs 0 with header line,
            cp_pvkont      like ivkont     occurs 0 with header line,
            cp_pfkkprot    like fkkprot,
            cp_pitcpo      like itcpo,
            cp_xprint      like boole-boole,
            cp_where       type rsds_twhere.


* Arbeitstabellen für FB: FKK_BUPART_DUNNING_DATA_CREATE
data gt_fkkmako like fkkmako occurs 100 with header line.
data gt_fkkmaze like fkkmaze occurs 1000 with header line.
** offene Posten mit mahnrelevanten informationen
*data i_fkkmavs like fkkmavs occurs 100 with header line.
** Mahngruppen
*data i_fkkmagrp like fkkmagrp occurs 5 with header line.
* Mahnvorschlag
*data mv_fkkmavs like fkkmavs occurs 100 with header line.
* In den offenen Posten enthaltenen Mahnstufen mit Mahnbetrag
*data: begin of mahnst_tab occurs 10,
*        mahns like fkkmaze-mahns,
*        betrh like fkkop-betrh,
*        betrw like fkkop-betrw,
*      end   of mahnst_tab.
*data  akt_mahnd like fkkmako-laufd.
*data  akt_waers like fkkmako-waers.
*data  mazae like fkkmako-mazae.

data g_mahnn_before_screen type fkkmaze-mahnn.
