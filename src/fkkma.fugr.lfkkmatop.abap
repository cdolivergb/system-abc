FUNCTION-POOL fkkma.                   "MESSAGE-ID ..

* Type-Pools
TYPE-POOLS shlp.                    " Type pool for search help
TYPE-POOLS rsds.
* Tables
TABLES: fkkmako,
        fkkmaze,
        fkkmakt,
        fkkmahnv,                            "run data
        fkkko,
        dfkkop,
        fimsg,
        fkkprot.

TABLES:     rfdt.

* Mass activity types for dunning runs (not for insurance industy)
CONSTANTS: g_aktyp_dun_proposal_fica TYPE aktyp_kk VALUE 'MAHN',
           g_aktyp_dun_activity_fica TYPE aktyp_kk VALUE 'MAKT'.

* User Exits
DATA:  t_fbstab_0300 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0301 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0302 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0310 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0311 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0330 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0340 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0360 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0361 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0362 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0366 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0370 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0350 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0351 LIKE TABLE OF tfkfbc.
DATA:  t_fbstab_0380 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0320 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0335 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.
DATA:  t_fbstab_0397 TYPE TABLE OF tfkfbc WITH HEADER LINE.     "Note 2317022

* Uebergabestruktur fuer Mahnvorschlag
DATA:    para_0300 TYPE fkkma_0300.

* Flag fuer Mahnvorschlag
DATA:    flag LIKE boole-boole.        "Kennzeichen: Nichts zum Mahnen

* Flag fuer Mahnaktivitaetenlauf
DATA:    has_items LIKE boole-boole.

DATA: t_fkkop LIKE fkkop OCCURS 10. "  WITH HEADER LINE.
DATA: t_fkkmako LIKE fkkmako OCCURS 10 WITH HEADER LINE.
DATA: t_fkkmaze LIKE fkkmaze OCCURS 10 WITH HEADER LINE.
DATA: t_fkkmavs LIKE fkkmavs OCCURS 1000 WITH HEADER LINE.
DATA: t_fkkmagrp LIKE fkkmagrp OCCURS 1000 WITH HEADER LINE.
DATA: t_fkkmared LIKE TABLE OF fkkmared WITH HEADER LINE.
DATA: n_fkkmako LIKE fkkmako OCCURS 1000 WITH HEADER LINE.
DATA: n_fkkmaze LIKE fkkmaze OCCURS 1000 WITH HEADER LINE.
DATA: n_fkkmareduct LIKE TABLE OF fkkmareduct WITH HEADER LINE,
      n_fkkmactivities LIKE TABLE OF fkkmactivities WITH HEADER LINE.

* Fuer neues Protokollkonzept
DATA: global_t_prot_gpart LIKE fkkr_gpart OCCURS 10 WITH HEADER LINE.
DATA: global_t_prot_vkont LIKE fkkr_vkont OCCURS 10 WITH HEADER LINE.
DATA: global_i_fkk_prot LIKE fkkprot.

* Echtlauf
DATA  p_update LIKE boole-boole. " Flag for real run (simulation = ' ')

DATA: akt_fkkmako LIKE fkkmako OCCURS 1000. "  WITH HEADER LINE.
FIELD-SYMBOLS <fkkmako> TYPE fkkmako.

* Error handling
DATA: h_error_global LIKE boole-boole.

* for scale-out
RANGES: RNG_COLOGRP  FOR  FKKOP-COLOGRP.     "Colocation group (via indexserver)
DATA: H_INDEXSERVER  TYPE INDEXSERVER_KK,
      H_OBJECT       LIKE TFKDIT-OBJECT, "interval distribution obj
      H_OBJECT_ORI   LIKE TFKDIT-OBJECT. "original object (could be GPART_GRP)

* Update handling
DATA: upd_count TYPE i.                    "Update counter
DATA: c_max_upd_count TYPE i VALUE 2000.

* last intervall
DATA: h_islast      LIKE boole-boole.

* Tables for posting
DATA:  i_fkkop   LIKE fkkop   OCCURS 10   WITH HEADER LINE.
DATA:  i_fkkopk  LIKE fkkopk  OCCURS 10   WITH HEADER LINE.
DATA:  i_fkkopl  LIKE fkkopl  OCCURS 10   WITH HEADER LINE.

DATA:  i_dunning_int TYPE fkk_dunning_interest_t.

DATA:  gt_fkkop_save  LIKE TABLE OF fkkop,
       gt_fkkopk_save LIKE TABLE OF fkkopk.
DATA:  gf_fkkko_save  LIKE          fkkko.

* update tables
DATA:  u_fkkmako LIKE fkkmako OCCURS 1000 WITH HEADER LINE.
DATA:  u_fkkmaze LIKE fkkmaze OCCURS 1000 WITH HEADER LINE.
DATA:  u_fkkmakt LIKE fkkmakt OCCURS 1000 WITH HEADER LINE.
DATA:  u_fkkmactivities TYPE TABLE OF fkkmactivities WITH HEADER LINE.
DATA:  uf_fkkstepcount_del TYPE fkkstepcount,
       uf_fkkstepcount_mod TYPE fkkstepcount.

* selection tables
DATA:  i_fkkmako LIKE fkkmako OCCURS 1000 WITH HEADER LINE.
DATA:  i_fkkmaze LIKE fkkmaze OCCURS 1000 WITH HEADER LINE.
DATA:  i_fkkmakt LIKE fkkmakt OCCURS 1000 WITH HEADER LINE.
DATA:  i_fkkmactivities TYPE TABLE OF fkkmactivities WITH HEADER LINE.
DATA:  i_fkkmareduct    LIKE TABLE OF fkkmareduct WITH HEADER LINE.

DATA  t_fkkia   LIKE fkkia   OCCURS 10   WITH HEADER LINE.
DATA  t_fkkih   LIKE fkkih   OCCURS 10   WITH HEADER LINE.

* Keys for prefetch of FKKVKP records
DATA: T_ACCTAB  LIKE FKKVKP_KEY OCCURS 0 WITH HEADER LINE.
* Keys for prefetch of DFKK_VT_H records
DATA: T_VTRTAB  LIKE FKKVTR_KEY OCCURS 0 WITH HEADER LINE.

* prefetched dunning history
DATA: T_MAKO_BUFF TYPE TABLE OF FKKMAKO,
      T_MAZE_BUFF TYPE TABLE OF FKKMAZE.

* Update Tables for dfkkop
DATA: BEGIN OF h_dfkkop,
        opbel LIKE fkkop-opbel,
        opupw LIKE fkkop-opupw,
        opupk LIKE fkkop-opupk,
*       opupz like fkkop-opupz,  always '000'
        opsta LIKE fkkop-opsta,
      END OF h_dfkkop.

DATA: h_gpart   LIKE fkkmako-gpart.        "help vkont for log
DATA: h_vkont   LIKE fkkmako-vkont.        "help gpart for log

* Nur zum Test
DATA: BEGIN OF faedn_range,
          sign(1),
          option(2),
          low LIKE dfkkop-faedn,
          high LIKE dfkkop-faedn,
          END OF faedn_range.

DATA:       t_faedn LIKE   faedn_range OCCURS 0 WITH HEADER LINE.
DATA:       h_button_faedn LIKE rscsel-sop_i. "more icon for amount
DATA:       c_icon_enter   LIKE rscsel-sop_i. "icon enter more
DATA:       c_icon_display LIKE rscsel-sop_i. "icon display more
DATA:       h_icon_faedn   LIKE rscsel-sop_i. "select-option icon
TYPES:      okcode(4)      TYPE c.
DATA:       tfill          LIKE sy-tfill,     "number of table entries
            h_ok_code      TYPE okcode,"saved ok-code
            ok_code        TYPE okcode."user input
DATA:       xdisplay       TYPE c.     "display only mode
* Laufkey for storing additional selection parameters in rfdt

DATA:       BEGIN OF laufkey,          "key of parameters
              tcode(4)    TYPE c VALUE 'FPCC',
              laufd       LIKE fkkcocc-laufd,
              laufi       LIKE fkkcocc-laufi,
              objkt(4)    TYPE c VALUE 'VKKM',
            END OF laufkey.

DATA: tcode LIKE sy-tcode.
*DATA  global_appllog-probclass LIKE fkk_mad_appllog-probclass .
DATA  g_addons TYPE fkk_mad_mahn.
DATA  g_basics TYPE fkk_mad_basics.

TABLES: fkkma_dynp_1250.
TABLES: fkkma_dynp_1270.
TABLES: fkkma_dynp_1280.
TABLES: fkkma_dynp_1290.
TABLES: fkkma_0300.

* Global data for dynpro 1270.
TABLES: fkkma_dynp_1260.
DATA: gt_mahnv TYPE fkkr_mahnv OCCURS 0 WITH HEADER LINE.
DATA: h_icon_mahnv  LIKE rscsel-sop_i.
DATA: h_button_mahnv LIKE rscsel-sop_i.

INCLUDE: lfkkaktiv2con, lfkkaktiv2mac.

* neue Parameter:
DATA: f_skip,  "Überspringen des aktuellen Mahnvorschlags
      f_leave, "Verlassen des Programms nach Fehler
      f_post,  "Rollback der Buchungsschnittstelle aufrufen
      f_add_space VALUE 'X'.  " Add contract account space into ranges

*INCLUDE lfkkcorr_global_datacon.
* Constants for new mass activity counters:
INCLUDE fkk_dunning_counters.
INCLUDE lbtchdef.

*-----------------------------------------------------------------------
*        Definitions for Final Lap
*-----------------------------------------------------------------------
DATA: GT_ENQTAB_GP  TYPE fkkpy_finlap_gp_t,
      GS_ENQTAB_GP  LIKE fkkpy_finlap_gp,
      GT_ENQTAB_VK  TYPE fkkpy_finlap_vk_t,
      GS_ENQTAB_VK  LIKE fkkpy_finlap_vk,
      GV_FINAL_LAP  TYPE XFELD,             "final lap is active!
      GT_FINLAP_GP  TYPE FKKPY_FINLAP_GP_T,
      GS_FINLAP_GP  TYPE FKKPY_FINLAP_GP,
      GT_FINLAP_VK  TYPE FKKPY_FINLAP_VK_T,
      GS_FINLAP_VK  TYPE FKKPY_FINLAP_VK,
      H_INTNR       LIKE FKKDIPOTMP-INTNR,  "interval number
      H_JOBS        TYPE INT2,              "number of jobs
      H_JOBNO(3)    TYPE N,                 "job number
      H_JOBNO_LONG  TYPE NUM05_KK2.         "long job number
DATA: GT_RFDT_COUNTER     TYPE TABLE OF FKK_MASS_ACT_COUNT,
      GV_RFDT_TEST_NUM    TYPE I,
      GV_RFDT_SUCCESS_NUM TYPE I,
      GV_RFDT_ERROR_NUM   TYPE I.
