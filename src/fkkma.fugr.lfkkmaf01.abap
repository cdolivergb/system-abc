*----------------------------------------------------------------------*
***INCLUDE LVKKMAF01 .
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  MESSAGE_APPEND
*&---------------------------------------------------------------------*
FORM message_append
                    TABLES
                          t_rgpart STRUCTURE fkkr_gpart
                          t_rvkont STRUCTURE fkkr_vkont
                    USING
                          msgid LIKE sy-msgid
                          msgty LIKE sy-msgty
                          msgno LIKE sy-msgno
                          msgv1
                          msgv2
                          msgv3
                          msgv4
                          i_gpart LIKE fkkvkp-gpart
                          i_vkont LIKE fkkvkp-vkont.


  DATA: h_fimsg LIKE fimsg.
  IF ( NOT ( i_gpart IS INITIAL ) ) AND
     ( NOT ( i_vkont IS INITIAL ) ).
    IF ( NOT ( i_gpart IN t_rgpart ) ) OR ( NOT ( i_vkont IN t_rvkont ) ).
      EXIT.
    ENDIF.
  ENDIF.

  CLEAR h_fimsg.
  h_fimsg-msgid = msgid.
  h_fimsg-msgty = msgty.
  h_fimsg-msgno = msgno.
  WRITE msgv1 TO h_fimsg-msgv1 LEFT-JUSTIFIED.
  WRITE msgv2 TO h_fimsg-msgv2 LEFT-JUSTIFIED.
  WRITE msgv3 TO h_fimsg-msgv3 LEFT-JUSTIFIED.
  WRITE msgv4 TO h_fimsg-msgv4 LEFT-JUSTIFIED.

* append message to internal table ------------------------------------*
  CALL FUNCTION 'FI_MESSAGE_COLLECT'
    EXPORTING
      i_fimsg       = h_fimsg
      i_xappn       = 'X'
    EXCEPTIONS
      msgid_missing = 1
      msgno_missing = 2
      msgty_missing = 3
      OTHERS        = 4.


ENDFORM.                               " MESSAGE_APPEND

*&---------------------------------------------------------------------*
*&      Form  GET_FUNCTION_MODULE_NAME
*&---------------------------------------------------------------------*
FORM get_function_module_name TABLES t_fbstab STRUCTURE tfkfbc
                              USING fbeve LIKE tfkfbm-fbeve.


  CALL FUNCTION 'FKK_FUNC_MODULE_DETERMINE'
    EXPORTING
      i_fbeve       = fbeve
      i_applk       = para_0300-applk             "StGr 28.06.99
*     i_applk       = 'V' "StGr 28.06.99
    TABLES
      t_fbstab      = t_fbstab
    EXCEPTIONS
      error_message = 1.

  IF sy-subrc NE 0.
    PERFORM log_symsg USING space.
  ENDIF.

ENDFORM.                               " GET_FUNCTION_MODULE_NAME

*&---------------------------------------------------------------------*
*&      Form  LOG_SYMSG
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_SPACE  text                                                *
*----------------------------------------------------------------------*
FORM log_symsg USING p_level LIKE fimsg-msgpr.
  DATA: h_fimsg LIKE fimsg OCCURS 10 WITH HEADER LINE.
  CLEAR h_fimsg.
  h_fimsg-msgid = sy-msgid.
  h_fimsg-msgty = sy-msgty.
  h_fimsg-msgno = sy-msgno.
  h_fimsg-msgv1 = sy-msgv1.
  h_fimsg-msgv2 = sy-msgv2.
  h_fimsg-msgv3 = sy-msgv3.
  h_fimsg-msgv4 = sy-msgv4.
  h_fimsg-msgpr = '1'.
  APPEND h_fimsg.
*---- For Situation Handling -------------------------------------------*
  PERFORM log_cloud TABLES h_fimsg.
  PERFORM log_300   TABLES h_fimsg.
ENDFORM.                               " LOG_MESSAGE_PARA

*&---------------------------------------------------------------------*
*&      Form  EVENT_0300
*&---------------------------------------------------------------------*
FORM event_0300.
* declaration
  DATA: t_fimsg LIKE fimsg OCCURS 1 WITH HEADER LINE.

  LOOP AT t_fbstab_0300.
*  check t_fbstab_0300-funcc ne 'FKK_SAMPLE_0300'.


    CALL FUNCTION t_fbstab_0300-funcc
      EXPORTING
        para_0300  = para_0300
      IMPORTING
        e_flag     = flag
      TABLES
        i_fkkmagrp = t_fkkmagrp
        i_fkkmavs  = t_fkkmavs
        i_fkkmared = t_fkkmared
        e_fimsg    = t_fimsg.
*        exceptions
*             others     = 1.
  ENDLOOP.

* log the result
  PERFORM log_300 TABLES t_fimsg.

* Verwendungsnachweis
  CHECK 1 = 0.

  CALL FUNCTION 'FKK_SAMPLE_0300'
    EXPORTING
      para_0300  = para_0300
    TABLES
      i_fkkmagrp = t_fkkmagrp
      i_fkkmavs  = t_fkkmavs
      e_fimsg    = t_fimsg.
*      exceptions
*           others     = 1.

ENDFORM.                                                    "event_0300

*---------------------------------------------------------------------*
*       FORM EVENT_0301                                               *
*---------------------------------------------------------------------*
*       Data are transferred from and to by global
*       valiables and global tables
*---------------------------------------------------------------------*
FORM event_0301 TABLES pt_fkkvkp.

* declaration
  DATA: t_fimsg LIKE fimsg OCCURS 1 WITH HEADER LINE.

  LOOP AT t_fbstab_0301.
    CALL FUNCTION t_fbstab_0301-funcc
      EXPORTING
        para_0300  = para_0300
        i_sort     = 'X'
      IMPORTING
        e_flag     = flag
      TABLES
*Alle offenen Posten nachlesen
*       i_fkkop    = t_fkkop_all
        i_fkkop    = t_fkkop
        i_fkkvkp   = pt_fkkvkp
        i_fkkmako  = t_fkkmako
        i_fkkmaze  = t_fkkmaze
        e_fkkmavs  = t_fkkmavs
        e_fkkmagrp = t_fkkmagrp
        e_fimsg    = t_fimsg.
*        exceptions
*             others     = 1.
  ENDLOOP.
* log the result
  PERFORM log_300 TABLES t_fimsg.
* Verwendungsnachweis
  SET EXTENDED CHECK OFF.
  IF 1 = 0. CALL FUNCTION 'FKK_SAMPLE_0301'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                                                    "event_0301

*---------------------------------------------------------------------*
*       FORM EVENT_0302                                               *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
FORM event_0302 USING u_flex_dunn_active TYPE xfeld.

* declaration
  DATA: t_fimsg LIKE fimsg OCCURS 1 WITH HEADER LINE.

  IF u_flex_dunn_active IS INITIAL.
    LOOP AT t_fbstab_0302.
      CALL FUNCTION t_fbstab_0302-funcc
        EXPORTING
          para_0300  = para_0300
        IMPORTING
          e_flag     = flag
        TABLES
          c_fkkmavs  = t_fkkmavs
          c_fkkmagrp = t_fkkmagrp
          c_fkkmared = t_fkkmared
          t_fkkmaze  = t_fkkmaze
          e_fimsg    = t_fimsg.
    ENDLOOP.

  ELSE.
    CALL FUNCTION 'FKK_CHECKS_AND_DERIVE_STEP'
      EXPORTING
        is_para_0300 = para_0300
        it_fkkmako   = t_fkkmako[]
        it_fkkmaze   = t_fkkmaze[]
      IMPORTING
        et_fimsg     = t_fimsg[]
      CHANGING
        ct_fkkmagrp  = t_fkkmagrp[]
        ct_fkkmavs   = t_fkkmavs[]
        ct_fkkmared  = t_fkkmared[].
  ENDIF.

* log the result
  PERFORM log_300 TABLES t_fimsg.

* Verwendungsnachweis
  SET EXTENDED CHECK OFF.
  IF 1 = 0. CALL FUNCTION 'FKK_SAMPLE_0302'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                                                    "event_0302

**&---------------------------------------------------------------------*
**&      Form  LOG_300
**&---------------------------------------------------------------------*
**-Die ganzen Messages werden nur ausgegeben, wenn Detailprotokoll------
**-erwuenscht-----------------------------------------------------------
**-Jede Applikation kann durch Benutzen des Makros die fimsg umgehen!!!!
**&---------------------------------------------------------------------*
*FORM log_300 TABLES t_fimsg STRUCTURE fimsg.
*
*  DATA: l_probclass TYPE balprobcl.
*
**--------------------------------------------------------------------*
**  For Situation Handling,
**  CALL FUNCTION 'FKK_AKTIV2_EMMA_LOG_MSG' only in OP system
**--------------------------------------------------------------------*
*  IF cl_fkk_switch_check=>is_cloud( ) IS INITIAL OR t_fimsg[] IS NOT INITIAL.
*    LOOP AT t_fimsg.
*
*      IF t_fimsg-msgpr NA '1234'.
*        t_fimsg-msgpr = '4'.
*      ENDIF.
*
*      MOVE: t_fimsg-msgpr TO l_probclass.
*      CALL FUNCTION 'FKK_AKTIV2_EMMA_LOG_MSG'
*        EXPORTING
*          i_msgty                  = t_fimsg-msgty
*          i_msgid                  = t_fimsg-msgid
*          i_msgno                  = t_fimsg-msgno
*          i_msgv1                  = t_fimsg-msgv1
*          i_msgv2                  = t_fimsg-msgv2
*          i_msgv3                  = t_fimsg-msgv3
*          i_msgv4                  = t_fimsg-msgv4
*          i_probclass_this_message = l_probclass
*          i_ma_desired_probclass   = para_0300-probclass
*          i_emma_priority          = '1'.
*
*    ENDLOOP.
*    CLEAR t_fimsg.
*  ENDIF.
*
*ENDFORM.                                                    " LOG_300

*&---------------------------------------------------------------------*
*&      Form  LOCK_GPART
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_FKKMAKO-GPART  text                                        *
*----------------------------------------------------------------------*
*FORM lock_gpart USING    i_gpart LIKE fkkmako-gpart
*                         i_bukrs LIKE fkkmako-opbuk
*                CHANGING e_error LIKE boole-boole.
*
** lock account only for update
*  CHECK p_update = 'X'.
*
** lock the business partner
*  CALL FUNCTION 'ENQUEUE_EFKKCLEGP'
*       EXPORTING
*            mode_fkkclegp  = 'S'
**           MANDT          = SY-MANDT
*            gpart          = i_gpart
*            bukrs          = i_bukrs
**           X_GPART        = ' '
**           X_BUKRS        = ' '
**           _SCOPE         = '2'
**           _WAIT          = ' '
**           _COLLECT       = ' '
*       EXCEPTIONS
*            foreign_lock   = 1
*            system_failure = 2
*            OTHERS         = 3.
*
**------- Prüfen Intervallsperren aus Massenverarbeitung ----------------
*  IF sy-subrc = 0.
*    CALL FUNCTION 'FKK_ENQ_INTERVAL_CHECK'
*      EXPORTING
*        i_gpart = i_gpart
*        i_bukrs = i_bukrs
*      EXCEPTIONS
*        OTHERS  = 2.
*    IF sy-subrc = 2.
*      CALL FUNCTION 'DEQUEUE_EFKKCLEGP'
*        EXPORTING
*          mode_fkkclegp = 'S'
*          gpart         = i_gpart
*          bukrs         = i_bukrs
*        EXCEPTIONS
*          OTHERS        = 0.
*      sy-subrc = 2.
*    ENDIF.
*  ENDIF.
*
** in case of failure issue error message and set error flag
*  IF sy-subrc <> 0.
*    mac_appl_log_msg 'E' '>3' '291'
*                     i_gpart space space space
*                     '1' space.
*    IF 1 = 0. MESSAGE s291(>3) WITH i_gpart. ENDIF.
**    if 1 = 0. message s291 with p_vkont. endif.
**    perform log_msg_para using space '>3' 'E' '291'
**                         p_vkont space space space.
*    e_error = 'X'.
*  ENDIF.
*ENDFORM.                               " LOCK_GPART

*&---------------------------------------------------------------------*
*&      Form  LOCK_VKONT
*&---------------------------------------------------------------------*
*FORM lock_vkont USING    i_vkont LIKE fkkmako-vkont
*                         i_bukrs LIKE fkkmako-opbuk
*                CHANGING e_error LIKE boole-boole.
*
** lock account only for update
*  CHECK p_update = 'X'.
*
** lock the account
*  CALL FUNCTION 'ENQUEUE_EFKKCLEVK'
*    EXPORTING
*      mode_fkkclevk = 'S'
*      vkont         = i_vkont
*      bukrs         = i_bukrs
*    EXCEPTIONS
*      OTHERS        = 1.
*
**------- Prüfen Intervallsperren aus Massenverarbeitung ----------------
*  IF sy-subrc = 0.
*    CALL FUNCTION 'FKK_ENQ_INTERVAL_CHECK'
*      EXPORTING
*        i_vkont = i_vkont
*        i_bukrs = i_bukrs
*      EXCEPTIONS
*        OTHERS  = 2.
*    IF sy-subrc = 2.
*      CALL FUNCTION 'DEQUEUE_EFKKCLEVK'
*        EXPORTING
*          mode_fkkclevk = 'S'
*          vkont         = i_vkont
*          bukrs         = i_bukrs
*        EXCEPTIONS
*          OTHERS        = 0.
*      sy-subrc = 2.
*    ENDIF.
*  ENDIF.
*
** in case of failure issue error message
*  IF sy-subrc <> 0.
*    mac_appl_log_msg 'E' '>3' '290'
*                     i_vkont space space space
*                     '1' space.
*    IF 1 = 0. MESSAGE s290(>3) WITH i_vkont. ENDIF.
**    if 1 = 0. message s290 with i_vkont. endif.
**    perform log_msg_para using space '>3' 'E' '290'
**                               i_vkont space space space.
*    e_error = 'X'.
*  ENDIF.
*ENDFORM.                               " LOCK_VKONT

*&---------------------------------------------------------------------*
*&      Form  UNLOCK_GPART
*&---------------------------------------------------------------------*
FORM unlock_gpart USING  i_gpart LIKE fkkmako-gpart
                         i_bukrs LIKE fkkmako-opbuk.

* unlock account only for update
  CHECK p_update = 'X'.

* unlock the account
  CALL FUNCTION 'DEQUEUE_EFKKCLEGP'
    EXPORTING
      mode_fkkclegp = 'S'
      gpart         = i_gpart
      bukrs         = i_bukrs
    EXCEPTIONS
      OTHERS        = 1.

ENDFORM.                               " UNLOCK_GPART

*&---------------------------------------------------------------------*
*&      Form  UNLOCK_VKONT
*&---------------------------------------------------------------------*
FORM unlock_vkont USING  i_vkont LIKE fkkmako-vkont
                         i_bukrs LIKE fkkmako-opbuk.

* unlock account only for update
  CHECK p_update = 'X'.

* unlock the account
  CALL FUNCTION 'DEQUEUE_EFKKCLEVK'
    EXPORTING
      mode_fkkclevk = 'S'
      vkont         = i_vkont
      bukrs         = i_bukrs
    EXCEPTIONS
      OTHERS        = 1.

ENDFORM.                               " UNLOCK_VKONT

* 13.10.00 Laut Verwendungsnachweis nicht benötigt und ausgesternt (GD)
*&---------------------------------------------------------------------*
*&      Form  EXE_FUNC_MODULES_0310
*&---------------------------------------------------------------------*
*       At start of programm                                           *
*----------------------------------------------------------------------*
*form exe_func_modules_0310 using p_fkk_mad_mahn type fkk_mad_mahn
*                                 p_fikey like fkkko-fikey
*                                 p_update like boole-boole
*                           changing i_error like boole-boole.
** declaration
*  data: t_fimsg like fimsg occurs 1 with header line,
*        h_itcpo like itcpo.
*
*  move-corresponding p_fkk_mad_mahn to h_itcpo.
*
*  call function 'FKK_DUNNING_PARAMETER_SET'
*       exporting
*            i_fikey    = p_fikey
*            i_update   = p_update
*            i_itcpo    = h_itcpo
*            i_fkkmahnv = fkkmahnv
*            i_rf_rdi   = p_fkk_mad_mahn-rdi.
*
*  loop at t_fbstab_0310.
*    call function t_fbstab_0310-funcc
*         exporting
**             i_laufd   = laufd
**             i_laufi   = laufi
*              i_fikey   = p_fikey
*              i_update  = p_update
*              i_itcpo   = h_itcpo
*              i_fkkmahnv = fkkmahnv
*         tables
*              t_sorttab = sorttab
*              t_fimsg   = t_fimsg
*         exceptions
*              error_message = 1
*              others        = 2.
*    if sy-subrc <> 0.
*      perform log_symsg using space.
*      if i_error = space. i_error = 'X'. endif.
*    endif.
*  endloop.
*
** log the result
** perform log_310 tables t_fimsg.
*
*  check 1 = 0.
*
*  call function 'FKK_SAMPLE_0310'
*       exporting
*            i_fikey    = p_fikey
*            i_update   = p_update
*            i_itcpo    = h_itcpo
*            i_fkkmahnv = fkkmahnv
*       tables
*            t_sorttab  = sorttab
*            t_fimsg    = t_fimsg
*       exceptions
*            others     = 1.
*
*endform.                               " EXE_FUNC_MODULES_0310

*&---------------------------------------------------------------------*
*&      Form  EXE_FUNC_MODULES_0330
*&---------------------------------------------------------------------*
*       At new FKKMAKO entry                                           *
*----------------------------------------------------------------------*
FORM exe_func_modules_0330 CHANGING e_error LIKE boole-boole.

  DATA: t_fimsg LIKE fimsg OCCURS 1 WITH HEADER LINE.

  LOOP AT t_fbstab_0330.
    CALL FUNCTION t_fbstab_0330-funcc
      TABLES
        t_fimsg       = t_fimsg
      CHANGING
        c_fkkmako     = <fkkmako>
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc <> 0.
      PERFORM log_symsg USING space.
      e_error = 'X'.
    ENDIF.
  ENDLOOP.
* log the result
  PERFORM log_330 TABLES t_fimsg.

  SET EXTENDED CHECK OFF.
* Where-used list
  IF 1 = 0.  CALL FUNCTION 'FKK_SAMPLE_0330'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                               " EXE_FUNC_MODULES_0330

*&---------------------------------------------------------------------*
*&      Form  EXE_FUNC_MODULES_0340
*&---------------------------------------------------------------------*
*       Execute function module when the complete data for one FKKMAKO *
*       entry is complete.
*----------------------------------------------------------------------*
FORM exe_func_modules_0340 CHANGING e_error LIKE boole-boole.

  DATA: t_fimsg LIKE fimsg OCCURS 1 WITH HEADER LINE.

  LOOP AT t_fbstab_0340.
    CALL FUNCTION t_fbstab_0340-funcc
      TABLES
        t_fkkmaze     = i_fkkmaze
        t_fimsg       = t_fimsg
      CHANGING
        c_fkkmako     = <fkkmako>
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc <> 0.
      PERFORM log_symsg USING space.
      e_error = 'X'.
    ENDIF.
  ENDLOOP.
* log the result
  PERFORM log_340 TABLES t_fimsg.
  SET EXTENDED CHECK OFF.
* Where-used list
  IF 1 = 0.  CALL FUNCTION 'FKK_SAMPLE_0340'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                               " EXE_FUNC_MODULES_0340

*&---------------------------------------------------------------------*
*&      Form  EXE_FUNC_MODULES_0350
*&---------------------------------------------------------------------*
*       Execute the function modules for the additional customer       *
*       activities to be proceed for that reminder
*----------------------------------------------------------------------*
FORM exe_func_modules_0350 TABLES   ct_fbstab_0351
                           CHANGING e_error LIKE boole-boole.

  DATA: t_fimsg  LIKE fimsg OCCURS 1 WITH HEADER LINE,
        lt_fimsg TYPE TABLE OF fimsg,
        lv_subrc LIKE sy-subrc.

  LOOP AT t_fbstab_0350.
    CLEAR lt_fimsg.
    CALL FUNCTION t_fbstab_0350-funcc
      EXPORTING
        ct_fbstab_0351   = ct_fbstab_0351[]
      TABLES
        t_fkkmaze        = i_fkkmaze
        t_fkkmakt        = i_fkkmakt
        t_fkkmareduct    = i_fkkmareduct
        t_fkkmactivities = i_fkkmactivities
        t_fkkop          = i_fkkop
        t_fkkopk         = i_fkkopk
        t_fimsg          = lt_fimsg
      CHANGING
        c_fkkmako        = <fkkmako>
        c_fkkko          = fkkko
      EXCEPTIONS
        error_message    = 1
        OTHERS           = 2.
    IF sy-subrc <> 0 OR lt_fimsg IS NOT INITIAL.
      lv_subrc = sy-subrc.
      " note 2859462: error in FKK_COLL_AGENCY_RELEASE_0350 does not
      " raise the error message, but there needs to be a rollback
      LOOP AT lt_fimsg TRANSPORTING NO FIELDS WHERE msgty CA 'EAX'.
        EXIT.
      ENDLOOP.
      IF sy-subrc = 0 OR lv_subrc <> 0.
        CLEAR t_fimsg[].
        APPEND LINES OF lt_fimsg TO t_fimsg. "Only messages of last dunning activity
        e_error = 'X'.
        EXIT.
      ENDIF.
    ENDIF.
    APPEND LINES OF lt_fimsg TO t_fimsg.
  ENDLOOP.
* For Situation Handling
  PERFORM log_cloud TABLES t_fimsg.
* log the result
  PERFORM log_300 TABLES t_fimsg.
  IF e_error = 'X'.
    PERFORM log_symsg USING space.
  ENDIF.

  SET EXTENDED CHECK OFF.
* Where-used list
  IF 0 = 1. CALL FUNCTION 'FKK_SAMPLE_0350'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                               " EXE_FUNC_MODULES_0350

*&---------------------------------------------------------------------*
*&      Form  INIT_MASS_POST
*&---------------------------------------------------------------------*
FORM init_mass_post.
  CLEAR   has_items.
  CLEAR   fkkko.
*  clear   fkkhkont.
  REFRESH i_fkkopk.
  REFRESH i_fkkop.
ENDFORM.                               " INIT_MASS_POST

*&---------------------------------------------------------------------*
*&      Form  EXE_FUNC_MODULES_0360
*&---------------------------------------------------------------------*
*       Calculate the dunning charges and create line items if         *
*       necessary
*----------------------------------------------------------------------*
FORM exe_func_modules_0360 CHANGING e_error LIKE boole-boole.

  DATA: t_fimsg LIKE fimsg OCCURS 1 WITH HEADER LINE.

  LOOP AT t_fbstab_0360.
    CALL FUNCTION t_fbstab_0360-funcc
      TABLES
        t_fkkmaze     = i_fkkmaze
        t_fkkmakt     = i_fkkmakt
        t_fkkop       = i_fkkop
        t_fkkopk      = i_fkkopk
        t_fimsg       = t_fimsg
        t_fkkopl      = i_fkkopl
      CHANGING
        c_fkkmako     = <fkkmako>
        c_fkkko       = fkkko
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc <> 0.
      e_error = 'X'.
      PERFORM log_symsg USING space.
    ENDIF.
  ENDLOOP.
* For Situation Handling
  PERFORM log_cloud TABLES t_fimsg.
* log the result
  PERFORM log_300 TABLES t_fimsg.
  SET EXTENDED CHECK OFF.
* Where-used list
  IF 1 = 2. CALL FUNCTION 'FKK_SAMPLE_0360'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                               " EXE_FUNC_MODULES_0360

*&---------------------------------------------------------------------*
*&      Form  EXE_FUNC_MODULES_0361
*&---------------------------------------------------------------------*
*       Calculate the dunning charges and create line items if         *
*       necessary
*----------------------------------------------------------------------*
FORM exe_func_modules_0361 CHANGING e_error LIKE boole-boole.

  DATA: t_fimsg LIKE fimsg OCCURS 1 WITH HEADER LINE.

  LOOP AT t_fbstab_0361.
    CALL FUNCTION t_fbstab_0361-funcc
      TABLES
        t_fkkmaze     = i_fkkmaze
        t_fkkmakt     = i_fkkmakt
        t_fkkop       = i_fkkop
        t_fkkopk      = i_fkkopk
        t_fimsg       = t_fimsg
        t_fkkopl      = i_fkkopl
      CHANGING
        c_fkkmako     = <fkkmako>
        c_fkkko       = fkkko
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc <> 0.
      PERFORM log_symsg USING space.
      e_error = 'X'.
    ENDIF.
  ENDLOOP.
* For Situation Handling
  PERFORM log_cloud TABLES t_fimsg.
* log the result
  PERFORM log_300 TABLES t_fimsg.

  SET EXTENDED CHECK OFF.
* Where-used list
  IF 1 = 2. CALL FUNCTION 'FKK_SAMPLE_0361'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                               " EXE_FUNC_MODULES_0361

*&---------------------------------------------------------------------*
*&      Form  EXE_FUNC_MODULES_0362
*&---------------------------------------------------------------------*
*       Calculate the dunning charges and create line items if         *
*       necessary
*----------------------------------------------------------------------*
FORM exe_func_modules_0362 CHANGING e_error LIKE boole-boole.

  DATA: t_fimsg LIKE fimsg OCCURS 1 WITH HEADER LINE.

  LOOP AT t_fbstab_0362.
    CALL FUNCTION t_fbstab_0362-funcc
      TABLES
        t_fkkmaze     = i_fkkmaze
        t_fkkmakt     = i_fkkmakt
        t_fkkop       = i_fkkop
        t_fkkopk      = i_fkkopk
        t_fimsg       = t_fimsg
        t_fkkopl      = i_fkkopl
      CHANGING
        c_fkkmako     = <fkkmako>
        c_fkkko       = fkkko
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc <> 0.
      PERFORM log_symsg USING space.
      e_error = 'X'.
    ENDIF.
  ENDLOOP.
* For Situation Handling
  PERFORM log_cloud TABLES t_fimsg.
* log the result
  PERFORM log_300 TABLES t_fimsg.

  SET EXTENDED CHECK OFF.
* Where-used list
  IF 1 = 2. CALL FUNCTION 'FKK_SAMPLE_0362'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                               " EXE_FUNC_MODULES_0362

*&---------------------------------------------------------------------*
*&      Form  EXE_FUNC_MODULES_0370
*&---------------------------------------------------------------------*
*       Calculate the dunning interest and create line items if        *
*       necessary
*----------------------------------------------------------------------*
FORM exe_func_modules_0370 CHANGING e_error LIKE boole-boole.

  DATA: t_fimsg LIKE fimsg OCCURS 1 WITH HEADER LINE.

  LOOP AT t_fbstab_0370.
    CALL FUNCTION t_fbstab_0370-funcc
      TABLES
        t_fkkmaze     = i_fkkmaze
        t_fkkmakt     = i_fkkmakt
        t_fkkop       = i_fkkop
        t_fkkopl      = i_fkkopl
        t_fkkopk      = i_fkkopk
        t_fimsg       = t_fimsg
        t_fkkia       = t_fkkia
        t_fkkih       = t_fkkih
      CHANGING
        c_fkkmako     = <fkkmako>
        c_fkkko       = fkkko
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc <> 0.
      PERFORM log_symsg USING space.
      e_error = 'X'.
    ENDIF.
  ENDLOOP.
* For Situation Handling
  PERFORM log_cloud TABLES t_fimsg.
* log the result
  PERFORM log_300 TABLES t_fimsg.

  SET EXTENDED CHECK OFF.
* Where-used list
  IF 1 = 2. CALL FUNCTION 'FKK_SAMPLE_0370'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                               " EXE_FUNC_MODULES_0370

*&---------------------------------------------------------------------*
*&      Form  EXE_FUNC_MODULES_0380
*&---------------------------------------------------------------------*
*       Allow user to check the data after all activities              *
*----------------------------------------------------------------------*
FORM exe_func_modules_0380 CHANGING e_error.

  DATA: t_fimsg LIKE fimsg OCCURS 1 WITH HEADER LINE.

  LOOP AT t_fbstab_0380.
    CALL FUNCTION t_fbstab_0380-funcc
      EXPORTING
        i_fkkmako     = <fkkmako>
      TABLES
        t_fkkmaze     = i_fkkmaze
        t_fimsg       = t_fimsg
        t_fkkia       = t_fkkia
        t_fkkih       = t_fkkih
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc <> 0.
      PERFORM log_symsg USING space.
      e_error = 'X'.
    ENDIF.
  ENDLOOP.
* For Situation Handling
  PERFORM log_cloud TABLES t_fimsg.
* log the result
  PERFORM log_300 TABLES t_fimsg.

  SET EXTENDED CHECK OFF.
* Where-used list
  IF 1 = 2. CALL FUNCTION 'FKK_SAMPLE_0380'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                               " EXE_FUNC_MODULES_0340

*&---------------------------------------------------------------------*
*&      Form  MASS_POST
*&---------------------------------------------------------------------*
FORM mass_post CHANGING opbel   LIKE fkkko-opbel
                        e_error LIKE boole-boole.
  IF p_update = 'X' AND e_error <> 'X'.
    PERFORM line_item_complete_check CHANGING e_error.
    PERFORM line_item_post CHANGING opbel e_error.
    f_post = 'X'.
  ENDIF.
ENDFORM.                               " MASS_POST

*&---------------------------------------------------------------------*
*&      Form  MASS_POST_INTEREST
*&---------------------------------------------------------------------*
FORM mass_post_interest CHANGING opbel   LIKE fkkko-opbel
                                 e_error LIKE boole-boole.

  IF p_update = 'X' AND e_error <> 'X'.
    IF i_dunning_int IS INITIAL.
      PERFORM line_item_complete_check CHANGING e_error.
      PERFORM line_item_post CHANGING opbel e_error.
    ELSE.
      PERFORM post_multiple_interest_docs CHANGING e_error.
    ENDIF.
    f_post = 'X'.
  ELSE.
    REFRESH i_dunning_int.
  ENDIF.

ENDFORM.                               " MASS_POST_INTEREST

*&---------------------------------------------------------------------*
*&      Form  SET_OPSTA_INTEREST_DOC
*&---------------------------------------------------------------------*
FORM set_opsta_interest_doc.
  DATA wa_fkkop TYPE fkkop.
  IF i_dunning_int IS INITIAL.
    LOOP AT i_fkkop INTO wa_fkkop.
*         " New documents are without repetitions -> OPSTA = 001
      MOVE '001' TO wa_fkkop-opsta.
      MODIFY i_fkkop FROM wa_fkkop TRANSPORTING opsta.
    ENDLOOP.
  ELSE.
    LOOP AT i_dunning_int ASSIGNING FIELD-SYMBOL(<ls_interst_doc>).
      LOOP AT <ls_interst_doc>-fkkop ASSIGNING FIELD-SYMBOL(<ls_interest_doc_item>).
        <ls_interest_doc_item>-opsta = '001'.
      ENDLOOP.
    ENDLOOP.
  ENDIF.
ENDFORM.                               " SET_OPSTA_INTEREST_DOC

*&---------------------------------------------------------------------*
*&      Form  LINE_ITEM_COMPLETE_CHECK
*&---------------------------------------------------------------------*
FORM line_item_complete_check CHANGING e_error LIKE boole-boole.

* check if error has occured
  CHECK e_error <> 'X'.

*------- position prüfen ----------------------------------------------
  LOOP AT i_fkkopk.
    CALL FUNCTION 'FKK_FKKOPK_COMPLETE_CHECK'
      EXPORTING
        i_fkkko       = fkkko
        i_fkkopk      = i_fkkopk
*         importing
*       e_fkkhkont    = fkkhkont.
      EXCEPTIONS
        error_message = 1.
    IF sy-subrc <> 0.
      PERFORM log_symsg USING space.
      e_error = 'X'.
    ENDIF.
    has_items = 'X'.
  ENDLOOP.

*------- neue fkkop-positionen prüfen ---------------------------------
  LOOP AT i_fkkop.
    CALL FUNCTION 'FKK_FKKOP_COMPLETE_CHECK'
      EXPORTING
        i_fkkko       = fkkko
        i_fkkop       = i_fkkop
*         importing
*       e_fkkhkont    = fkkhkont.
      EXCEPTIONS
        error_message = 1.
    IF sy-subrc <> 0.
      PERFORM log_symsg USING space.
      e_error = 'X'.
    ENDIF.
    has_items = 'X'.
  ENDLOOP.

ENDFORM.                               " LINE_ITEM_COMPLETE_CHECK

*&---------------------------------------------------------------------*
*&      Form  LINE_ITEM_POST
*&---------------------------------------------------------------------*
FORM line_item_post CHANGING opbel   LIKE fkkko-opbel
                             e_error LIKE boole-boole.
  IF NOT has_items IS INITIAL AND e_error <> 'X'.
    CALL FUNCTION 'FKK_CREATE_DOC_MASS'
      EXPORTING
        i_fkkko       = fkkko
*       I_NEW_FIKEY   = ' '
      IMPORTING
*       e_comrq       =
        e_opbel       = opbel
*       e_fikey       =
      TABLES
        t_fkkop       = i_fkkop
        t_fkkopk      = i_fkkopk
        t_fkkopl      = i_fkkopl
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc <> 0.
      PERFORM log_symsg USING space.
      e_error = 'X'.
    ENDIF.
  ENDIF.
ENDFORM.                               " LINE_ITEM_POST

*&---------------------------------------------------------------------*
*&      Form  ADD_UPDATE_BUFFER
*&---------------------------------------------------------------------*
FORM add_update_buffer.
* decalaration
  DATA: lf_fkkstepcount TYPE fkkstepcount.

*-Update ITABS fuellen
  IF NOT <fkkmako> IS INITIAL.
    u_fkkmako = <fkkmako>.
    IF u_fkkmako-mdrkd NE '99991231'.            "Note 1871584
      u_fkkmako-mdrkd = sy-datum.
    ENDIF.                                       "Note 1871584
    APPEND u_fkkmako. upd_count = upd_count + 1.
  ENDIF.

  LOOP AT i_fkkmaze.
    u_fkkmaze = i_fkkmaze.
    IF u_fkkmako-mdrkd NE '99991231'.            "Note 1871584
      u_fkkmaze-mdrkd = sy-datum.
    ENDIF.                                       "Note 1871584
    APPEND u_fkkmaze. upd_count = upd_count + 1.
  ENDLOOP.

  LOOP AT i_fkkmakt.
    u_fkkmakt = i_fkkmakt.
    APPEND u_fkkmakt. upd_count = upd_count + 1.
  ENDLOOP.

  LOOP AT i_fkkmactivities.
    u_fkkmactivities = i_fkkmactivities.
    APPEND u_fkkmactivities. upd_count = upd_count + 1.
  ENDLOOP.

* Update counter for capacity planning
  CHECK NOT u_fkkmako-limited IS INITIAL.

  IF u_fkkmako-step_replaced IS INITIAL.     "No alternative step
*   Delete counter if found for this step
    SELECT  SINGLE * FROM fkkstepcount INTO lf_fkkstepcount
           WHERE  gpart     = u_fkkmako-gpart
           AND    vkontgrp  = u_fkkmako-vkontgrp
           AND    vtrefgrp  = u_fkkmako-vtrefgrp
           AND    itemgrp   = u_fkkmako-itemgrp
           AND    grpfield  = u_fkkmako-grpfield
           AND    step      = u_fkkmako-step.
    IF sy-subrc IS INITIAL.
*     Delete or set deletion mark
      IF lf_fkkstepcount-deleted IS INITIAL.
        MOVE: sy-datum        TO lf_fkkstepcount-changedate,
              'X'             TO lf_fkkstepcount-deleted,
              lf_fkkstepcount TO uf_fkkstepcount_mod.
      ELSE.
        MOVE lf_fkkstepcount TO uf_fkkstepcount_del.
      ENDIF.
    ELSE.
*     Try with group of previous dunning
      SELECT  SINGLE * FROM fkkstepcount INTO lf_fkkstepcount
             WHERE  gpart     = u_fkkmako-gpart
             AND    vkontgrp  = u_fkkmako-vkontgrp
             AND    vtrefgrp  = u_fkkmako-vtrefgrp
             AND    itemgrp   = u_fkkmako-itemgrp_last
             AND    grpfield  = u_fkkmako-grpfield_last
             AND    step      = u_fkkmako-step_last.
      IF sy-subrc IS INITIAL.
        IF NOT lf_fkkstepcount-deleted IS INITIAL.     " marked for deletion
*           Delete entry with deletion flag for previous group.
          MOVE lf_fkkstepcount TO uf_fkkstepcount_del.
        ELSEIF lf_fkkstepcount-step EQ u_fkkmako-step. " entry for this step found, group changed
*           Delete entry without deletion flag for previous group.
          MOVE lf_fkkstepcount TO uf_fkkstepcount_del.
*           Create new entry with deletion flag for this group.
          MOVE: sy-datum           TO lf_fkkstepcount-changedate,
                'X'                TO lf_fkkstepcount-deleted,
                u_fkkmako-itemgrp  TO lf_fkkstepcount-itemgrp,
                u_fkkmako-grpfield TO lf_fkkstepcount-grpfield.
          MOVE lf_fkkstepcount TO uf_fkkstepcount_mod.
        ENDIF.
      ENDIF.
    ENDIF.

  ELSE.                                      "Alternative step
*   Increase counter for replaced step
    SELECT  SINGLE * FROM fkkstepcount INTO lf_fkkstepcount
           WHERE  gpart     = u_fkkmako-gpart
           AND    vkontgrp  = u_fkkmako-vkontgrp
           AND    vtrefgrp  = u_fkkmako-vtrefgrp
           AND    itemgrp   = u_fkkmako-itemgrp_last
           AND    grpfield  = u_fkkmako-grpfield_last
           AND    step      = u_fkkmako-step_replaced
           AND    deleted   = space.
    IF NOT sy-subrc IS INITIAL.
*     New entry for this master data group
      CLEAR lf_fkkstepcount.
      MOVE: u_fkkmako-gpart         TO lf_fkkstepcount-gpart,
            u_fkkmako-vkontgrp      TO lf_fkkstepcount-vkontgrp,
            u_fkkmako-vtrefgrp      TO lf_fkkstepcount-vtrefgrp,
            u_fkkmako-step_replaced TO lf_fkkstepcount-step.
    ENDIF.
*   Actual grouping fields (new entry or grouping fields changed)
    MOVE: u_fkkmako-itemgrp         TO lf_fkkstepcount-itemgrp,
          u_fkkmako-grpfield        TO lf_fkkstepcount-grpfield.
    ADD 1                           TO lf_fkkstepcount-counter.
    MOVE sy-datum                   TO lf_fkkstepcount-changedate.
    MOVE lf_fkkstepcount TO uf_fkkstepcount_mod.
  ENDIF.

ENDFORM.                               " ADD_UPDATE_BUFFER

*&---------------------------------------------------------------------*
*&      Form  UPDATE_DFKKOP
*&---------------------------------------------------------------------*
FORM update_dfkkop.

* declaration
  DATA: max_opupw            LIKE fkkop-opupw,
        hu_dfkkop            LIKE h_dfkkop,
        ls_doc_cont_complete TYPE fkk_doc_cont_complete.

* check if program s in update mode and no error
  CHECK p_update = 'X'.

* coding wird in Funktionsbaustein ausgelagert
* coding now in function module "StGr 06.10.98

  CALL FUNCTION 'FKK_SET_OPSTA_FROM_FKKMAZE'
    EXPORTING
      i_fkkmako  = <fkkmako>
    TABLES
      xt_fkkmaze = i_fkkmaze.

* update document container
  CLEAR ls_doc_cont_complete.
  ls_doc_cont_complete-refty = if_fkk_doc_cont_const=>doc_cont_ref_type-inv_dunning.
  ls_doc_cont_complete-refid = cl_fkk_doc_cont_service=>build_refid_for_dunning(
    iv_laufd = <fkkmako>-laufd
    iv_laufi = <fkkmako>-laufi
    iv_gpart = <fkkmako>-gpart
    iv_vkont = <fkkmako>-vkont
    iv_mazae = <fkkmako>-mazae ).
  CALL FUNCTION 'FKK_CREATE_DOC_FINALIZE'
    EXPORTING
      is_doc_cont_complete = ls_doc_cont_complete.

* debt management implementation *********
  DATA lo_dm_badi TYPE REF TO badi_debt_set.
  TRY.
      GET BADI lo_dm_badi.

      IF lo_dm_badi IS BOUND.

        CALL BADI lo_dm_badi->update_dm
          EXPORTING
            is_mako = <fkkmako>
            it_maze = i_fkkmaze.

      ENDIF.

    CATCH cx_badi_not_implemented.
      " Do nothing because is not switched
  ENDTRY.
*******************************************

ENDFORM.                               " UPDATE_DFKKOP

*&---------------------------------------------------------------------*
*&      Form  MASS_UPDATE_FROM_BUFFER
*&---------------------------------------------------------------------*
FORM mass_update_from_buffer.

  DATA ls_doc_cont_complete TYPE fkk_doc_cont_complete.

  IF upd_count > 0 AND p_update = 'X'.
*   Call the event 0399 for customer specific change documents for the
*   dunning history
    PERFORM event_0399_for_modify_commands TABLES u_fkkmako
                                                  u_fkkmakt
                                                  u_fkkmaze.
    MODIFY fkkmakt FROM TABLE u_fkkmakt.
    MODIFY fkkmactivities FROM TABLE u_fkkmactivities.
    MODIFY fkkmako FROM TABLE u_fkkmako.
    MODIFY fkkmaze FROM TABLE u_fkkmaze.
*   Bonitaet (credit worthiness) and KPI trigger for credit management
    LOOP AT u_fkkmako
      WHERE mdrkd > 0.
      CALL FUNCTION 'FKK_WRITE_CREDIT_RATING_ENTRY'
        EXPORTING
          i_applk   = fkkmahnv-applk
          i_fkkmako = u_fkkmako
        EXCEPTIONS
          OTHERS    = 1.
      CALL METHOD cl_fkk_cr_kpi_trigger=>write_trigger
        EXPORTING
          iv_gpart = u_fkkmako-gpart.
    ENDLOOP.
    IF NOT uf_fkkstepcount_del IS INITIAL.
      DELETE fkkstepcount FROM uf_fkkstepcount_del.
    ENDIF.
    IF NOT uf_fkkstepcount_mod IS INITIAL.
      MODIFY fkkstepcount FROM uf_fkkstepcount_mod.
    ENDIF.

*    PERFORM flush_update_buffer.
  ENDIF.

* each time commit because of job log
* commit work.
ENDFORM.                               " MASS_UPDATE_FROM_BUFFER

**&--------------------------------------------------------------------*
**&      Form  EXE_FUNC_MODULES_0320
**&--------------------------------------------------------------------*
**      Execute the function modules at the end of the dunning print   *
**      run for cleaning up user specific data-storage                 *
**---------------------------------------------------------------------*
*form exe_func_modules_0320 changing e_error like boole-boole.
*
*  data: t_fimsg like fimsg occurs 1 with header line.
*
*  loop at t_fbstab_0320.
*    call function t_fbstab_0320-funcc
*         tables
*              t_fimsg       = t_fimsg
*         exceptions
*              error_message = 1
*              others        = 2.
*    if sy-subrc <> 0.
*      perform log_symsg using space.
*      e_error = 'X'.
*    endif.
*  endloop.
** log the result
*  perform log_320.      " auskommentiert:        tables t_fimsg.
*
*  set extended check off.
** Where-used list
*  if 1 = 2. call function 'FKK_SAMPLE_0320'. endif.
*  set extended check on.
*  check 1 = 0.
*
*endform.                               " EXE_FUNC_MODULES_0320

* 13.10.00 Laut Verwendungsnachweis nicht benötigt und ausgesternt (GD)
*&---------------------------------------------------------------------*
*&      Form  UPDATE_FKKMAHNV
*&---------------------------------------------------------------------*
*form update_fkkmahnv using i_xmpri like fkkmahnv-xmpri
*                           i_xperr like boole-boole.
**-nur bei Echtlauf
*  if p_update = 'X'.
**-nur wenn sich was geaendert haben sollte hinsichtlich
**-Mahnungen gedruckt und Fehler beim Mahndruck
**-nur wenn das letzte Intervall nicht schon das F (finished)
**-gesetzt hat
*    if fkkmahnv-xmpri <> i_xmpri and fkkmahnv-xmpri <> 'F'
*                                 or fkkmahnv-xperr <> i_xperr.
*      fkkmahnv-xmpri = i_xmpri.
*      fkkmahnv-xperr = i_xperr.
*      modify fkkmahnv.
*    endif.
**-Probedruck
*  else.
**-nur wenn sich was geaendert haben sollte hinsichtlich
**-Test Mahnungen gedruckt und Fehler beim Test Mahndruck
**-nur wenn das letzte Intervall nicht schon das F (finished)
**-gesetzt hat
*    if fkkmahnv-xtpri <> i_xmpri and fkkmahnv-xtpri <> 'F'
*                                 or fkkmahnv-xterr <> i_xperr.
*      fkkmahnv-xtpri = i_xmpri.
*      fkkmahnv-xterr = i_xperr.
*      modify fkkmahnv.
*    endif.
*  endif.
*endform.                               " UPDATE_FKKMAHNV

* Laut Verwendungsnachweis nicht benötigt, ausgesternt am 13.10.00 GD:
*&---------------------------------------------------------------------*
*&      Form  DEQUEUE_FKKMAHNV
*&---------------------------------------------------------------------*
*form dequeue_fkkmahnv.
*  call function 'DEQUEUE_EFKKMAHNV'
*       exporting
*            laufd  = para_0300-laufd
*            laufi  = para_0300-laufi
*       exceptions
*            others = 1.
*endform.                               " DEQUEUE_FKKMAHNV

*&---------------------------------------------------------------------*
*&      Form  FLUSH_UPDATE_BUFFER
*&---------------------------------------------------------------------*
FORM flush_update_buffer.
  upd_count = 0.
  REFRESH u_fkkmakt.
  REFRESH u_fkkmactivities.
  REFRESH u_fkkmaze.
  REFRESH u_fkkmako.
  CLEAR uf_fkkstepcount_del.
  CLEAR uf_fkkstepcount_mod.
ENDFORM.                               " FLUSH_UPDATE_BUFFER

**&--------------------------------------------------------------------
**&      Form  LOG_320
**&--------------------------------------------------------------------
*form log_320.  " Auskommentiert: tables t_fimsg structure fimsg.
*  perform message_append
*           tables global_t_prot_gpart global_t_prot_vkont
*           using '>3' 'S' 239
*           space space space space
*           space space .
*
*  set extended check off.
*  if 1 = 2. message s239(>3). endif.
*  set extended check on.
*
*  perform message_append
*           tables global_t_prot_gpart global_t_prot_vkont
*           using '>3' 'E' 247
*           para_0300-laufi para_0300-laufd space space
*           space space .
*
*  set extended check off.
*  if 1 = 2. message s239(>3). endif.
*  set extended check on.
*
*  perform message_append
*           tables global_t_prot_gpart global_t_prot_vkont
*           using '>3' 'S' 245
*           t_fbstab_0320-funcc space space space
*           space space .
*
*  set extended check off.
*  if 1 = 2. message s245(>3). endif.
*  set extended check on.
*
*  perform message_append
*           tables global_t_prot_gpart global_t_prot_vkont
*           using '>3' 'S' 239
*           space space space space
*           space space .
*
*  set extended check off.
*  if 1 = 2. message s239(>3). endif.
*  set extended check on.
*
*endform.

*&---------------------------------------------------------------------*
*&      Form  LOG_330
*&---------------------------------------------------------------------*
FORM log_330 TABLES t_fimsg STRUCTURE fimsg.

* For Situation Handling
  PERFORM log_cloud TABLES t_fimsg.
* log the FB results
  PERFORM log_300 TABLES t_fimsg.

ENDFORM.                                                    " LOG_330

*&---------------------------------------------------------------------*
*&      Form  LOG_340
*----------------------------------------------------------------------*
FORM log_340 TABLES t_fimsg STRUCTURE fimsg.

* For Situation Handling
  PERFORM log_cloud TABLES t_fimsg.
* log the FB result
  PERFORM log_300 TABLES t_fimsg.

ENDFORM.                                                    "log_340

*&---------------------------------------------------------------------*
*&      Form  LOG_OUTPUT
*&---------------------------------------------------------------------*
FORM log_output.

  CALL FUNCTION 'FI_MESSAGE_PROTOCOL'
*       EXPORTING
*            type_s_only = 'X'
    EXCEPTIONS
      no_message = 1
      not_batch  = 2
      OTHERS     = 3.
* Flush the log file
  PERFORM log_init USING space space.

ENDFORM.                               " LOG_OUTPUT

*&---------------------------------------------------------------------*
*&      Form  LOG_INIT
*&---------------------------------------------------------------------*
FORM log_init USING p_h_gpart LIKE fkkmako-gpart
                    p_h_vkont LIKE fkkmako-vkont.

  h_gpart = p_h_gpart.
  h_vkont = p_h_vkont.
  CALL FUNCTION 'FI_MESSAGE_INIT'
    EXCEPTIONS
      OTHERS = 1.

ENDFORM.                               " LOG_INIT

*&---------------------------------------------------------------------*
*&      Form  FILL_ICONS_OUT
*&---------------------------------------------------------------------*
FORM fill_icons_out.
  DESCRIBE TABLE t_faedn LINES tfill.
  IF tfill GT 0.
    READ TABLE t_faedn INDEX 1.
  ENDIF.
  IF t_faedn-sign EQ 'E' OR 'EQ/BT' NS t_faedn-option.
    CALL FUNCTION 'SELSCREEN_ICONS_SUPPLY'
      EXPORTING
        sign        = t_faedn-sign
        option      = t_faedn-option
      IMPORTING
        icon_result = h_icon_faedn.
  ELSE.
    CLEAR h_icon_faedn.
  ENDIF.
  PERFORM fill_icon_for_button USING tfill h_button_faedn.

ENDFORM.                               " FILL_ICONS_OUT

*&---------------------------------------------------------------------*
*&      Form  FILL_ICON_FOR_BUTTON
*&---------------------------------------------------------------------*
FORM fill_icon_for_button USING p_tfill LIKE sy-tfill
                                p_icon  LIKE rscsel-sop_i.
* fill icons for more (with white or green color)
  IF p_tfill LE 1.
    IF c_icon_enter IS INITIAL.
      CALL FUNCTION 'ICON_CREATE'
        EXPORTING
          name   = 'ICON_ENTER_MORE'
        IMPORTING
          result = c_icon_enter.
    ENDIF.
    p_icon = c_icon_enter.
  ELSE.
    IF c_icon_display IS INITIAL.
      CALL FUNCTION 'ICON_CREATE'
        EXPORTING
          name   = 'ICON_DISPLAY_MORE'
        IMPORTING
          result = c_icon_display.
    ENDIF.
    p_icon = c_icon_display.
  ENDIF.

ENDFORM.                               " FILL_ICON_FOR_BUTTON

*&---------------------------------------------------------------------*
*&      Form  INIT_1000
*&---------------------------------------------------------------------*
FORM init_1000.
  IF xdisplay = 'X'.
    LOOP AT SCREEN.
      CHECK screen-group1 EQ 'IO'.
      screen-input = 0.
      MODIFY SCREEN.
    ENDLOOP.
  ENDIF.

ENDFORM.                                                    " INIT_1000

*&---------------------------------------------------------------------*
*&      Form  OK_CODE_1000
*&---------------------------------------------------------------------*
FORM ok_code_1000.
* clear ok-code before any action
  h_ok_code = ok_code.
  CLEAR ok_code.
  CASE h_ok_code.

*   back
    WHEN 'CANC'.
      LEAVE TO SCREEN 0.

*   enter
*    WHEN 'ENTR'.
* ausgesternt wegen Vernetzungsproblem nach Anruf Thom Wiedmann PV
*      PERFORM HEAD_TO_TABLE.
*      CALL FUNCTION 'FKK_DUNNING_PARA_SEL_SET'
*           EXPORTING
*                I_LAUFD = LAUFKEY-LAUFD
*                I_LAUFI = LAUFKEY-LAUFI
*           EXCEPTIONS
*                OTHERS  = 1.


      LEAVE TO SCREEN 0.

*   More amount ranges
    WHEN 'AMMO'.
      PERFORM head_to_table.
      CALL FUNCTION 'COMPLEX_SELECTIONS_DIALOG'
        EXPORTING
          text         = TEXT-100
          just_display = xdisplay
        TABLES
          range        = t_faedn
        EXCEPTIONS
          cancelled    = 4.


  ENDCASE.

ENDFORM.                               " OK_CODE_1000

*&---------------------------------------------------------------------*
*&      Form  HEAD_TO_TABLE
*&---------------------------------------------------------------------*
FORM head_to_table.
  IF NOT t_faedn-low IS INITIAL.
    IF NOT t_faedn-high IS INITIAL.
      t_faedn-option = 'BT'.
    ELSE.
      t_faedn-option = 'EQ'.
    ENDIF.
    t_faedn-sign = 'I'.
    READ TABLE t_faedn WITH KEY
         sign = t_faedn-sign option = t_faedn-option
         low  = t_faedn-low  high   = t_faedn-high.
    IF sy-subrc <> 0.
      APPEND t_faedn.
    ENDIF.
  ENDIF.

ENDFORM.                               " HEAD_TO_TABLE

*&---------------------------------------------------------------------*
*&      Form  SPERRE_SUCHEN
*&---------------------------------------------------------------------*
* lesen Aktivitätenhistorie, um Beendigungssperre zu suchen
*----------------------------------------------------------------------*
* Achtung: VVKKMHIST ist kein FI-CA-Objekt !!!

*form sperre_suchen tables x_mhist structure vvkkmhist
*                      changing sperre.
*  loop at x_mhist.
*    if x_mhist-slnr > 0.               "nur Kopfsätze
*      continue.
*    endif.
*    select * from fkkmakt
*                  where laufd = x_mhist-laufd
*                    and laufi = x_mhist-laufi
*                    and gpart = x_mhist-gpart
*                    and vkont = x_mhist-vkont
*                    and mazae = x_mhist-mazae
*                    and intyp = 'BSM'.
*
*      if sy-dbcnt > 0.                 "Beendigungssperre gefunden
*        sperre = 'X'.
*        exit.                          "verlassen select fkkmakt
*      endif.
*    endselect.                         "FKKMAKT
*
*    if sperre = 'X'.
*      exit.                            "verlassen loop at x_mhist
*    endif.
*
*  endloop.                             "at x_mhist
*
*endform.                               " SPERRE_SUCHEN

*&---------------------------------------------------------------------*
*&      Form  ROLLBACK_WORK
*&---------------------------------------------------------------------*
FORM rollback_work.

  PERFORM log_output.
  IF f_post = 'X'.
    CALL FUNCTION 'FKK_ROLLBACK_POSTING_MEMORY'.
  ENDIF.
  PERFORM flush_update_buffer.
  ROLLBACK WORK.
  f_skip = 'X'.
*  mac_appl_log_msg 'W' '>3' '341' space space space space
*              '1' para_0300-probclass.
  CALL FUNCTION 'FKK_AKTIV2_EMMA_LOG_MSG'
    EXPORTING
      i_msgty                  = 'W'
      i_msgid                  = '>3'
      i_msgno                  = '341'
      i_msgv1                  = space
      i_msgv2                  = space
      i_msgv3                  = space
      i_msgv4                  = space
      i_probclass_this_message = '1'
      i_ma_desired_probclass   = para_0300-probclass
      i_emma_priority          = '1'.

  IF 1 = 2. MESSAGE w341(>3). ENDIF.


  CALL FUNCTION 'FKK_AKTIV2_EMMA_UNREG_BUS_OBJ'
    EXPORTING
      i_ma_desired_probclass = para_0300-probclass
      i_emma_priority        = '4'.

ENDFORM.                               " ROLLBACK_WORK

*&---------------------------------------------------------------------*
*&      Form  fill_icons_1260
*&---------------------------------------------------------------------*
FORM fill_icons_1260.
  DATA: tfill TYPE i.

* icons for gpart ranges
  DESCRIBE TABLE gt_mahnv LINES tfill.
  IF tfill GT 0.
    READ TABLE gt_mahnv INDEX 1.
  ENDIF.
  IF gt_mahnv-sign EQ 'E' OR 'EQ/BT' NS gt_mahnv-option.
    CALL FUNCTION 'SELSCREEN_ICONS_SUPPLY'
      EXPORTING
        sign        = gt_mahnv-sign
        option      = gt_mahnv-option
      IMPORTING
        icon_result = h_icon_mahnv.
  ELSE.
    CLEAR h_icon_mahnv.
  ENDIF.
* If no include occurs ensure green arrow.
  IF ( ( tfill = 1 ) AND
     ( ( gt_mahnv-sign NE 'I' ) OR
     ( gt_mahnv-option NE 'EQ' AND gt_mahnv-option NE 'BT'  ) ) ).
    tfill = 2.
  ENDIF.
  PERFORM fill_icon_for_button(saplfkk4) USING tfill h_button_mahnv.

ENDFORM.                               " fill_icons_1260

*&---------------------------------------------------------------------*
*&      Form  toggle_1260
*&---------------------------------------------------------------------*
FORM toggle_1260.

  DATA: h_wmode TYPE wmode_kk.

  CALL FUNCTION 'FKK_AKTIV2_WMODE_GET'
    IMPORTING
      e_wmode = h_wmode.

  IF h_wmode = '03'.
    LOOP AT SCREEN.
      CHECK screen-group1 EQ 'IO'.
      screen-input = 0.
      MODIFY SCREEN.
    ENDLOOP.
  ENDIF.

ENDFORM.                               " toggle_1260

*&---------------------------------------------------------------------*
*&      Form  okcode_1260_gpmo
*&---------------------------------------------------------------------*
FORM okcode_1260_mvmo.
* declarations
  DATA: h_wmode TYPE wmode_kk.
  DATA: h_display_only TYPE c VALUE ' '.
  DATA: h_rsoptions TYPE rsoptions.

* determine mode
  CALL FUNCTION 'FKK_AKTIV2_WMODE_GET'
    IMPORTING
      e_wmode = h_wmode.

  IF h_wmode = '03'.
    h_display_only = 'X'.
  ENDIF.

* Disallow all option
  PERFORM exclude_all_options CHANGING h_rsoptions.
* Allow only Between and Equal
  h_rsoptions-bt = ' '.
  h_rsoptions-eq = ' '.
  CALL FUNCTION 'COMPLEX_SELECTIONS_DIALOG'
    EXPORTING
      text             = 'Mahnverfahren'(100)
      just_display     = h_display_only
      just_incl        = 'X'
      excluded_options = h_rsoptions
      help_field       = 'FKKMA_DYNP_1260-LO'
    TABLES
      range            = gt_mahnv
    EXCEPTIONS
      cancelled        = 4.

* No cancellation on complex dialog
  IF sy-subrc = 0.
    CALL FUNCTION 'FKK_AKTIV2_CHANGED_SET'.
  ENDIF.

ENDFORM.                               " okcode_1260_gpmo

*&---------------------------------------------------------------------*
*&      Form  EXCLUDE_ALL_OPTIONS
*&---------------------------------------------------------------------*
FORM exclude_all_options CHANGING c_rsoptions STRUCTURE rsoptions.

* declarations
  DATA: h_goon TYPE c VALUE 'X'.
  FIELD-SYMBOLS: <fs>.

* Set all component to 'X' = exclude
  WHILE h_goon = 'X'.
    ASSIGN COMPONENT sy-index OF
           STRUCTURE c_rsoptions TO <fs>.
    IF sy-subrc <> 0.
      h_goon = ' '.
    ELSE.
      <fs> = 'X'.
    ENDIF.

  ENDWHILE.

ENDFORM.                    "exclude_all_options

**&--------------------------------------------------------------------*
**&      Form  items_convert_currency
**&--------------------------------------------------------------------*
**       Die Posten der Tabelle T_FKKOP werden auf die abweichende
**       Regulierungswährung umgestellt
**---------------------------------------------------------------------*
*form items_convert_currency tables   t_tfk042c structure tfk042c
*                                     t_fkkop structure t_fkkop
*                            using i_datum like fkk_mad_dates-ausdt.
*
** IN THE PRESENT VERSION ONLY CONVERT TO EURO AND NO DATE
** IS REGARDED!
*
*  data: l_index like sy-index.
*  constants     co_str_fkkop  type  ddobjname value 'FKKOP'.
*
*  loop at t_fkkop .
*    add 1 to l_index .
*    call function 'EWU_FICA_CONVERT_ANY_STRUCTURE'
*         exporting
*              i_structure_name = co_str_fkkop
*         changing
*              c_data           = t_fkkop.
*    modify t_fkkop index l_index .
*  endloop.
*
**  data: lt_tfk042c like tfk042c occurs 0 with header line.
**  clear lt_tfk042c. refresh lt_tfk042c.
**
**  loop at t_fkkop.
**    loop at t_tfk042c where proid = '0002'
**                            opbuk = t_fkkop-opbuk
**                            waers = t_fkkop-waers.
**       if datum <= i_datum.
**         append lt_tfk042c from t_tfk042c.
**       endif.
**
**                                datum <= i_datum.
**    if sys.
**    CALL FUNCTION 'EWU_FICA_CONVERT_ANY_STRUCTURE'
**      EXPORTING
**        i_structure_name       = 'FKKOP'
**      changing
**        c_data                 = t_fkkop.
**    modify t_fkkop index sy-tabix.                .
**  endloop.
**
*endform.                    " items_convert_currency

*&---------------------------------------------------------------------*
*&      Form  read_tfk042_customizing
*&---------------------------------------------------------------------*
FORM read_tfk042c_customizing TABLES t_tfk042c STRUCTURE tfk042c.

  DESCRIBE TABLE t_tfk042c LINES sy-tfill.
  IF sy-tfill = 0.
    SELECT * FROM  tfk042c INTO TABLE t_tfk042c
            WHERE proid = '0002'.
  ENDIF.
*  sort t_tfk042c by proid opbuk waers datum.

ENDFORM.                    " read_tfk042_customizing
*&---------------------------------------------------------------------*
*&      Form  fill_parameter_for_sec
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_I_BASICS  text
*      <--P_H_AKTYP  text
*      <--P_H_RESOB  text
*----------------------------------------------------------------------*
FORM fill_parameter_for_sec USING    x_basics TYPE fkk_mad_basics
                            CHANGING y_aktyp  TYPE aktyp_kk
                                     y_resob  TYPE resob_kk
                                     y_resky  TYPE resky_kk .
  DATA: h_use_mass_doc TYPE use_mass_doc_kk.
  DATA: h_runkey TYPE fkk_mad_runkey,
        h_resky  TYPE resky_kk.
* Check if mass posting is desired
  CALL FUNCTION 'FKK_AKTIV_GET_MASSDOC_FOR_AKTY'
    EXPORTING
      i_aktyp        = x_basics-runkey-aktyp
    IMPORTING
      e_use_mass_doc = h_use_mass_doc.

* If mass posting is desired, call start routine
  IF h_use_mass_doc = 'X'.

* pick up resob
    CALL FUNCTION 'FKK_AKTIV_GET_RESOB_FOR_AKTYP'
      EXPORTING
        i_aktyp = x_basics-runkey-aktyp
      IMPORTING
        e_resob = y_resob.

* construct resky
    CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
      EXPORTING
        i_aktyp  = x_basics-runkey-aktyp
        i_laufd  = x_basics-runkey-laufd
        i_laufi  = x_basics-runkey-laufi
      IMPORTING
        e_runkey = h_runkey.

    y_resky = h_runkey .

  ENDIF.
ENDFORM.                    " fill_parameter_for_sec

*&---------------------------------------------------------------------*
*&      Form  toggle_1290
*&---------------------------------------------------------------------*
FORM toggle_1290.

  DATA: h_wmode TYPE wmode_kk.

  CALL FUNCTION 'FKK_AKTIV2_WMODE_GET'
    IMPORTING
      e_wmode = h_wmode.

  IF h_wmode = '03'.
    LOOP AT SCREEN.
      CHECK screen-group1 EQ 'IO'.
      screen-input = 0.
      MODIFY SCREEN.
    ENDLOOP.
  ENDIF.

ENDFORM.                    " toggle_1290
*&---------------------------------------------------------------------*
*&      Form  event_0311
*&---------------------------------------------------------------------*
*       Additional open items are read
*----------------------------------------------------------------------*
*      -->P_LT_FKKVKP
*----------------------------------------------------------------------*
FORM event_0311  TABLES   p_lt_fkkvkp
                 USING    u_faedn_low  TYPE faedn_kk
                          u_faedn_high TYPE faedn_kk.
* declaration
  DATA: t_fimsg LIKE fimsg OCCURS 1 WITH HEADER LINE.
  LOOP AT t_fbstab_0311.

    CALL FUNCTION t_fbstab_0311-funcc
      EXPORTING
        para_0300      = para_0300
        i_faedn_low    = u_faedn_low
        i_faedn_high   = u_faedn_high
      IMPORTING
        e_flag         = flag
      TABLES
        t_fkkop        = t_fkkop
        t_fkkvkp       = p_lt_fkkvkp
        t_fimsg        = t_fimsg
      EXCEPTIONS
        internal_error = 1
        OTHERS         = 3.

  ENDLOOP.
* log the result
  PERFORM log_300 TABLES t_fimsg.

* Verwendungsnachweis
  SET EXTENDED CHECK OFF.
  IF 1 = 0. CALL FUNCTION 'FKK_SAMPLE_0311'. ENDIF.
  SET EXTENDED CHECK ON.

ENDFORM.                    " event_0311
*&---------------------------------------------------------------------*
*&      Form  interest_doc_memory_set
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM interest_doc_memory_set.

  CLEAR: gf_fkkko_save, gt_fkkop_save, gt_fkkopk_save.
  MOVE: fkkko      TO gf_fkkko_save,
        i_fkkop[]  TO gt_fkkop_save,
        i_fkkopk[] TO gt_fkkopk_save.

ENDFORM.                    " interest_doc_memory_set.
*&---------------------------------------------------------------------*
*&      Form  interest_doc_memory_get
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM interest_doc_memory_get .

  CLEAR: fkkko, i_fkkop[], i_fkkopk[].
  MOVE: gf_fkkko_save  TO fkkko,
        gt_fkkop_save  TO i_fkkop[],
        gt_fkkopk_save TO i_fkkopk[].

ENDFORM.                    " interest_doc_memory_get
*&---------------------------------------------------------------------*
*&      Form  GET_BUPA_PREPARE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM get_bupa_prepare .

  DATA: lt_partner TYPE  gpart_tab,
        ls_partner TYPE  fkk_gpart.

  LOOP AT akt_fkkmako ASSIGNING <fkkmako>.
    ls_partner-gpart = <fkkmako>-gpart.
    APPEND ls_partner TO lt_partner.
  ENDLOOP.
  SORT lt_partner.
  DELETE ADJACENT DUPLICATES FROM lt_partner.

  IF NOT lt_partner[] IS INITIAL.
*------ fill GPSHAD buffer (for FKK_BP_EXTRACT_GET)
    CALL FUNCTION 'FKK_BP_EXTRACT_INIT_BUFFER'
      TABLES
        it_bp_values = lt_partner.
  ENDIF.

ENDFORM.                    " GET_BUPA_PREPARE
*&---------------------------------------------------------------------*
*&      Form  GET_CONTRACC_PREPARE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM get_contracc_prepare .

  DATA: lt_acckey TYPE fkkacckey_t,
        ls_acckey TYPE fkkacckey.

  CLEAR: lt_acckey[].
  LOOP AT akt_fkkmako ASSIGNING <fkkmako>.
    CHECK <fkkmako>-vkont IS NOT INITIAL.
    ls_acckey-vkont = <fkkmako>-vkont.
    ls_acckey-gpart = <fkkmako>-gpart.
    APPEND ls_acckey TO lt_acckey.
  ENDLOOP.
  SORT lt_acckey.
  DELETE ADJACENT DUPLICATES FROM lt_acckey.

  IF NOT lt_acckey[] IS INITIAL.
*------ fill account buffer (for FKK_ACCOUNT_READ)
    DESCRIBE TABLE lt_acckey LINES sy-tfill.
    CALL FUNCTION 'FKK_ACCOUNT_INIT_BUFFER'
      EXPORTING
        iv_tfill_vkp = sy-tfill
        iv_refr_only = space
        it_acckey    = lt_acckey.
  ENDIF.

ENDFORM.                    " GET_CONTRACC_PREPARE
*&---------------------------------------------------------------------*
*&      Form  POST_MULTIPLE_INTEREST_DOCS
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_E_ERROR  text
*----------------------------------------------------------------------*
FORM post_multiple_interest_docs CHANGING e_error LIKE boole-boole.

  DATA lv_int_opbel TYPE opbel_kk.

* check if error has occured
  CHECK e_error <> 'X'.

  LOOP AT i_dunning_int ASSIGNING FIELD-SYMBOL(<ls_dunning_int>).
    has_items = abap_false.
*------- position prüfen ----------------------------------------------
    LOOP AT <ls_dunning_int>-fkkopk ASSIGNING FIELD-SYMBOL(<ls_fkkopk>).
      CALL FUNCTION 'FKK_FKKOPK_COMPLETE_CHECK'
        EXPORTING
          i_fkkko       = <ls_dunning_int>-fkkko
          i_fkkopk      = <ls_fkkopk>
        EXCEPTIONS
          error_message = 1.
      IF sy-subrc <> 0.
        PERFORM log_symsg USING space.
        e_error = 'X'.
      ENDIF.
      has_items = 'X'.
    ENDLOOP.

*------- neue fkkop-positionen prüfen ---------------------------------
    LOOP AT <ls_dunning_int>-fkkop ASSIGNING FIELD-SYMBOL(<ls_fkkop>).
      CALL FUNCTION 'FKK_FKKOP_COMPLETE_CHECK'
        EXPORTING
          i_fkkko       = <ls_dunning_int>-fkkko
          i_fkkop       = <ls_fkkop>
        EXCEPTIONS
          error_message = 1.
      IF sy-subrc <> 0.
        PERFORM log_symsg USING space.
        e_error = 'X'.
      ENDIF.
      has_items = 'X'.
    ENDLOOP.

    IF NOT has_items IS INITIAL AND e_error <> 'X'.
      CALL FUNCTION 'FKK_CREATE_DOC_MASS'
        EXPORTING
          i_fkkko       = <ls_dunning_int>-fkkko
        IMPORTING
          e_opbel       = <ls_dunning_int>-fkkko-opbel
        TABLES
          t_fkkop       = <ls_dunning_int>-fkkop
          t_fkkopk      = <ls_dunning_int>-fkkopk
          t_fkkopl      = <ls_dunning_int>-fkkopl
        EXCEPTIONS
          error_message = 1
          OTHERS        = 2.
      IF sy-subrc <> 0.
        PERFORM log_symsg USING space.
        e_error = 'X'.
      ENDIF.
      " fill FKKMAZE-MIBEL
      FIELD-SYMBOLS <ls_fkkmaze> TYPE fkkmaze.
      DATA lv_tfk056a TYPE  tfk056a.
      LOOP AT <ls_dunning_int>-fkkia ASSIGNING FIELD-SYMBOL(<ls_fkkia>).
        "read interest calculation rule for calculator
        CALL FUNCTION 'FKK_DB_TFK056A_SINGLE'
          EXPORTING
            i_ikey    = <ls_fkkia>-ikey
          IMPORTING
            e_tfk056a = lv_tfk056a.
        IF lv_tfk056a-iallz IS INITIAL.
          READ TABLE i_fkkmaze ASSIGNING <ls_fkkmaze> WITH KEY opbel = <ls_fkkia>-opbel
                                                               opupk = <ls_fkkia>-opupk
                                                               opupw = <ls_fkkia>-opupw
                                                               opupz = <ls_fkkia>-opupz.
        ELSE.
          READ TABLE i_fkkmaze ASSIGNING <ls_fkkmaze> WITH KEY opbel = <ls_fkkia>-opbel
                                                            opupk = <ls_fkkia>-opupk
                                                            opupw = <ls_fkkia>-opupw.
        ENDIF.
        <ls_fkkmaze>-mibel = <ls_dunning_int>-fkkko-opbel.
      ENDLOOP.
    ENDIF.
  ENDLOOP.

  IF lines( i_dunning_int ) = 1.
    READ TABLE i_dunning_int ASSIGNING <ls_dunning_int> INDEX 1.
    <fkkmako>-mibel = <ls_dunning_int>-fkkko-opbel.
  ENDIF.

ENDFORM.                    " POST_MULTIPLE_INTEREST_DOCS

**&---------------------------------------------------------------------*
**& Form GET_NEXT_MAKO
**&---------------------------------------------------------------------*
**& text
**&---------------------------------------------------------------------*
**      -->P_L_RT_GPART
**      -->P_L_RT_VKONT
**      -->P_I_LOW
**      -->P_I_HIGH
**      -->P_LAUFD
**      -->P_LAUFI
**      -->P_H_FKK_AMD_MAHN
**      -->P_LV_MAKO_ACTIVE
**      -->P_COUNT_DUNNINGS
**      -->P_SUCCESS_COUNT
**      -->P_ERROR_COUNT
**&---------------------------------------------------------------------*
*FORM GET_NEXT_MAKO  TABLES   P_L_RT_GPART     STRUCTURE fkkr_gpart
*                             P_L_RT_VKONT     STRUCTURE fkkr_vkont
*                    USING    P_I_LOW          TYPE c
*                             P_I_HIGH         TYPE c
*                             P_LAUFD          LIKE fkkmako-laufd
*                             P_LAUFI          LIKE fkkmako-laufi
*                             P_H_FKK_MAD_MAHN TYPE fkk_mad_mahn
*                    CHANGING p_lv_mako_active TYPE xfeld
*                             p_count_dunnings TYPE p
*                             p_success_count  TYPE p
*                             p_error_count    TYPE p.
*
*  DATA: sorttab(72)    TYPE c OCCURS 100 WITH HEADER LINE,
*        lv_inttp       TYPE inttp_kk,
*        lt_laufdi      TYPE fkkbwlaufdi_t,
*        lv_laufdi      TYPE fkkbwlaufdi,
*        lv_error       TYPE xfeld.
*  DATA: h_error_local  TYPE boole_d.
*  DATA  l_objkey       TYPE swo_typeid.
*  DATA: l_tfk047b      TYPE tfk047b,
*        l_tfk047u      TYPE tfk047u.
*  DATA: l_intfirst     TYPE intfirst_kk,
*        wa_fkkop       TYPE fkkop,
*        lt_message     TYPE fkk_t_msg_text,
*        lv_message     TYPE fkk_msg_text.
*
**------- ... for optimized database access
*  DATA: lo_opt             TYPE REF TO if_fkk_optimization_settings,
*        lv_activ_vkp_buf   TYPE C,
*        lv_activ_bp_buf    TYPE C.
*
** Die SORTTAB kann der Kunde im event 310 setzen. Da der event 310
** nicht in diesem FuBa aufgerufen wird, sondern im event 1797, muss
** der Wert über das 'globale Gedächtnis' einer geeigneten Funktions-
** gruppe übertragen werden.
** get the sorting table out of the global memory
*  CALL FUNCTION 'FKK_DUNNING_PARAMETER_GET'
*    TABLES
*      t_sorttab = sorttab.
*
**-die zum aktuellen Mahnlauf und zum aktuellen Intervall gehörenden----
**-Mahnkoepfe besorgen--------------------------------------------------
*  IF p_h_fkk_mad_mahn-xrelea IS INITIAL.
*    SELECT * FROM fkkmako INTO TABLE akt_fkkmako
*            WHERE laufd = p_laufd
*            AND   laufi = p_laufi
*            AND   gpart IN p_l_rt_gpart
*            AND   vkont IN p_l_rt_vkont
*            AND   mdrkd = '00000000'     "nur noch nicht gedruckte
*            AND   xmsto = ' '            " nur nicht storniert
*            ORDER BY (sorttab).
**   Delete not released dunning notices
*    DELETE akt_fkkmako WHERE relea EQ 'X'.
*    IF sy-subrc = 0.
*      CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
*        EXPORTING
*          i_msgty                  = 'W'
*          i_msgid                  = '>W'
*          i_msgno                  = '026'
*          i_msgv1                  = p_laufd
*          i_msgv2                  = p_laufi
*          i_msgv3                  = space
*          i_msgv4                  = space
*          i_probclass_this_message = '4'
*        CHANGING
*          i_desired_probclass      = para_0300-probclass.
*    ENDIF.
*
*  ELSE.
*    SELECT * FROM fkkmako INTO TABLE akt_fkkmako
*          WHERE gpart   IN p_l_rt_gpart
*          AND   vkont   IN p_l_rt_vkont
*          AND   mdrkd    = '00000000'
*          AND   xmsto    = ' '
*          AND   limited  = 'X'
*          AND   relea    = ' '
*          AND   reldate NE '00000000'
*    ORDER BY (sorttab).
*  ENDIF.
*
*
*  CLEAR: f_skip, f_leave, f_post.
*
** Prepare for BW Delta Queue
*  CALL FUNCTION 'FKK_BWDUN_ACTIVE_CHECK'
*    CHANGING
*      ev_mako_active = p_lv_mako_active.
*
*  IF NOT p_lv_mako_active IS INITIAL.
*    IF i_basics-tech-object EQ 'GPART'.
*      MOVE '1' TO lv_inttp.
*    ELSE.
*      MOVE '2' TO lv_inttp.
*    ENDIF.
*    IF p_h_fkk_mad_mahn-xrelea IS INITIAL.
**     Only one dunning proposal run (laufd/laufi) is in process
*      MOVE: p_laufd TO lv_laufdi-laufd,
*            p_laufi TO lv_laufdi-laufi.
*      APPEND lv_laufdi TO lt_laufdi.
*    ELSE.
**     For 'dunning notices from release procedure' > 1 dunning proposal runs are possible
*      LOOP AT akt_fkkmako ASSIGNING <fkkmako>.
*        CHECK <fkkmako>-laufd NE lv_laufdi-laufd OR
*              <fkkmako>-laufi NE lv_laufdi-laufi.
*        MOVE-CORRESPONDING <fkkmako> TO lv_laufdi.
*        COLLECT lv_laufdi INTO lt_laufdi.
*      ENDLOOP.
*    ENDIF.
*
*    IF NOT akt_fkkmako[] IS INITIAL.
*      CALL FUNCTION 'FKK_BWDUN_DELTA_QUEUE_PREP'
*        EXPORTING
*          it_laufdi = lt_laufdi
*          iv_intlo  = p_i_low
*          iv_inthi  = p_i_high
*          iv_inttp  = lv_inttp.
*    ENDIF.
*  ENDIF.
*
*
*  CALL FUNCTION 'FKKMACNT_INIT'
*    EXPORTING
*      i_aktyp = i_basics-runkey-aktyp
*    EXCEPTIONS
*      OTHERS  = 0.
*
**------- ... for optimized database access
*  lo_opt           = cl_fkk_optimization_settings=>get_instance( ).
*  lv_activ_bp_buf  = lo_opt->is_active( cl_fkk_optimization_settings=>cc_fica_dunnact_prefetch_bp ).
*  lv_activ_vkp_buf = lo_opt->is_active( cl_fkk_optimization_settings=>cc_fica_dunnact_prefetch_ca ).
*
*  IF lv_activ_bp_buf = 'X'.
*    PERFORM get_bupa_prepare.
*  ENDIF.
*
*  IF lv_activ_vkp_buf = 'X'.
*   PERFORM get_contracc_prepare.
*  ENDIF.
*
*  LOOP AT akt_fkkmako ASSIGNING <fkkmako>.
*
*    p_count_dunnings = p_count_dunnings + 1.
*    h_error_local  = space.
*
*    CLEAR l_objkey.
*    l_objkey(8)    = <fkkmako>-laufd.
*    l_objkey+8(6)  = <fkkmako>-laufi.
*    l_objkey+14(10) = <fkkmako>-gpart.
*    l_objkey+24(12) = <fkkmako>-vkont.
*    l_objkey+36(6)  = <fkkmako>-mazae.
*    CALL FUNCTION 'FKK_AKTIV2_EMMA_REG_BUS_OBJ'
*      EXPORTING
*        i_bparea           = 'DUNN'
*        i_bpcode           = 'DUNNACT'
*        i_main_bus_objtype = 'CA_DUNNING'
*        i_main_bus_objkey  = l_objkey.
*
*
**   Look for single GPARTs or VKONTs which have been locked
*    IF i_basics-tech-object = 'GPART'.
*      READ TABLE gt_enqtab_gp WITH KEY gpart = <fkkmako>-gpart TRANSPORTING NO FIELDS.
*      IF sy-subrc = 0.
** will be processed in final lap
*        CONTINUE.
*      ENDIF.
*    ELSE.                " i_basics-tech-object = 'VKONT'
*      READ TABLE gt_enqtab_vk WITH KEY vkont = <fkkmako>-vkont TRANSPORTING NO FIELDS.
*      IF sy-subrc = 0.
** will be processed in final lap
*        CONTINUE.
*      ENDIF.
*    ENDIF.
*
*************************************************************************
**-Zeitpunkt 0330
**-Call of function modules for the new mako entry----------------------
*    PERFORM exe_func_modules_0330 CHANGING h_error_local.
**-if error occurs ignore further processing, log_output----------------
*    IF h_error_local = 'X'.
*      ADD 1 TO p_error_count.
*      PERFORM log_output.
*      f_skip = 'X'.
*      CLEAR h_error_local.
*      CONTINUE.
*    ENDIF.
*
*************************************************************************
**-FKKMAZE
**-Get all MAZE entrys for the current MAKO-----------------------------
*    REFRESH i_fkkmaze.
*    CALL FUNCTION 'FKK_DB_FKKMAZE_FORALL_FKKMAKO'
*      EXPORTING
*        x_laufd        = <fkkmako>-laufd
*        x_laufi        = <fkkmako>-laufi
*        x_gpart        = <fkkmako>-gpart
*        x_vkont        = <fkkmako>-vkont
*        x_mazae        = <fkkmako>-mazae
*        x_xinfo        = 'X'
*      TABLES
*        yt_fkkmaze     = i_fkkmaze
*        yt_fkkmareduct = i_fkkmareduct
*      EXCEPTIONS
*        not_found      = 1
*        OTHERS         = 2.
**-There are entrys for akt_fkkmako-------------------------------------
*    IF sy-subrc = 0.
**-Get all aktivities from fkkmakt historie-----------------------------
*      SELECT * FROM  fkkmactivities INTO TABLE i_fkkmactivities
*           WHERE  laufd       = <fkkmako>-laufd
*           AND    laufi       = <fkkmako>-laufi
*           AND    gpart       = <fkkmako>-gpart
*           AND    vkont       = <fkkmako>-vkont
*           AND    mazae       = <fkkmako>-mazae.
*
*      SELECT * FROM  fkkmakt INTO TABLE i_fkkmakt  "In standard dunning no entries should be in FKKMAKT
*           WHERE  laufd       = <fkkmako>-laufd
*           AND    laufi       = <fkkmako>-laufi
*           AND    gpart       = <fkkmako>-gpart
*           AND    vkont       = <fkkmako>-vkont
*           AND    mazae       = <fkkmako>-mazae.
*
**-Call of Function modules for the complete dunning data for mako------
*      PERFORM exe_func_modules_0340 CHANGING h_error_local.
**-if error occurs ignore further processing, log_output----------------
*      IF h_error_local = 'X'.
*        ADD 1 TO p_error_count.
*        PERFORM log_output.
*        f_skip = 'X'.
*        CLEAR h_error_local.
*        CONTINUE.
*      ENDIF.
*
*      IF NOT <fkkmako>-step IS INITIAL.
*        CALL FUNCTION 'FKK_GET_TFK047U'
*          EXPORTING
*            i_step          = <fkkmako>-step
*          IMPORTING
*            e_tfk047u       = l_tfk047u
*          EXCEPTIONS
*            not_found       = 1
*            parameter_error = 2
*            OTHERS          = 3.
*        IF sy-subrc <> 0.
*          MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
*                  WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
*          PERFORM rollback_work. CONTINUE.
*        ELSE.
*          MOVE l_tfk047u-intfirst TO l_intfirst.
*        ENDIF.
*
*      ELSE.
**     Get dunning level customizing
*        CALL FUNCTION 'FKK_GET_TFK047'
*          EXPORTING
*            i_mahnv   = <fkkmako>-mahnv
*            i_mahns   = <fkkmako>-mahns
*          IMPORTING
*            e_tfk047b = l_tfk047b
*          EXCEPTIONS
*            OTHERS    = 3.
*        IF sy-subrc <> 0.
*          MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
*                  WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
*          PERFORM rollback_work. CONTINUE.
*        ELSE.
*          MOVE l_tfk047b-intfirst TO l_intfirst.
*        ENDIF.
*      ENDIF.
*
**     Process all released dunning proposals.
*      IF NOT p_h_fkk_mad_mahn-xrelea IS INITIAL.
**       Take over AUSDT and write processed dunning header keys into application log
*        MOVE <fkkmako>-ausdt TO para_0300-ausdt.
*        CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
*          EXPORTING
*            i_msgty                  = 'I'
*            i_msgid                  = '>W'
*            i_msgno                  = '030'
*            i_msgv1                  = <fkkmako>-laufd
*            i_msgv2                  = <fkkmako>-laufi
*            i_msgv3                  = <fkkmako>-gpart
*            i_msgv4                  = <fkkmako>-mazae
*            i_probclass_this_message = '1'
*          CHANGING
*            i_desired_probclass      = para_0300-probclass.
*      ENDIF.
*
*      IF l_intfirst = 'X'.
**       NEW possibility: Interest BEFORE charges!
**       Calculating and posting the interest
*        PERFORM init_mass_post.
*        PERFORM exe_func_modules_0370 CHANGING h_error_local.
*        IF NOT l_tfk047b-newdc IS INITIAL OR NOT l_tfk047u-newdc IS INITIAL.
*          LOOP AT i_fkkop INTO wa_fkkop.
**           " New documents are without repetitions -> OPSTA = 001
*            MOVE '001' TO wa_fkkop-opsta.
*            MODIFY i_fkkop FROM wa_fkkop TRANSPORTING opsta.
*          ENDLOOP.
*        ENDIF.
*        PERFORM mass_post CHANGING <fkkmako>-mibel h_error_local.
*        PERFORM exe_func_modules_0380 CHANGING h_error_local.
**       If error occurs ignore further processing, log_output
*        IF h_error_local = 'X'.
*          ADD 1 TO p_error_count.
*          PERFORM rollback_work.
*          CONTINUE.
*        ENDIF.
*        PERFORM interest_doc_memory_set.
*      ENDIF.
*
**     Calculate and post charge 1
*      PERFORM init_mass_post.
*      PERFORM exe_func_modules_0360 CHANGING h_error_local.
*      IF NOT l_tfk047b-newdc IS INITIAL OR NOT l_tfk047u-newdc IS INITIAL.
*        LOOP AT i_fkkop INTO wa_fkkop.
**         " New documents are without repetitions -> OPSTA = 001
*          MOVE '001' TO wa_fkkop-opsta.
*          MODIFY i_fkkop FROM wa_fkkop TRANSPORTING opsta.
*        ENDLOOP.
*      ENDIF.
*      PERFORM mass_post CHANGING <fkkmako>-mg1bl h_error_local.
**     If error occurs ignore further processing, log_output
*      IF h_error_local = 'X'.
*        ADD 1 TO p_error_count.
*        PERFORM rollback_work.
*        CONTINUE.
*      ENDIF.
**     Calculate and post charge 2
*      PERFORM init_mass_post.
*      PERFORM exe_func_modules_0361 CHANGING h_error_local.
*      IF NOT l_tfk047b-newdc IS INITIAL OR NOT l_tfk047u-newdc IS INITIAL.
*        LOOP AT i_fkkop INTO wa_fkkop.
**         " New documents are without repetitions -> OPSTA = 001
*          MOVE '001' TO wa_fkkop-opsta.
*          MODIFY i_fkkop FROM wa_fkkop TRANSPORTING opsta.
*        ENDLOOP.
*      ENDIF.
*      PERFORM mass_post CHANGING <fkkmako>-mg2bl h_error_local.
**     If error occurs ignore further processing, log_output
*      IF h_error_local = 'X'.
*        ADD 1 TO p_error_count.
*        PERFORM rollback_work.
*        CONTINUE.
*      ENDIF.
**     Calculate and post charge 3
*      PERFORM init_mass_post.
*      PERFORM exe_func_modules_0362 CHANGING h_error_local.
*      IF NOT l_tfk047b-newdc IS INITIAL OR NOT l_tfk047u-newdc IS INITIAL.
*        LOOP AT i_fkkop INTO wa_fkkop.
**         " New documents are without repetitions -> OPSTA = 001
*          MOVE '001' TO wa_fkkop-opsta.
*          MODIFY i_fkkop FROM wa_fkkop TRANSPORTING opsta.
*        ENDLOOP.
*      ENDIF.
*      PERFORM mass_post CHANGING <fkkmako>-mg3bl h_error_local.
**     If error occurs ignore further processing, log_output
*      IF h_error_local = 'X'.
*        ADD 1 TO p_error_count.
*        PERFORM rollback_work.
*        CONTINUE.
*      ENDIF.
*      IF l_intfirst = ' '.
**       Old and normal version: calculate and post interest after charge
**       Calculating and posting the interest
*        PERFORM init_mass_post.
*        PERFORM exe_func_modules_0370 CHANGING h_error_local.
*        IF NOT l_tfk047b-newdc IS INITIAL OR NOT l_tfk047u-newdc IS INITIAL.
*          LOOP AT i_fkkop INTO wa_fkkop.
**         " New documents are without repetitions -> OPSTA = 001
*            MOVE '001' TO wa_fkkop-opsta.
*            MODIFY i_fkkop FROM wa_fkkop TRANSPORTING opsta.
*          ENDLOOP.
*        ENDIF.
*        PERFORM mass_post CHANGING <fkkmako>-mibel h_error_local.
*        PERFORM exe_func_modules_0380 CHANGING h_error_local.
**       If error occurs ignore further processing, log_output
*        IF h_error_local = 'X'.
*          ADD 1 TO p_error_count.
*          PERFORM rollback_work.
*          CONTINUE.
*        ENDIF.
*      ELSE.
*        PERFORM interest_doc_memory_get.
*      ENDIF.
*
**     Create dunning lines for new documents
*      IF NOT l_tfk047b-newdc IS INITIAL OR NOT l_tfk047u-newdc IS INITIAL.
*        PERFORM create_dunning_lines_new_doc.
*      ENDIF.
*
**     Dunning acitvities
*      PERFORM exe_func_modules_0350 TABLES   t_fbstab_0351
*                                    CHANGING h_error_local.
*      IF h_error_local = 'X'.
*        ADD 1 TO p_error_count.
*        PERFORM rollback_work.
*        CONTINUE.
*      ENDIF.
*************************************************************************
**-UPDATE
*      PERFORM add_update_buffer.
*      PERFORM update_dfkkop.
*      ADD 1 TO p_success_count.
*      PERFORM mass_update_from_buffer.
** An dieser Stelle muss ein COMMIT durchgeführt werden, um bei einem
** auftretenden Fehler eine Diskrepanz zwischen Buchungen und Einträgen
** in der Spool zu vermeiden.
*      COMMIT WORK.
*
*      IF NOT p_lv_mako_active IS INITIAL AND <fkkmako>-xinfo IS INITIAL.
*        CLEAR: lv_error, lt_message.
*        DELETE u_fkkmaze WHERE NOT xinfo IS INITIAL.  "No info items in BW
*        CALL FUNCTION 'FKK_BWDUN_DELTA_QUEUE_UPDATE'
*          EXPORTING
*            iv_xsimu          = i_basics-status-xsimu
*            iv_xcommit        = 'X'
*            iv_xlast          = ' '
*            it_fkkmako        = u_fkkmako[]
*            it_fkkmaze        = u_fkkmaze[]
*            it_fkkmactivities = u_fkkmactivities[]
*          IMPORTING
*            ev_error          = lv_error
*            et_message        = lt_message.
*
*        IF NOT lv_error IS INITIAL.
*          LOOP AT lt_message INTO lv_message.
*            CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
*              EXPORTING
*                i_msgty                  = 'W'
*                i_msgid                  = lv_message-msgid
*                i_msgno                  = lv_message-msgno
*                i_msgv1                  = lv_message-msgv1
*                i_msgv2                  = lv_message-msgv2
*                i_msgv3                  = lv_message-msgv3
*                i_msgv4                  = lv_message-msgv4
*                i_probclass_this_message = '2'.
*          ENDLOOP.
*        ENDIF.
*      ENDIF.
*
*      PERFORM flush_update_buffer.
*    ENDIF.
*
*    CALL FUNCTION 'FKK_AKTIV2_EMMA_UNREG_BUS_OBJ'
*      EXPORTING
*        i_ma_desired_probclass = para_0300-probclass
*        i_emma_priority        = '4'.
*
**-endloop akt_fkkmako--------------------------------------------------
*  ENDLOOP.
*
*ENDFORM.
