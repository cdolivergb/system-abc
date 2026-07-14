*----------------------------------------------------------------------*
*   INCLUDE RFKKMA02TOP                                                *
*----------------------------------------------------------------------*

* Data declaration
TYPE-POOLS: slis.

* Global structure of list
DATA:   gt_fieldcat TYPE slis_t_fieldcat_alv.
DATA:   gt_fieldcat1 TYPE slis_t_fieldcat_alv.
DATA:   gt_fieldcat2 TYPE slis_t_fieldcat_alv WITH HEADER LINE.
DATA    gt_outtab LIKE fkkmako_plus OCCURS 0 WITH HEADER LINE.
DATA    gt_fkkmako LIKE fkkmako OCCURS 0 WITH HEADER LINE.
DATA:   gt_outtab1 LIKE fkkmaze_struc OCCURS 0 WITH HEADER LINE.
DATA:   gt_outtab2 LIKE TABLE OF fkkmareduct_plus WITH HEADER LINE.
DATA:   g_tabname TYPE slis_tabname VALUE 'GT_OUTTAB'.
DATA:   g_tabname1 TYPE slis_tabname VALUE 'GT_OUTTAB1'.
DATA:   g_tabname2 TYPE slis_tabname VALUE 'GT_OUTTAB2'.
DATA:   g_repid LIKE sy-repid.
DATA    g_status TYPE slis_formname VALUE 'STATUSA'.
DATA    g_status1 TYPE slis_formname VALUE 'STATUSB'.
DATA    g_user_command TYPE slis_formname VALUE 'USER_COMMAND'.
DATA    g_user_command1 TYPE slis_formname VALUE 'USER_COMMAND1'.
DATA    g_user_command2 TYPE slis_formname VALUE 'USER_COMMAND2'.
DATA    g_status_set TYPE slis_formname VALUE 'STATUS_SET'.
DATA    g_status_set1 TYPE slis_formname VALUE 'STATUS_SET1'.
DATA    g_status_set2 TYPE slis_formname VALUE 'STATUS_SET2'.
DATA    g_save(1) TYPE c.
DATA    g_save1(1) TYPE c.
DATA    g_save2(1) TYPE c.
DATA    g_variant LIKE disvariant.
DATA    g_variant1 LIKE disvariant.
DATA    g_variant2 LIKE disvariant.
DATA    g_sort TYPE slis_t_sortinfo_alv WITH HEADER LINE.
DATA    g_number_dunning_notices LIKE sy-tfill. " wird gebraucht
DATA    t_fbstab_0391 LIKE tfkfbc OCCURS 1 WITH HEADER LINE."exit 391
DATA    t_fbstab_0392 LIKE tfkfbc OCCURS 1 WITH HEADER LINE."exit 392
DATA    t_fbstab_0389 TYPE TABLE OF tfkfbc WITH HEADER LINE."Note 2317022
DATA    g_relgroup     TYPE relgroup_cm_kk.
DATA    g_exit_command TYPE xfeld.
DATA    ok-code        TYPE sy-ucomm.
