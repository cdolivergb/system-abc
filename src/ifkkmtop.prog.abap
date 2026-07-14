****INCLUDE IFKKMTOP.
*
REPORT  RFKKMA01 MESSAGE-ID >3.
*
******************** T A B L E S ********************
*TABLES:
*  FKKVKP,
*  RFDT,
*  T001.
*
********************* T Y P E S *********************
*TYPES:      BEGIN OF MSG_SRT.
**             srt1        like fkkpy_srt1,
**             srtno       type i.
*              INCLUDE STRUCTURE FIMSG.
*TYPES:      END OF MSG_SRT.
*
*TYPES:      BEGIN OF MSG_004,
*              GPART       LIKE FKKOP-GPART,
*              VKONT       LIKE FKKOP-VKONT,
*              XEXCEPT(1)  TYPE C,
*              SRT1        LIKE FKKPY_SRT1,
*            END OF MSG_004.
*
********************* R A N G E S *******************
*RANGES:
** additional log
*  T_GPART_LOG FOR FKKOP-GPART,
*  T_VKONT_LOG FOR FKKOP-VKONT.
*
********************** D A T A **********************
*
*INCLUDE LFKMATAB.
*
*DATA:
** ACCOUNTS OF A CUSTOMER
*  T_FKKVKP LIKE FKKVKP OCCURS 1 WITH HEADER LINE,
** OPEN ITEMS
*  T_FKKOP LIKE FKKOP OCCURS 1000 WITH HEADER LINE,
*  T_FKKOP_ALL LIKE FKKOP OCCURS 1000 WITH HEADER LINE,
** EXISTING DUNNING HISTORY OF A CUSTOMER
*  T_FKKMAKO LIKE FKKMAKO OCCURS 1000 WITH HEADER LINE,
*  T_FKKMAZE LIKE FKKMAZE OCCURS 1000 WITH HEADER LINE,
** NEW DUNNING HISTORY TO INSERT TO DATABASE
*  N_FKKMAKO LIKE FKKMAKO OCCURS 1000 WITH HEADER LINE,
*  N_FKKMAZE LIKE FKKMAZE OCCURS 1000 WITH HEADER LINE,
** DUNNING SUGGESTION
*  T_FKKMAVS LIKE FKKMAVS OCCURS 1000 WITH HEADER LINE,
*  T_FKKMAGRP LIKE FKKMAGRP OCCURS 1000 WITH HEADER LINE,
** save intervals from gpart and vkont for intersection
*  SAVE_GPART LIKE IGPART OCCURS 1000 WITH HEADER LINE,
*  SAVE_VKONT LIKE IVKONT OCCURS 1000 WITH HEADER LINE,
** NEW OPEN ITEMS FOR DUNNING CHARGES
*  N_FKKKO LIKE FKKKO OCCURS 1000 WITH HEADER LINE,
*  N_FKKOP LIKE FKKOP OCCURS 1000 WITH HEADER LINE,
*  N_FKKOPK LIKE FKKOPK OCCURS 1000 WITH HEADER LINE,
** ACTUAL CUSTOMER
*  ACT_GPART LIKE FKKOP-GPART,
*  ACT_VKONT LIKE FKKOP-VKONT,
*  ACT_BONIT LIKE TFK047I-BONIT,
** FUNCTION MODULES FOR APPLICATION EXIT
*  T_FBSTAB_0300 LIKE TFKFBC OCCURS 1 WITH HEADER LINE,
*  T_FBSTAB_0301 LIKE TFKFBC OCCURS 1 WITH HEADER LINE,
*  T_FBSTAB_0302 LIKE TFKFBC OCCURS 1 WITH HEADER LINE,
** common strukture for calling application exit
*  PARA_0300 LIKE FKKMA_0300,
** internal tables to keep the messages
*  T_MSG         TYPE MSG_SRT OCCURS 0 WITH HEADER LINE,
** t_fimsg       like fimsg   occurs 0 with header line,
*  T_MSG004      TYPE MSG_004 OCCURS 0 WITH HEADER LINE,
** additional log
*  BEGIN OF LOG_LEVEL,        "additional log (from FKKPY_PARA)
*    A(1)        TYPE C VALUE 'A',   "Allgemeines Protokoll
*    B(1)        TYPE C VALUE 'B',   "Spezielles Protokoll
*    S(1)        TYPE C VALUE 'S',   "statistic
*    X(1)        TYPE C VALUE 'X',   "hard errors
*    _(1)        TYPE C VALUE ' ',   "only if one of the above
*  END OF LOG_LEVEL,                 "is in the same group
** Object for which are sent the messages
*  P_OBJECT      LIKE TFKDIT-OBJECT, "interval distribution obj
*  P_OBJTEXT     LIKE TFKDIT-TEXT,   "long text of object
** statistics
*  COUNT_DUNNINGS TYPE P,
*  COUNT_DUNNINGS_C(50),
** flag if job has cancelled
*  JOB_IS_CANCELLED VALUE ' ',
** miscelanous
*  SUBRC LIKE SYST-SUBRC,
** for interval intersections
*  WA_FKKDIPOTMP LIKE FKKDIPOTMP,
*
** Sperreintrag Initialisierung (G = GPART, V = VKONT)
*  P_INIT_TYPE(1) TYPE C.
