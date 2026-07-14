FUNCTION-POOL fkfm.                    "MESSAGE-ID ..

type-pools: slis.

****************** D A T A ******************************
DATA:
  _t_sorttab(72) TYPE c OCCURS 100 WITH HEADER LINE.

DATA:
  _fkkmahnv LIKE fkkmahnv,
  _laufd  LIKE fkkmako-laufd,
  _laufi  LIKE fkkmako-laufi,
  _fikey  LIKE dfkkrk-fikey,
  _update LIKE boole-boole,
  _itcpo  LIKE itcpo,
  _rf_rdi TYPE rf_rdi,
  _applk  TYPE fkkmahnv-applk.

***********************************************************************
* BEGIN declarations and so on for the three function modules         *
* fkk_sample_0360_makt, fkk_sample_0361_makt and fkk_sample_0362_makt *
***********************************************************************

* global table for communication between the function modules:
DATA: gt_fkkchg LIKE fkkchg OCCURS 10 WITH HEADER LINE.
* global application area for the function modules:
DATA: g_applk_036i LIKE fkkko-applk.
* Table for event function modules (withot global data transfer):
DATA: t_fbstab LIKE tfkfbc OCCURS 1 WITH HEADER LINE,
      gt_fbstab_0363 LIKE tfkfbc OCCURS 1 WITH HEADER LINE.

DATA  g_vkont   LIKE fkkmako-vkont.
DATA  g_vtref   LIKE fkkmako-vtref.
DATA  g_subap   LIKE fkkmako-subap.
DATA  g_spart   LIKE fkkmako-spart.
DATA  g_segment LIKE fkkmaze-segment.
DATA: g_prctr   LIKE fkkmaze-prctr.

DATA  g_segment_required TYPE boole-boole.

* Global tables for correspondence contatiners to be deleted
* upon dunning reversal
DATA  gt_dfkkcoh_to_delete  LIKE dfkkcoh  OCCURS 0 WITH HEADER LINE.
DATA  gt_dfkkcohi_to_delete LIKE dfkkcohi OCCURS 0 WITH HEADER LINE.

*-Includes*
INCLUDE: lfkkaktiv2con.
INCLUDE: lfkkaktiv2mac.
INCLUDE: lfklockcom.

***********************************************************************
* END   declarations and so on for the three function modules         *
* fkk_sample_0360_makt, fkk_sample_0361_makt and fkk_sample_0362_makt *
***********************************************************************
CONSTANTS:  gc_event_0181 LIKE tfkfbm-fbeve VALUE '0181',
            gc_event_0363 LIKE tfkfbm-fbeve VALUE '0363'.
* Table name for locks table
CONSTANTS: con_lockstable TYPE tabname VALUE 'DFKKLOCKS',
           con_tel_table  TYPE tabname VALUE 'DFKKCFDUNTEL'.

* Table for new entries in telephone list
DATA  gt_dfkkcfduntel TYPE dfkkcfduntel OCCURS 0 WITH HEADER LINE.
* Table for entries which should be deleted from telephone list
DATA  gt_dutl_delete TYPE dfkkcfduntel OCCURS 0 WITH HEADER LINE.
