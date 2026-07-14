*&---------------------------------------------------------------------*
*& Report  FKK_VC_TFK047A_CHECKS
**&
*
*&---------------------------------------------------------------------*
*&                                                                     *
*&                                                                     *
*&---------------------------------------------------------------------*

report  fkk_vc_tfk047a_checks         .

include lsvcmcod.


*---------------------------------------------------------------------*
*       FORM check_activity_available                                 *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
form check_activ_and_amt_limits.

  constants: c_objname_047a type vclstruc-object value 'V_TFK047A',
             c_objname_047b type vclstruc-object value 'V_TFK047B',
             c_objname_047m type vclstruc-object value 'V_TFK047M',
             c_objname_047c type vclstruc-object value 'V_TFK047C'.
  data: l_error_flag047a type vcl_flag_type,
        l_error_flag047b type vcl_flag_type,
        l_error_flag047m type vcl_flag_type,
        l_error_flag047c type vcl_flag_type.
  data: l_v_tfk047a like v_tfk047a,
        l_v_tfk047b like v_tfk047b,
        l_dummy047m like v_tfk047m,
        l_dummy047c like v_tfk047c.
  data: lt_v_tfk047a like v_tfk047a occurs 0,
        lt_v_tfk047b like v_tfk047b occurs 0,
        lt_v_tfk047m like v_tfk047m occurs 0,
        lt_v_tfk047c like v_tfk047c occurs 0.
  data: l_mahnv047m like tfk047b-mahnv,
        l_mahns047m like tfk047b-mahns,
        l_mahnv047c like tfk047b-mahnv,
        l_mahns047c like tfk047b-mahns.
  data: l_x_missing_activity type xfeld,
        l_x_missing_amount_limit type xfeld,
        l_x_bad_amount_limit type xfeld.
  data: l_counter type sy-tabix.
  field-symbols: <fs_v_tfk047a> type v_tfk047a,
                 <fs_v_tfk047b> type v_tfk047b,
                 <fs_v_tfk047m> type v_tfk047m,
                 <fs_v_tfk047c> type v_tfk047c.

* Get data table for all dunning procedures...
  perform vcl_set_table_access_for_obj
          using c_objname_047a
          changing l_error_flag047a.
* ...and put it into a local table.
  if l_error_flag047a is initial.
    loop at <vcl_total> assigning <fs_v_tfk047a> casting.
      append <fs_v_tfk047a> to lt_v_tfk047a.
    endloop.
  endif.
* Get data table for all dunning levels...
  perform vcl_set_table_access_for_obj
          using c_objname_047b
          changing l_error_flag047b.
* ...and put it into a local table.
  if l_error_flag047b is initial.
    loop at <vcl_total> assigning <fs_v_tfk047b> casting.
      append <fs_v_tfk047b> to lt_v_tfk047b.
    endloop.
  endif.
* Get data table for all dunning activities...
  perform vcl_set_table_access_for_obj
          using c_objname_047m
          changing l_error_flag047m.
* ... and put it into a local table.
  refresh lt_v_tfk047m.
  if l_error_flag047m is initial.
    loop at <vcl_total> assigning <fs_v_tfk047m> casting.
      append <fs_v_tfk047m> to lt_v_tfk047m.
    endloop.
  endif.
* Get data table for all amount limits...
  perform vcl_set_table_access_for_obj
          using c_objname_047c
          changing l_error_flag047c.
* ... and put it into a local table.
  if l_error_flag047c is initial.
    loop at <vcl_total> assigning <fs_v_tfk047c> casting.
      append <fs_v_tfk047c> to lt_v_tfk047c.
    endloop.
  endif.

  clear: l_x_missing_activity,
         l_x_missing_amount_limit,
         l_x_bad_amount_limit.
* Look at all dunning procedures for item dunning
* (We do not consider correspondence dunning here.)
  loop at lt_v_tfk047a into l_v_tfk047a where mvtyp <> '05'.
*   (Fix value 05 is for corresp. dunning)
*   Look at every dunning level in this dunning procedure:
    loop at lt_v_tfk047b into l_v_tfk047b
                         where mahnv = l_v_tfk047a-mahnv.
      if l_error_flag047m is initial.
*       Look for dunning activity at amount limit zero
        read table lt_v_tfk047m with key mahnv = l_v_tfk047b-mahnv
                                         mahns = l_v_tfk047b-mahns
                                         mabtr = 0
                                         bonit = 0
                                into l_dummy047m.
        if sy-subrc = 4.
*         Amount limit of 0.01 is also OK
          data l_one_cent type tfk047m-mabtr value '0.01'.
          read table lt_v_tfk047m with key mahnv = l_v_tfk047b-mahnv
                                           mahns = l_v_tfk047b-mahns
                                           mabtr = l_one_cent
                                           bonit = 0
                                  into l_dummy047m.
        endif.
        if sy-subrc = 4 or l_dummy047m-ackey is initial.
*         For this dunning procedure/dunning level no activity exists.
          l_mahnv047m = l_v_tfk047b-mahnv.
          l_mahns047m = l_v_tfk047b-mahns.
          l_x_missing_activity = 'X'.
        endif.
      endif.
      if l_error_flag047c is initial.
*       Look for amount limit
        read table lt_v_tfk047c with key mahnv = l_v_tfk047b-mahnv
                                         mahns = l_v_tfk047b-mahns
                                into l_dummy047c.
        if sy-subrc = 4.
*         For this procedure/level no amount limit exists.
          l_mahnv047c = l_v_tfk047b-mahnv.
          l_mahns047c = l_v_tfk047b-mahns.
          l_x_missing_amount_limit = 'X'.
        elseif l_dummy047c-minbt < 0.
*         Bad entry found with negative amount
          l_mahnv047c = l_v_tfk047b-mahnv.
          l_mahns047c = l_v_tfk047b-mahns.
          l_x_bad_amount_limit = 'X'.
        else.
*         Look if amount limit is sensible
          read table lt_v_tfk047c with key mahnv = l_v_tfk047b-mahnv
                                           mahns = l_v_tfk047b-mahns
                                           waers = space
                                      into l_dummy047c.
          if sy-subrc = 0 and l_dummy047c-minbt <> 0.
*           Bad entry found without currency but with nonzero amount
            l_mahnv047c = l_v_tfk047b-mahnv.
            l_mahns047c = l_v_tfk047b-mahns.
            l_x_bad_amount_limit = 'X'.
          elseif sy-subrc = 0.
*           Is there more than one amount limit?
            clear l_counter .
            loop at lt_v_tfk047c into l_dummy047c
                                 where mahnv = l_v_tfk047b-mahnv
                                 and   mahns = l_v_tfk047b-mahns.
              l_counter = l_counter + 1.
            endloop.
            if l_counter > 1.
*             There are amount limits for initial currency and
*             other currencies at the same time
              l_mahnv047c = l_v_tfk047b-mahnv.
              l_mahns047c = l_v_tfk047b-mahns.
              l_x_bad_amount_limit = 'X'.
            endif.
          endif.
        endif.
      endif.
    endloop.
  endloop.

  if l_x_missing_activity = 'X'.
*   Inform User via pop-up.
    message i342(>3) with l_mahnv047m l_mahns047m.
  endif.
  if l_x_missing_amount_limit = 'X'.
*   Inform User via pop-up.
    message i343(>3) with l_mahnv047c l_mahns047c.
  endif.
  if l_x_bad_amount_limit = 'X'.
*   Inform User via pop-up.
    message i344(>3) with l_mahnv047c l_mahns047c.
  endif.

endform.
