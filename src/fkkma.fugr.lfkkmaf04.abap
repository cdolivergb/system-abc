*----------------------------------------------------------------------*
***INCLUDE LFKKMAF04.
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Form FINAL_LAP
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*      -->P_H_RUNKEY  text
*      -->P_I_BASICS  text
*&---------------------------------------------------------------------*
FORM final_lap USING p_h_runkey TYPE fkk_mad_runkey
                     p_i_basics TYPE fkk_mad_basics.
* local data
  DATA:
    lv_final_lap    TYPE xfeld,
    lv_running_jobs TYPE intnr_kk,
    lv_progn        TYPE prognam_kk,
    lv_progid       TYPE progid_kk,
    lv_msgno        TYPE symsgno.
  STATICS:
      s_total_intv   TYPE intnr_kk.

* local data for calling FKK_SAMPLE_1712 again
  DATA:
    lv_low         TYPE intlo_kk,                             "Note 2378213
    lv_high        TYPE inthi_kk,                             "Note 2378213
    lt_counter     TYPE TABLE OF fkk_mass_act_count,
    ls_counter_fin TYPE fkk_mass_act_count,
    lv_test_num    TYPE i,
    lv_succ_num    TYPE i,
    lv_err_num     TYPE i.

  DATA: wa_counter LIKE LINE OF lt_counter.

* determine number of still open intervals (not finished, not fetched by any job)
  IF s_total_intv IS INITIAL.
    lv_progn  = 'RFKK_MASS_ACT_DISPATCHER'.
    lv_progid = p_h_runkey.
    CALL FUNCTION 'FKK_DI_INTERVAL_FINISHED'
      EXPORTING
        i_progn  = lv_progn
        i_progid = lv_progid
      IMPORTING
        e_total  = s_total_intv.
  ENDIF.

*  CHECK H_JOBS                   GT 1             "and if we have concurrent jobs
*    AND P_I_BASICS-STATUS-XSIMU  EQ SPACE         "and if we are not in Simulation
  CHECK h_intnr                  EQ s_total_intv. "and we are in last interval

* --- note 2384638 ---
  IF gt_rfdt_counter IS INITIAL.
*   initialize global counter for last interval
    wa_counter-countid = '1'.
    wa_counter-value = lv_test_num.
    COLLECT wa_counter INTO lt_counter.
    gt_rfdt_counter[]   = lt_counter[].
  ENDIF.

* ...set global counters as of now ( = the result of this interval, before starting final lap!)
  CALL FUNCTION 'FKK_FINLAP_EXPORT_COUNTER'
    EXPORTING
      i_basics      = p_i_basics
      i_runkey      = p_h_runkey
      i_jobno       = h_jobno
      i_jobno_long  = h_jobno_long
      it_counter    = gt_rfdt_counter
      i_test_num    = gv_rfdt_test_num
      i_success_num = gv_rfdt_success_num
      i_error_num   = gv_rfdt_error_num.

* wait for "me being the last running job", test it every 10 seconds ...
  DO.
    CALL FUNCTION 'FKK_AKTIV2_RUN_STILL_RUNNING'
      EXPORTING
        i_aktyp        = p_i_basics-runkey-aktyp
        i_laufd        = p_i_basics-runkey-laufd
        i_laufi        = p_i_basics-runkey-laufi
      IMPORTING
        e_running_jobs = lv_running_jobs
      EXCEPTIONS
        no             = 1.          " Note 2046019
* no error message
    IF lv_running_jobs < 2.
      lv_final_lap = 'X'.
      EXIT.
    ENDIF.
    WAIT UP TO 10 SECONDS.
  ENDDO.
*
* Answer "final lap" => start final lap NOW
  CHECK lv_final_lap NE space.
  gv_final_lap = 'X'.

  CALL FUNCTION 'FKK_FINLAP_IMPORT'
    EXPORTING
      iv_jobs  = h_jobs
      i_runkey = p_h_runkey
      i_basics = p_i_basics
    IMPORTING
      et_gpart = gt_finlap_gp
      et_vkont = gt_finlap_vk.

  CHECK lines( gt_finlap_gp ) > 0
     OR lines( gt_finlap_vk ) > 0.

* ...message about FINAL LAP Starting
* ...append E-message in application log
  CASE h_object.
    WHEN 'GPART'. lv_msgno = '337'.
    WHEN 'VKONT'. lv_msgno = '338'.
  ENDCASE.
  CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
    EXPORTING
      i_msgty                  = 'S'
      i_msgid                  = '>2'
      i_msgno                  = lv_msgno
      i_msgv1                  = space
      i_msgv2                  = space
      i_msgv3                  = space
      i_msgv4                  = space
      i_probclass_this_message = '1'.          "or '2' ?
  SET EXTENDED CHECK OFF.
  IF 1 = 2.
    MESSAGE s337(>2).
    MESSAGE s338(>2).
  ENDIF.
  SET EXTENDED CHECK ON.

* call FKK_SAMPLE_1712 from FKK_SAMPLE_1712 itself (only once of course, only in final lap, not iterative)
* ...call internval function for the enqueued GPARTs
  lv_low  = 'FINAL'.
  lv_high = 'LAP'.
* clear: counter, test_num, succ_num ???
  CALL FUNCTION 'FKK_SAMPLE_1712'
    EXPORTING
      i_low         = lv_low
      i_high        = lv_high
      i_basics      = p_i_basics
    TABLES
      t_counter     = lt_counter
    CHANGING
      c_test_num    = lv_test_num
      c_success_num = lv_succ_num
      c_error_num   = lv_err_num
*     C_ITVL_REST   =
    EXCEPTIONS
      error_message = 1
      OTHERS        = 2.
  IF sy-subrc <> 0.
* Implement suitable error handling here
  ENDIF.

* ...merge result
* ...first, import result from RFDT (may have be changed by call of interval module)
  CALL FUNCTION 'FKK_FINLAP_IMPORT_COUNTER'
    EXPORTING
      i_jobno       = h_jobno
      i_jobno_long  = h_jobno_long
      i_runkey      = p_h_runkey
      i_basics      = p_i_basics
    IMPORTING
      et_counter    = gt_rfdt_counter
      e_test_num    = gv_rfdt_test_num
      e_success_num = gv_rfdt_success_num
      e_error_num   = gv_rfdt_error_num.

* increase success and decrease error
  ADD lv_test_num TO gv_rfdt_test_num.
  ADD lv_succ_num TO gv_rfdt_success_num.

* introducing new counters explicitly for final lap
  LOOP AT lt_counter INTO ls_counter_fin.
    ls_counter_fin-countid = ls_counter_fin-countid + 50.   "COUNTID =02 => in FINAL LAP it is 02+50 = 52!
*    APPEND LS_COUNTER_FIN TO GT_RFDT_COUNTER.
    COLLECT ls_counter_fin INTO gt_rfdt_counter.
  ENDLOOP.

ENDFORM.
