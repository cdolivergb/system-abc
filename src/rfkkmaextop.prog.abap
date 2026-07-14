*&---------------------------------------------------------------------*
*& Include          RFKKMAEXTOP
*&---------------------------------------------------------------------*
* Data declaration
TYPE-POOLS: slis.

* Global structure of list
DATA gt_outtab        LIKE fkkmaex_plus OCCURS 0 WITH HEADER LINE.
DATA g_repid          LIKE sy-repid.
DATA g_tabname        TYPE slis_tabname VALUE 'GT_OUTTAB'.
DATA g_structure_name LIKE  DD02L-TABNAME VALUE 'FKKMAEX_PLUS'.
DATA g_user_command   TYPE slis_formname VALUE 'USER_COMMAND'.
DATA g_status_set     TYPE slis_formname VALUE 'STATUS_SET'.
DATA g_save(1)        TYPE c.
DATA g_variant        LIKE disvariant.
DATA g_sort           TYPE slis_t_sortinfo_alv WITH HEADER LINE.
DATA gx_variant       LIKE disvariant.
DATA g_layout         TYPE slis_layout_alv.
DATA g_exit(1)        TYPE c.
