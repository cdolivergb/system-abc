FUNCTION fkk_calllist_crm_9010.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_RFCDEST) TYPE  RFCDEST OPTIONAL
*"     REFERENCE(I_CODU) TYPE  XFELD OPTIONAL
*"  TABLES
*"      RT_DFKKCFDUNTEL STRUCTURE  DFKKCFDUNTEL
*"  EXCEPTIONS
*"      TRANSFER_FAILED
*"      NO_DESTINATION_AVAILABLE
*"----------------------------------------------------------------------
**************************************************************************************
* This sample implementation allows to create CRM call lists for:
* 1. Open Item Dunning
* or
* 2. Inbound Correspondence Dunning
* There are two possible sample implementation, the first one groups call lists by
* agent. The responsible agent is definded by default, as repsonsible clerk in the
* contract account(field PERSR in the table FKKVKP). This behaviour could be changed
* in user event 0350. Please have a look, at the SAP standard sample function module
* FKK_SAMPLE_0350_TEL_ITEM.
* ************************************************************************************
* In order to see the result - Start transaction CRMD_TM_CLDIST in the CRM system.
  CONSTANTS con_number_of_days TYPE i VALUE 100.
  DATA: ld_datum               TYPE sy-datlo,
        lt_time                TYPE sy-timlo,
        lv_return              TYPE bapiret2,
        lv_rfcdest             TYPE rfcdest,
        ls_dfkkcfduntel        TYPE dfkkcfduntel,
        lt_duntel_itemdunning  TYPE TABLE OF dfkkcfduntel,
        lt_duntel_corrdunning  TYPE TABLE OF dfkkcfduntel,
        lv_timestamp_start     TYPE tzonref-tstamps,
        lv_timestamp_finish    TYPE tzonref-tstamps.

  FIELD-SYMBOLS: <duntel> TYPE dfkkcfduntel.

  lv_rfcdest = i_rfcdest.
* try to read rfc destination from crm middleware setup
  IF i_rfcdest IS INITIAL.
    CALL FUNCTION 'FKK_CRM_GENERAL_CRM_DEST_GET'
      IMPORTING
        pv_destination           = lv_rfcdest
      EXCEPTIONS
        no_destination_available = 1
        OTHERS                   = 2.
    IF sy-subrc <> 0.
        MESSAGE e024(fkk_crm) RAISING no_destination_available.
    ENDIF.
  ENDIF.
* sort table on amount
  SORT rt_dfkkcfduntel BY msalm DESCENDING.
  READ TABLE rt_dfkkcfduntel INTO ls_dfkkcfduntel INDEX 1.
* set the global informatios for the call list
* start date is minimum of AUSDT and SY-DATUM:
  ld_datum = sy-datlo.
  IF ( ( ls_dfkkcfduntel-ausdt < ld_datum      ) AND
       ( NOT ls_dfkkcfduntel-ausdt IS INITIAL ) AND
       ( NOT ls_dfkkcfduntel-ausdt = space    ) ) .
    ld_datum = ls_dfkkcfduntel-ausdt.
  ENDIF.
  CLEAR lt_time.     " Time is set to 00:00:00
  CONVERT DATE ld_datum  TIME lt_time INTO
               TIME STAMP lv_timestamp_start TIME ZONE sy-zonlo.
* end date is maximum of con_number_of_days after issue day
* and con_number_of_days after local date
  IF ls_dfkkcfduntel-ausdt < sy-datlo     .
    ld_datum = sy-datlo + con_number_of_days.
  ELSE.
    ld_datum = ls_dfkkcfduntel-ausdt + con_number_of_days.
  ENDIF.
  CONVERT DATE ld_datum  TIME lt_time INTO
               TIME STAMP lv_timestamp_finish TIME ZONE sy-zonlo.
* correspondence or item dunning entries ?
  IF i_codu = 'X'.
*  group calls by dunning/level - Creates a call list separated by dunning run
*  PERFORM create_corrcalllist_by_level TABLES lt_duntel_corrdunning
*                                        USING lv_timestamp_start
*                                              lv_timestamp_finish
*                                              lv_rfcdest
*                                     CHANGING lv_return.
*   group calls by agent - Creates a call list grouped by agent
    PERFORM create_corrcalllist_by_agent TABLES rt_dfkkcfduntel
                                         USING  lv_timestamp_start
                                                lv_timestamp_finish
                                                lv_rfcdest
                                       CHANGING lv_return.
  ELSE.
*  group calls by dunning/level - Creates a call list separated by dunning run
*  PERFORM create_itemcalllist_by_level TABLES lt_duntel_itemdunning
*                                        USING lv_timestamp_start
*                                              lv_timestamp_finish
*                                              lv_rfcdest
*                                     CHANGING lv_return.
*   group calls by agent - Creates a call list grouped by agent
    PERFORM create_itemcalllist_by_agent TABLES rt_dfkkcfduntel
                                         USING  lv_timestamp_start
                                                lv_timestamp_finish
                                                lv_rfcdest
                                       CHANGING lv_return.
  ENDIF.
* simple version: Assume that no error is possible
  IF lv_return IS NOT INITIAL OR sy-subrc <> 0.
    MESSAGE e008(>6) WITH 'ERROR' 'in' 'FKK_CALLLIST_CRM_9010' lv_return-message
                     RAISING transfer_failed.
  ENDIF.
ENDFUNCTION.
*&--------------------------------------------------------------------*
*&      Form  create_itemcalllist_by_level
*&--------------------------------------------------------------------*
*       Creates open item call list separated by dunning level
*
*---------------------------------------------------------------------*
*      -->lt_dfkkcfduntel
*      -->ev_return
*---------------------------------------------------------------------*
FORM create_itemcalllist_by_level  TABLES lt_dfkkcfduntel     STRUCTURE dfkkcfduntel
                                   USING  iv_timestamp_start  TYPE tzonref-tstamps
                                          iv_timestamp_finish TYPE tzonref-tstamps
                                          iv_rfcdest          TYPE rfcdest
                                 CHANGING ev_return           TYPE bapiret2.
  TYPES: BEGIN OF duntype,
            mahnv TYPE mahnv_kk,
            mahns TYPE mahns_kk,
         END OF duntype.
  DATA: ls_duntype    TYPE duntype,
        lt_duntype TYPE HASHED TABLE OF duntype
                                  WITH UNIQUE KEY mahnv mahns.
  DATA:  lv_mahns_text      TYPE  txt50,
         ls_crm_call_entry  TYPE  fkk_crm_call_entry,
         lt_crm_call_entry  TYPE  TABLE OF fkk_crm_call_entry,
         ls_dfkkcfduntel    TYPE  dfkkcfduntel,
         lt_callduntel      TYPE  TABLE OF dfkkcfduntel,
         ls_call_list       TYPE  fkk_crm_call_list,
         lt_msg             TYPE  bapiret2_t,
         lt_error           TYPE  bapiret2_t,
         lv_mahnv_old       TYPE  mahnv_kk,
         lv_mahns_old       TYPE  mahns_kk.
* group entries by dunning level
  FIELD-SYMBOLS: <dfkkcfduntel> TYPE dfkkcfduntel.
  LOOP AT lt_dfkkcfduntel ASSIGNING <dfkkcfduntel>.
    ls_duntype-mahnv = <dfkkcfduntel>-mahnv.
    ls_duntype-mahns = <dfkkcfduntel>-mahns.
    COLLECT ls_duntype INTO lt_duntype.
  ENDLOOP.
* generate call list
  LOOP AT  lt_duntype INTO ls_duntype.
*   get text
    IF lv_mahnv_old <> ls_dfkkcfduntel-mahnv OR lv_mahns_old = ls_dfkkcfduntel-mahns.
      CALL FUNCTION 'FKK_CRM_DUNNING_MVMSTEXT'
        EXPORTING
          iv_mahnv    = ls_duntype-mahnv
          iv_mahns    = ls_duntype-mahns
        IMPORTING
          ev_mahnstxt = lv_mahns_text.
      lv_mahnv_old = ls_dfkkcfduntel-mahnv.
      lv_mahns_old = ls_dfkkcfduntel-mahns.
    ENDIF.
*   setup call list data
    CONCATENATE  sy-sysid
                 <dfkkcfduntel>-laufd     " Run identification date
                 <dfkkcfduntel>-laufi     " Run identification ID
                 lv_mahns_text
                 INTO ls_call_list-name_prefix
                 SEPARATED BY ' '.
    ls_call_list-proc_type = 'ICMC'.
*   schedule type A = calling times, B = delivery times, C = visit times
    ls_call_list-schedule_type = 'A'.
    ls_call_list-create_without = 'X'.
*   start date
    ls_call_list-proc_tst_from = iv_timestamp_start.
*   end date
    ls_call_list-proc_tst_to = iv_timestamp_finish.
*   time zone
    ls_call_list-proc_time_zone = sy-zonlo.
*   activate call list
    ls_call_list-activate_assigned_lists = 'X'.
*   get all calls for this call list
    REFRESH lt_callduntel.
    LOOP AT lt_dfkkcfduntel INTO ls_dfkkcfduntel
                           WHERE mahnv = ls_duntype-mahnv
                             AND mahns = ls_duntype-mahns.
      APPEND  ls_dfkkcfduntel TO  lt_callduntel.
    ENDLOOP.
*   prepare call entries
    PERFORM create_call_entries TABLES lt_callduntel
                                       lt_crm_call_entry.
*   create call list
    CALL FUNCTION 'CRM_FICA_CALLIST_CREATE'
      DESTINATION iv_rfcdest
      EXPORTING
        is_fica_call_list  = ls_call_list
      IMPORTING
        et_msg             = lt_msg
        et_error           = lt_error
      TABLES
        ct_fica_call_entry = lt_crm_call_entry.
*   check for errors
    IF lt_error IS INITIAL.
      CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
        DESTINATION iv_rfcdest
        IMPORTING
          return = ev_return.
*     set state to transfered
      LOOP AT lt_callduntel INTO ls_dfkkcfduntel.
        ls_dfkkcfduntel-state = '04'.
        MODIFY lt_dfkkcfduntel FROM ls_dfkkcfduntel TRANSPORTING state
        WHERE telgpart = ls_dfkkcfduntel-telgpart AND
              laufd = ls_dfkkcfduntel-laufd AND
              laufi = ls_dfkkcfduntel-laufi AND
              gpart = ls_dfkkcfduntel-gpart AND
              vkont = ls_dfkkcfduntel-vkont AND
              mazae = ls_dfkkcfduntel-mazae AND
              akzae = ls_dfkkcfduntel-akzae.
      ENDLOOP.
    ELSE.
      CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'
        DESTINATION iv_rfcdest
        IMPORTING
          return = ev_return.
      IF ev_return IS INITIAL.
*       copy the error first error message
        READ TABLE lt_error INDEX 1 INTO ev_return.
      ENDIF.
    ENDIF.
  ENDLOOP.
ENDFORM.                    " create_calllist_by_level
*&--------------------------------------------------------------------*
*&      Form  create_itemcalllist_by_agent
*&--------------------------------------------------------------------*
*       Creates open item call list separated by agent
*
*---------------------------------------------------------------------*
*      -->lt_dfkkcfduntel
*      -->ev_return
*---------------------------------------------------------------------*
FORM create_itemcalllist_by_agent  TABLES lt_dfkkcfduntel     STRUCTURE dfkkcfduntel
                                    USING iv_timestamp_start  TYPE tzonref-tstamps
                                          iv_timestamp_finish TYPE tzonref-tstamps
                                          iv_rfcdest          TYPE rfcdest
                                 CHANGING ev_return           TYPE bapiret2.
  TYPES: BEGIN OF agent,
            agent TYPE bu_partner,
         END OF agent.

  DATA: ls_agent    TYPE agent,
        lt_agent TYPE HASHED TABLE OF agent
        WITH UNIQUE KEY agent.
  DATA:  lv_mahns_text      TYPE  txt50,
         ls_crm_call_entry  TYPE  fkk_crm_call_entry,
         lt_crm_call_entry  TYPE  TABLE OF fkk_crm_call_entry,
         ls_dfkkcfduntel    TYPE  dfkkcfduntel,
         lt_callduntel      TYPE  TABLE OF dfkkcfduntel,
         ls_call_list       TYPE  fkk_crm_call_list,
         lt_msg             TYPE  bapiret2_t,
         lt_error           TYPE  bapiret2_t,
         lv_mahnv_old       TYPE  mahnv_kk,
         lv_mahns_old       TYPE  mahns_kk.
* group entries by dunning level
  FIELD-SYMBOLS: <dfkkcfduntel> TYPE dfkkcfduntel.
  LOOP AT lt_dfkkcfduntel ASSIGNING <dfkkcfduntel>.
    ls_agent-agent = <dfkkcfduntel>-persr.
    COLLECT ls_agent INTO lt_agent.
  ENDLOOP.
* generate call list
  LOOP AT  lt_agent INTO ls_agent.
*   call list name
    CONCATENATE  'Treatment'
                 ls_agent-agent
                 <dfkkcfduntel>-laufd     " Run identification date
                 <dfkkcfduntel>-laufi     " Run identification ID
                 INTO ls_call_list-name_prefix
                 SEPARATED BY ' '.
    ls_call_list-proc_type = 'PCAL'.
*   schedule type A = calling times, B = delivery times, C = visit times
    ls_call_list-schedule_type = 'A'.
    ls_call_list-create_without = 'X'.
*   set agent
    ls_call_list-agent_id = ls_agent-agent.
*   Group by agent is important to activate call list automaticaly
    ls_call_list-grp_by_agent = 'X'.
*   start date
    ls_call_list-proc_tst_from = iv_timestamp_start.
*   end date
    ls_call_list-proc_tst_to = iv_timestamp_finish.
*   time zone
    ls_call_list-proc_time_zone = sy-zonlo.
*   activate call list
    ls_call_list-activate_assigned_lists = 'X'.
*   get all calls for this call list
    REFRESH lt_callduntel.
    REFRESH lt_crm_call_entry.
    LOOP AT lt_dfkkcfduntel INTO ls_dfkkcfduntel
                           WHERE persr = ls_agent-agent.
      APPEND  ls_dfkkcfduntel TO  lt_callduntel.
    ENDLOOP.
*   prepare call entries
    PERFORM create_call_entries TABLES lt_callduntel
                                       lt_crm_call_entry.
*   create call list
    CALL FUNCTION 'CRM_FICA_CALLIST_CREATE'
      DESTINATION iv_rfcdest
      EXPORTING
        is_fica_call_list     = ls_call_list
      IMPORTING
        et_msg                = lt_msg
        et_error              = lt_error
      TABLES
        ct_fica_call_entry    = lt_crm_call_entry
      EXCEPTIONS
        system_failure        = 1
        communication_failure = 2
        error_message         = 3.
*   error handling
    IF sy-subrc <> 0.
      CALL FUNCTION 'BALW_BAPIRETURN_GET2'
        EXPORTING
          type   = sy-msgty
          cl     = sy-msgid
          number = sy-msgno
          par1   = sy-msgv1
          par2   = sy-msgv2
          par3   = sy-msgv3
          par4   = sy-msgv4
        IMPORTING
          return = ev_return.
      RETURN.
    ELSE.
*   check for errors
      IF lt_error IS INITIAL.
        CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
          DESTINATION iv_rfcdest
          IMPORTING
            return = ev_return.
*     set state to transfered
        LOOP AT lt_callduntel INTO ls_dfkkcfduntel.
          ls_dfkkcfduntel-state = '04'.
          MODIFY lt_dfkkcfduntel FROM ls_dfkkcfduntel TRANSPORTING state
          WHERE telgpart = ls_dfkkcfduntel-telgpart AND
                laufd = ls_dfkkcfduntel-laufd AND
                laufi = ls_dfkkcfduntel-laufi AND
                gpart = ls_dfkkcfduntel-gpart AND
                vkont = ls_dfkkcfduntel-vkont AND
                mazae = ls_dfkkcfduntel-mazae AND
                akzae = ls_dfkkcfduntel-akzae.
        ENDLOOP.
      ELSE.
        CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'
          DESTINATION iv_rfcdest
          IMPORTING
            return = ev_return.
        IF ev_return IS INITIAL.
*       copy the error first error message
          READ TABLE lt_error INDEX 1 INTO ev_return.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDLOOP.
ENDFORM.                    " create_calllist_by_level
*&--------------------------------------------------------------------*
*&      Form  create_corrcalllist_by_level
*&--------------------------------------------------------------------*
*       Creates the call list entries
*---------------------------------------------------------------------*
*      -->it_callduntel
*      -->it_crm_call_entry
*      -->iv_mahns_text
*---------------------------------------------------------------------*
FORM create_corrcalllist_by_level  TABLES  it_callduntel      STRUCTURE dfkkcfduntel
                                            it_crm_call_entry STRUCTURE fkk_crm_call_entry.
  TYPES: BEGIN OF corrdunkey,
            laufd TYPE laufd_kk,
            laufi TYPE laufi_kk,
            cokey TYPE cokey_kk,
         END OF corrdunkey.
  DATA:  lv_mahns_text      TYPE  txt50,
         lv_mahns_old       TYPE  mahns_kk,
         lv_mahnv_old       TYPE  mahnv_kk,
         lv_msalm_string    TYPE  string,
         lv_text25          TYPE  char25,
         lv_corrdunkey      TYPE  corrdunkey,
         ls_crm_call_entry  TYPE  fkk_crm_call_entry.
  FIELD-SYMBOLS: <callduntel> TYPE dfkkcfduntel.
  LOOP AT it_callduntel ASSIGNING <callduntel>.
*   should a contact person be called instead of the customer?
    IF <callduntel>-gpart <> <callduntel>-telgpart AND <callduntel>-telgpart IS NOT INITIAL.
      ls_crm_call_entry-cpartner_id = <callduntel>-telgpart.
    ENDIF.
*   set buag id
    ls_crm_call_entry-buag_id = <callduntel>-vkont.
*   set description
    MOVE <callduntel>-msalm  TO lv_msalm_string.
    IF lv_mahnv_old <> <callduntel>-mahnv OR lv_mahns_old = <callduntel>-mahns.
      CALL FUNCTION 'FKK_CRM_DUNNING_MVMSTEXT'
        EXPORTING
          iv_mahnv    = <callduntel>-mahnv
          iv_mahns    = <callduntel>-mahns
        IMPORTING
          ev_mahnstxt = lv_mahns_text.
      lv_mahnv_old = <callduntel>-mahnv.
      lv_mahns_old = <callduntel>-mahns.
    ENDIF.
    MOVE lv_mahns_text TO lv_text25.
    CONCATENATE lv_text25 lv_msalm_string
              <callduntel>-waers INTO ls_crm_call_entry-description
              SEPARATED  BY space.
*   create link to dunning note
    lv_corrdunkey-laufd = <callduntel>-laufd.
    lv_corrdunkey-laufi = <callduntel>-laufi.
    lv_corrdunkey-cokey = <callduntel>-cokey.
    ls_crm_call_entry-ref_objkey  = lv_corrdunkey.
    ls_crm_call_entry-ref_objtype = 'CA_CODUNN'.
*   check if LOGICAL_SYSTEM is the local system
    CALL FUNCTION 'OWN_LOGICAL_SYSTEM_GET'
      IMPORTING
        own_logical_system             = ls_crm_call_entry-ref_logsys
      EXCEPTIONS
        own_logical_system_not_defined = 1
        OTHERS                         = 2.
    IF sy-subrc <> 0.
      CLEAR ls_crm_call_entry-ref_logsys.
    ENDIF.
    APPEND ls_crm_call_entry TO it_crm_call_entry.
  ENDLOOP.
ENDFORM.                    " create_corrcalllist_by_level
*&--------------------------------------------------------------------*
*&      Form  create_corrcalllist_by_agent
*&--------------------------------------------------------------------*
*       Creates inbound correspondence dunning call list separated by agent
*
*---------------------------------------------------------------------*
*      -->lt_dfkkcfduntel
*      -->ev_return
*---------------------------------------------------------------------*
FORM create_corrcalllist_by_agent  TABLES lt_dfkkcfduntel     STRUCTURE dfkkcfduntel
                                    USING iv_timestamp_start  TYPE tzonref-tstamps
                                          iv_timestamp_finish TYPE tzonref-tstamps
                                          iv_rfcdest          TYPE rfcdest
                                 CHANGING ev_return           TYPE bapiret2.
  TYPES: BEGIN OF agent,
            agent TYPE bu_partner,
         END OF agent.

  DATA: ls_agent    TYPE agent,
        lt_agent TYPE HASHED TABLE OF agent
        WITH UNIQUE KEY agent.
  DATA:  lv_mahns_text      TYPE  txt50,
         ls_crm_call_entry  TYPE  fkk_crm_call_entry,
         lt_crm_call_entry  TYPE  TABLE OF fkk_crm_call_entry,
         ls_dfkkcfduntel    TYPE  dfkkcfduntel,
         lt_callduntel      TYPE  TABLE OF dfkkcfduntel,
         ls_call_list       TYPE  fkk_crm_call_list,
         lt_msg             TYPE  bapiret2_t,
         lt_error           TYPE  bapiret2_t,
         lv_mahnv_old       TYPE  mahnv_kk,
         lv_mahns_old       TYPE  mahns_kk.
* group entries by dunning level
  FIELD-SYMBOLS: <dfkkcfduntel> TYPE dfkkcfduntel.
  LOOP AT lt_dfkkcfduntel ASSIGNING <dfkkcfduntel>.
    ls_agent-agent = <dfkkcfduntel>-persr.
    COLLECT ls_agent INTO lt_agent.
  ENDLOOP.
* generate call list
  LOOP AT  lt_agent INTO ls_agent.
*   call list name
    CONCATENATE  'Treatment'
                 ls_agent-agent
                 <dfkkcfduntel>-laufd     " Run identification date
                 <dfkkcfduntel>-laufi     " Run identification ID
                 INTO ls_call_list-name_prefix
                 SEPARATED BY ' '.
    ls_call_list-proc_type = 'PCAL'.
*   schedule type A = calling times, B = delivery times, C = visit times
    ls_call_list-schedule_type = 'A'.
    ls_call_list-create_without = 'X'.
*   set agent
    ls_call_list-agent_id = ls_agent-agent.
*   Group by agent is important to activate call list automaticaly
    ls_call_list-grp_by_agent = 'X'.
*   start date
    ls_call_list-proc_tst_from = iv_timestamp_start.
*   end date
    ls_call_list-proc_tst_to = iv_timestamp_finish.
*   time zone
    ls_call_list-proc_time_zone = sy-zonlo.
*   activate call list
    ls_call_list-activate_assigned_lists = 'X'.
*   get all calls for this call list
    REFRESH lt_callduntel.
    REFRESH lt_crm_call_entry.
    LOOP AT lt_dfkkcfduntel INTO ls_dfkkcfduntel
                           WHERE persr = ls_agent-agent.
      APPEND  ls_dfkkcfduntel TO  lt_callduntel.
    ENDLOOP.
*   prepare call entries
    PERFORM create_call_entries TABLES lt_callduntel
                                       lt_crm_call_entry.
    ls_call_list-default_org = '50002409'.
*   create call list
    CALL FUNCTION 'CRM_FICA_CALLIST_CREATE'
      DESTINATION iv_rfcdest
      EXPORTING
        is_fica_call_list     = ls_call_list
      IMPORTING
        et_msg                = lt_msg
        et_error              = lt_error
      TABLES
        ct_fica_call_entry    = lt_crm_call_entry
      EXCEPTIONS
        system_failure        = 1
        communication_failure = 2
        error_message         = 3.
*   error handling
    IF sy-subrc <> 0.
      CALL FUNCTION 'BALW_BAPIRETURN_GET2'
        EXPORTING
          type   = sy-msgty
          cl     = sy-msgid
          number = sy-msgno
          par1   = sy-msgv1
          par2   = sy-msgv2
          par3   = sy-msgv3
          par4   = sy-msgv4
        IMPORTING
          return = ev_return.
      RETURN.
    ELSE.
*   check for errors
      IF lt_error IS INITIAL.
        CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
          DESTINATION iv_rfcdest
          IMPORTING
            return = ev_return.
*     set state to transfered
        LOOP AT lt_callduntel INTO ls_dfkkcfduntel.
          ls_dfkkcfduntel-state = '04'.
          MODIFY lt_dfkkcfduntel FROM ls_dfkkcfduntel TRANSPORTING state
          WHERE telgpart = ls_dfkkcfduntel-telgpart AND
                laufd = ls_dfkkcfduntel-laufd AND
                laufi = ls_dfkkcfduntel-laufi AND
                gpart = ls_dfkkcfduntel-gpart AND
                vkont = ls_dfkkcfduntel-vkont AND
                mazae = ls_dfkkcfduntel-mazae AND
                akzae = ls_dfkkcfduntel-akzae.
        ENDLOOP.
      ELSE.
        CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'
          DESTINATION iv_rfcdest
          IMPORTING
            return = ev_return.
        IF ev_return IS INITIAL.
*       copy the error first error message
          READ TABLE lt_error INDEX 1 INTO ev_return.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDLOOP.
ENDFORM.                    " create_corrlist_by_level
*&--------------------------------------------------------------------*
*&      Form  create_call_entries
*&--------------------------------------------------------------------*
*       Creates the call list entries
*---------------------------------------------------------------------*
*      -->it_callduntel
*      -->it_crm_call_entry
*      -->iv_mahns_text
*---------------------------------------------------------------------*
FORM create_call_entries  TABLES  it_callduntel STRUCTURE dfkkcfduntel
                                  it_crm_call_entry STRUCTURE fkk_crm_call_entry.
  TYPES: BEGIN OF vtref_key_mapper,
    vtref TYPE vtref_kk,
    applk TYPE applk_kk,
  END OF vtref_key_mapper.

  TYPES: BEGIN OF dunkey,
            laufd TYPE laufd_kk,
            laufi TYPE laufi_kk,
            gpart TYPE gpart_kk,
            vkont TYPE vkont_kk,
            mazae TYPE mazae_kk,
         END OF dunkey.
  TYPES: BEGIN OF corrdunkey,
            laufd TYPE laufd_kk,
            laufi TYPE laufi_kk,
            cokey TYPE cokey_kk,
         END OF corrdunkey.
  DATA:  lv_mahns_text      TYPE  txt50,
         lv_mahns_old       TYPE  mahns_kk,
         lv_mahnv_old       TYPE  mahnv_kk,
         lv_msalm_string    TYPE  string,
         lv_text25          TYPE  char25,
         ls_vtrefkey        TYPE  vtref_key_mapper,
         ls_dunkey          TYPE  dunkey,
         ls_corrdunkey      TYPE  corrdunkey,
         ls_crm_call_entry  TYPE  fkk_crm_call_entry.
  FIELD-SYMBOLS: <callduntel> TYPE dfkkcfduntel.
  LOOP AT it_callduntel ASSIGNING <callduntel>.
*   should a contact person be called instead of the customer?
    IF <callduntel>-gpart <> <callduntel>-telgpart AND <callduntel>-telgpart IS NOT INITIAL.
      ls_crm_call_entry-cpartner_id = <callduntel>-telgpart.
    ENDIF.
*   set bupa id
    ls_crm_call_entry-partner_id = <callduntel>-gpart.
*   set buag id
    ls_crm_call_entry-buag_id = <callduntel>-vkont.
*   set description
    MOVE <callduntel>-msalm  TO lv_msalm_string.
    IF lv_mahnv_old <> <callduntel>-mahnv OR lv_mahns_old = <callduntel>-mahns.
      CALL FUNCTION 'FKK_CRM_DUNNING_MVMSTEXT'
        EXPORTING
          iv_mahnv    = <callduntel>-mahnv
          iv_mahns    = <callduntel>-mahns
        IMPORTING
          ev_mahnstxt = lv_mahns_text.
      lv_mahnv_old = <callduntel>-mahnv.
      lv_mahns_old = <callduntel>-mahns.
    ENDIF.
    MOVE lv_mahns_text TO lv_text25.
    CONCATENATE lv_text25 lv_msalm_string
              <callduntel>-waers INTO ls_crm_call_entry-description
              SEPARATED  BY space.
*   ls_crm_call_entry-REASON_CODE_GROUP
*   ls_crm_call_entry-REASON_CODE
*   create link to item dunning object
    IF <callduntel>-cotyp IS INITIAL.
      ls_dunkey-laufd = <callduntel>-laufd.
      ls_dunkey-laufi = <callduntel>-laufi.
      ls_dunkey-gpart = <callduntel>-gpart.
      ls_dunkey-vkont = <callduntel>-vkont.
      ls_dunkey-mazae = <callduntel>-mazae.
      ls_crm_call_entry-ref_objkey = ls_dunkey.
      ls_crm_call_entry-ref_objtype = 'CA_DUNNING'.
    ELSE.
*     create link to correspondence dunning object
      ls_corrdunkey-laufd = <callduntel>-laufd.
      ls_corrdunkey-laufi = <callduntel>-laufi.
      ls_corrdunkey-cokey = <callduntel>-cokey.
      ls_crm_call_entry-ref_objkey  = ls_corrdunkey.
      ls_crm_call_entry-ref_objtype = 'CA_CODUNN'.
*     contract active
      IF <callduntel>-vtref IS NOT INITIAL.
        ls_vtrefkey-vtref = <callduntel>-vtref.
*       get application key
        CALL FUNCTION 'FKK_GET_APPLICATION'
          IMPORTING
            e_applk          = ls_vtrefkey-applk
          EXCEPTIONS
            no_appl_selected = 1
            OTHERS           = 2.
        ls_crm_call_entry-vtref_objkey  = ls_vtrefkey.
        ls_crm_call_entry-vtref_objtype = 'VTREF'.
      ENDIF.
    ENDIF.
*   check if LOGICAL_SYSTEM is the local system
    CALL FUNCTION 'OWN_LOGICAL_SYSTEM_GET'
      IMPORTING
        own_logical_system             = ls_crm_call_entry-ref_logsys
      EXCEPTIONS
        own_logical_system_not_defined = 1
        OTHERS                         = 2.
    IF sy-subrc <> 0.
      CLEAR ls_crm_call_entry-ref_logsys.
    ENDIF.
    APPEND ls_crm_call_entry TO it_crm_call_entry.
  ENDLOOP.
ENDFORM.                    " create_call_entries
