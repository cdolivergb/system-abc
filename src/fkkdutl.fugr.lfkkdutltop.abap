FUNCTION-POOL fkkdutl.                      "MESSAGE-ID ..

constants:  yes type xfeld value 'X',
            no  type xfeld value ' '.
data  item_can_be_changed type xfeld.

* Take tables as dynpro fields
TABLES: fkkmako, fkkmakt, fkkdutl_displ, tfk047at, tfk047bt.
TABLES: tfk047xt, tfk047ut.                   " Note 2360544
TYPE-POOLS: cfc, rsds, sscr.
INCLUDE lfkkcfccom.
INCLUDE <icon>.

* technical states
CONSTANTS:
       con_state_free    LIKE cfc_state_tabincl-state VALUE '01',
       con_state_in_work LIKE cfc_state_tabincl-state VALUE '02',
       con_state_done    LIKE cfc_state_tabincl-state VALUE '03',
       con_state_done_transf LIKE cfc_state_tabincl-state VALUE '04'.

* Struct for Displaying
CONSTANTS:
       con_struc_displ LIKE dd02l-tabname VALUE 'FKKDUTL_DISPL',
       con_dutl_objap    LIKE cfc_applobj-objap VALUE 'DUTL'.

* Global settings: store in Event INIT
DATA:  gx_admin_calling LIKE boole-boole,
       gx_adminmode     LIKE boole-boole,
       gx_use_itemtable LIKE boole-boole.

* general global data
DATA: g_cursorfield(20)   TYPE c,
      ok_code             LIKE sy-ucomm.

* PF-Status
CONSTANTS:
       con_pf_status LIKE sy-pfkey VALUE 'STANDARD'.

* work states for documents
CONSTANTS:
       con_state_fwd      LIKE cfc_state_tabincl-state VALUE '03'.

* Storing Clarification-Items
DATA: g_t_dfkkcfduntel     LIKE dfkkcfduntel OCCURS 10 WITH HEADER LINE,
      g_perform_on_commit_called LIKE boole-boole VALUE false.

DATA cust_button(20) TYPE c.
* Global variable which stores if dynprofiels are editable
data in_edit_mode type xfeld value is initial.

DATA: g_gpart_descr      TYPE  fkgpd-text1,
      g_telgpart_descr   TYPE  fkgpd-text1.
DATA: g_vkbez            TYPE  vkbez_kk,
      g_vtref_descr(80)  TYPE  c,
      g_cotyp_descr      TYPE  tfk070at-cotxt.

DATA g_objkey TYPE swotobjid-objkey.
