FUNCTION fkk_sample_0350_lock_vkont.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_TFK047L) LIKE  TFK047L STRUCTURE  TFK047L
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"      T_FKKMAKT STRUCTURE  FKKMAKT
*"      T_FKKOP STRUCTURE  FKKOP
*"      T_FKKOPK STRUCTURE  FKKOPK
*"      T_FIMSG STRUCTURE  FIMSG
*"  CHANGING
*"     VALUE(C_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     VALUE(C_FKKKO) LIKE  FKKKO STRUCTURE  FKKKO
*"----------------------------------------------------------------------

  DATA l_tfk047s TYPE tfk047s.
  DATA: l_loobj  TYPE dfkklocks-loobj1.
  data: l_fkklock type dfkklocks.
  STATICS: stat_lockr  TYPE tfk047s-mansp.
  CONSTANTS: con_final_day TYPE datum VALUE '99991231'.

* A lock can only be set if the dunning notice refers to one account:
  CHECK NOT c_fkkmako-vkont IS INITIAL.

* Determine a lock reason
  IF stat_lockr IS INITIAL.
    SELECT SINGLE * FROM tfk047s INTO l_tfk047s WHERE xmahn = space.
    IF sy-subrc <> 0.
      MESSAGE e355(>3).
    ELSE.
*     Try to get lock reason M
      SELECT SINGLE * FROM tfk047s INTO l_tfk047s WHERE mansp = 'M'
                                                   AND xmahn = space.
      IF sy-subrc = 4.
*       If not available take any lock reason without restriction
        SELECT SINGLE * FROM tfk047s INTO l_tfk047s WHERE xmahn = space.
      ENDIF.
      stat_lockr = l_tfk047s-mansp.
    ENDIF.
  ENDIF.

* Build the key for the lock object
  l_loobj = c_fkkmako-vkont.
  l_loobj+12 = c_fkkmako-gpart.
* Build complete key of DFKKLOCKS entry
  l_fkklock-client = sy-mandt.
  l_fkklock-loobj1 = l_loobj.
  l_fkklock-lotyp = gc_lotyp_partner_account.
  l_fkklock-proid = gc_proid_dunning.
  l_fkklock-lockr = stat_lockr.
  l_fkklock-fdate = c_fkkmako-ausdt.
  l_fkklock-tdate = con_final_day.
  l_fkklock-gpart = c_fkkmako-gpart.
  l_fkklock-vkont = c_fkkmako-vkont.

  DATA l_update TYPE xfeld.
  CALL FUNCTION 'FKK_DUNNING_PARAMETER_GET'
       IMPORTING
            e_update = l_update.
  IF l_update = 'X'.
    CALL FUNCTION 'FKK_S_LOCK_CREATE'
         EXPORTING
              i_loobj1              = l_fkklock-loobj1
              i_gpart               = l_fkklock-gpart
              i_vkont               = l_fkklock-vkont
              i_proid               = l_fkklock-proid
              i_lotyp               = l_fkklock-lotyp
              i_lockr               = l_fkklock-lockr
              i_fdate               = l_fkklock-fdate
              i_tdate               = l_fkklock-tdate
         EXCEPTIONS
              already_exist         = 1
              imp_data_not_complete = 2
              no_authority          = 3
              enqueue_lock          = 4
              wrong_data            = 5
              OTHERS                = 6.
    IF sy-subrc = 1.
*     Lock exists already. This is okay.
      PERFORM message_append USING '>3' 'I' '372' '4'
              l_fkklock-vkont l_fkklock-lockr space space '5'
              CHANGING t_fimsg.
      APPEND t_fimsg.
      IF 0 = 1.
        MESSAGE i372(>3) WITH l_fkklock-vkont l_fkklock-lockr.
      ENDIF.
    ELSEIF sy-subrc > 0.
*     Hard error message
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ELSE.
*     This case is SY-SUBRC = 0.
*     Success message for protocol.
      PERFORM message_append USING '>3' 'S' '373' '4'
              l_fkklock-vkont l_fkklock-lockr space space '5'
              CHANGING t_fimsg.
      APPEND t_fimsg.
      IF 0 = 1. MESSAGE s373(>3) WITH c_fkkmako-vkont stat_lockr. ENDIF.
      perform create_activity_entry tables t_fkkmakt
                                    using c_fkkmako
                                          l_fkklock.
    ENDIF.
  ELSE.
*   Simulation run.
*   There is no simulation mode for FKK_S_LOCK_CREATE.
*   We assume that the lock creation will be successful.
*   Other (mainly technical) problems will be seen only in the real run.
*   It would also be possible to look at table DFKKLOCKS directy
*   in order to determine whether the respective lock already exists:
*   I mean some coding like
*   SELECT SINGLE * FROM dfkklocks INTO l_dfkklocks WHERE ...
*   If sy-subrc is zero => Message I372(>3)
*   Else put message S373(>3)

*   Here we restrict ouselves to the success message for the protocol.
    PERFORM message_append USING '>3' 'S' '373' '4'
            c_fkkmako-vkont stat_lockr space space '5'
            CHANGING t_fimsg.
    APPEND t_fimsg.
    IF 0 = 1. MESSAGE s373(>3) WITH c_fkkmako-vkont stat_lockr. ENDIF.
*   Do not create an activity entry.
  ENDIF.

ENDFUNCTION.


*&---------------------------------------------------------------------*
*&      Form  CREATE_ACTIVITY_ENTRY
*&---------------------------------------------------------------------*
*       Create entry in activity table so that the creation of the lock
*       can be seen in the dunning history:
*----------------------------------------------------------------------*
form create_activity_entry tables pt_fkkmakt structure fkkmakt
                                 using p_fkkmako type fkkmako
                                       p_fkklock type dfkklocks.

  DATA l_max_akzae TYPE akzae_kk.
  DATA: l_vkont_string TYPE string.

* 1. Find out highest activity counter so far
  SORT pt_fkkmakt BY akzae DESCENDING. " other key flds sould be unique
  READ TABLE pt_fkkmakt INDEX 1.
  l_max_akzae = pt_fkkmakt-akzae.
* 2. Build text for new entry
  CLEAR pt_fkkmakt.
  MOVE-CORRESPONDING p_fkkmako TO pt_fkkmakt.
  pt_fkkmakt-akzae = l_max_akzae + 1.
  pt_fkkmakt-atext = text-200.
  l_vkont_string = p_fkkmako-vkont.
  REPLACE '&1' WITH l_vkont_string  INTO pt_fkkmakt-atext.
  REPLACE '&2' WITH p_fkklock-lockr INTO pt_fkkmakt-atext.
* 3. Build table key for new entry (for dunning reversal!)
  pt_fkkmakt-tabname = con_lockstable.
  pt_fkkmakt-tabkey  = p_fkklock.
* 4. Add new entry
  APPEND pt_fkkmakt.

endform.
