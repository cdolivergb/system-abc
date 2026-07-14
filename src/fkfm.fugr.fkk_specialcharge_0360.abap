FUNCTION fkk_specialcharge_0360.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_ONLY_CALC) TYPE  XFELD DEFAULT SPACE
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"      T_FKKMAKT STRUCTURE  FKKMAKT
*"      T_FKKOP STRUCTURE  FKKOP
*"      T_FKKOPK STRUCTURE  FKKOPK
*"      T_FIMSG STRUCTURE  FIMSG
*"      T_FKKOPL STRUCTURE  FKKOPL OPTIONAL
*"  CHANGING
*"     REFERENCE(C_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     REFERENCE(C_FKKKO) LIKE  FKKKO STRUCTURE  FKKKO
*"----------------------------------------------------------------------

* Here only two relevant currencies
  CONSTANTS: old_german_curr TYPE fkkmako-waers VALUE 'DEM',
             new_german_curr TYPE fkkmako-waers VALUE 'EUR'.
* Hard coded maximum dunning charge values for these currencies
  CONSTANTS: max_charge_old TYPE fkkmako-mge1m VALUE 100, " DEM
             max_charge_new TYPE fkkmako-mge1m VALUE 50.  " EUR

  DATA l_max_charge LIKE max_charge_old.
  DATA: l_tfk047b    TYPE tfk047b,
        l_tfk047u    TYPE tfk047u,
        l_intfirst   TYPE intfirst_kk.

* The dunning proposal run does not calculate interest.
* Therefore we also should not calculate interest-dependent charges
* in the proposal run:
  CHECK i_only_calc = space.

* First call the standard function module for the first
* charge (of up to three charges in charge schedule)
  CALL FUNCTION 'FKK_SAMPLE_0360'
    EXPORTING
      i_only_calc = i_only_calc
    TABLES
      t_fkkmaze   = t_fkkmaze
      t_fkkmakt   = t_fkkmakt
      t_fkkop     = t_fkkop
      t_fkkopk    = t_fkkopk
      t_fimsg     = t_fimsg
      t_fkkopl    = t_fkkopl
    CHANGING
      c_fkkmako   = c_fkkmako
      c_fkkko     = c_fkkko.

* determine the dunning level customizing
  IF c_fkkmako-step IS INITIAL.
    CALL FUNCTION 'FKK_GET_TFK047'
      EXPORTING
        i_mahnv   = c_fkkmako-mahnv
        i_mahns   = c_fkkmako-mahns
      IMPORTING
        e_tfk047b = l_tfk047b
      EXCEPTIONS
        OTHERS    = 1.
    IF sy-subrc <> 0.
*   Should not happen. Dunning procedure and level customizing
*   was also read in FKK_SAMPLE_0360.
      EXIT.
    ELSE.
      MOVE l_tfk047b-intfirst TO l_intfirst.
    ENDIF.
  ELSE.
    CALL FUNCTION 'FKK_GET_TFK047U'
      EXPORTING
        i_step          = c_fkkmako-step
      IMPORTING
        e_tfk047u       = l_tfk047u
      EXCEPTIONS
        not_found       = 1
        parameter_error = 2
        OTHERS          = 3.
    IF sy-subrc <> 0.
      EXIT.
    ELSE.
      MOVE l_tfk047u-intfirst TO l_intfirst.
    ENDIF.
  ENDIF.

* Check if interest has been calculated:
* (This only makes sense if the interest calculation event
* 0370 has already been called. This is the case if the flag
* "interest before charge" on the dunning level is set.)
  CHECK l_intfirst = 'X'.
  IF c_fkkmako-mintm <> 0.
*   Differentiate currencies
    CASE c_fkkmako-waers.
      WHEN old_german_curr.             " DEM
        l_max_charge = max_charge_old.
      WHEN new_german_curr.             " EUR
        l_max_charge = max_charge_new.
      WHEN OTHERS.
*       Other currency. No upper limit can be determined.
        l_max_charge = 0.
    ENDCASE.
*   Nothing to do if no upper limit given:
    CHECK l_max_charge > 0.
*   Restrict to maximum charge
    IF c_fkkmako-mge1m > l_max_charge.
*     Correct the amount in the dunning header:
      c_fkkmako-mge1m = l_max_charge.
*     Correct the amount in the charge document:
*     (Assumption: standard event 0360 built 1 charge line
*     and the only relevant amount field is BETRW)
*     ... handle business partner item:
      LOOP AT t_fkkop.
        t_fkkop-betrw = l_max_charge.
        MODIFY t_fkkop.
      ENDLOOP.
*     ... handle GL item:
      LOOP AT t_fkkopk.
        t_fkkopk-betrw = 0 - l_max_charge.    " negative amount!
*       Please note: The tax amount is not changed !!!
*       (It is assumed that no tax is used.)
        MODIFY t_fkkopk.
      ENDLOOP.

*     Message >3 265 from event 0360 has to be corrected
      FIELD-SYMBOLS <fimsg> LIKE t_fimsg.
      READ TABLE t_fimsg WITH KEY msgid = '>3'
                                  msgno = '265'
                                  msgv1 = '1'
                                  ASSIGNING <fimsg>.
      IF sy-subrc = 0.
        WRITE l_max_charge TO <fimsg>-msgv2 CURRENCY c_fkkmako-waers
              LEFT-JUSTIFIED.
        WRITE c_fkkmako-waers TO <fimsg>-msgv3
              LEFT-JUSTIFIED.
      ENDIF.

    ENDIF.     " IF c_fkkmako-mge1m > l_max_charge.
  ENDIF.       " IF c_fkkmako-mintm <> 0.

ENDFUNCTION.
