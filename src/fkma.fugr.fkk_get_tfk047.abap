function fkk_get_tfk047.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_MAHNV) LIKE  TFK047B-MAHNV
*"     REFERENCE(I_MAHNS) LIKE  TFK047B-MAHNS OPTIONAL
*"     REFERENCE(I_MABTR) LIKE  TFK047M-MABTR OPTIONAL
*"     REFERENCE(I_WAERS) LIKE  TFK047M-WAERS OPTIONAL
*"     REFERENCE(I_BONIT) LIKE  TFK047M-BONIT OPTIONAL
*"     REFERENCE(I_ACTYP) LIKE  TFK047L-ACTYP OPTIONAL
*"  EXPORTING
*"     REFERENCE(E_TFK047B) LIKE  TFK047B STRUCTURE  TFK047B
*"  TABLES
*"      T_TFK047B STRUCTURE  TFK047B OPTIONAL
*"      T_TFK047C STRUCTURE  TFK047C OPTIONAL
*"      T_TFK047M STRUCTURE  TFK047M OPTIONAL
*"      T_TFK047O STRUCTURE  TFK047O OPTIONAL
*"  EXCEPTIONS
*"      NO_TFK047B
*"      PARAM_ERROR
*"----------------------------------------------------------------------

* check parameter
  if i_mahnv is initial.
    message e214 raising param_error.
  endif.

* determine the dunning level customizing
  read table _t_tfk047b index 1.
  if _t_tfk047b-mahnv <> i_mahnv or sy-subrc <> 0.
    select * from tfk047b into table _t_tfk047b where mahnv = i_mahnv.
    if sy-subrc <> 0.
      message e263 with
       i_mahnv raising no_tfk047b.
    endif.
  endif.
  t_tfk047b[] = _t_tfk047b[].

* determine line item for dunning level
  if not i_mahns is initial.
    read table _t_tfk047b into e_tfk047b with key mahns = i_mahns.
  endif.

* determine dunning min amounts
  if t_tfk047c is requested.
    read table _t_tfk047c index 1.
    if _t_tfk047c-mahnv <> i_mahnv or sy-subrc <> 0.
      select * from tfk047c into table _t_tfk047c where mahnv = i_mahnv.
    endif.
    if i_mahns is initial.
      t_tfk047c[] = _t_tfk047c[].
    else.
      refresh t_tfk047c.
      loop at _t_tfk047c where mahns = i_mahns.
        append _t_tfk047c to t_tfk047c.
      endloop.
    endif.
  endif.

* Determine min amounts for interest in a dunning notice
  if t_tfk047o is requested.
    read table _t_tfk047o index 1.
    if _t_tfk047o-mahnv <> i_mahnv or sy-subrc <> 0.
      select * from tfk047o into table _t_tfk047o where mahnv = i_mahnv.
    endif.
    if i_mahns is initial.
      t_tfk047o[] = _t_tfk047o[].
    else.
      refresh t_tfk047o.
      loop at _t_tfk047o where mahns = i_mahns.
        append _t_tfk047o to t_tfk047o.
      endloop.
    endif.
  endif.

* determine dunning activities
  if t_tfk047m is requested.
*   check parameters
    if i_mahns is initial. message e214 raising param_error. endif.

*   init the outtab
    refresh t_tfk047m.

*   initial load of activities
*    refresh _t_tfk047m.
    read table _t_tfk047m index 1.
    if sy-subrc <> 0.
      IF cl_fica_features=>IS_CLOUD( ) IS INITIAL.
        select * from tfk047m into table _t_tfk047m.
       ELSE.
        select * from tfk047m_c into CORRESPONDING FIELDS OF table _t_tfk047m.
       ENDIF.
*      sort _t_tfk047m by mahnv mahns waers mabtr bonit descending.
      sort _t_tfk047m by mahnv ascending
                         mahns ascending
                         mabtr descending
                         waers descending
                         bonit descending
                         accnt descending.
    endif.

*   determine activities 1. guess
    loop at _t_tfk047m where mahnv =  i_mahnv
                         and mahns =  i_mahns
                         and waers =  i_waers
                         and mabtr <= i_mabtr
                         and bonit <= i_bonit.
      read table t_tfk047m with key accnt = _t_tfk047m-accnt.
      if sy-subrc <> 0.
        select single * from tfk047l where ackey = _t_tfk047m-ackey.
        if i_actyp = '01'.
          if tfk047l-actyp = '  ' or tfk047l-actyp = '01' or
             tfk047l-actyp = 'M1'.
            append _t_tfk047m to t_tfk047m.
          endif.
        elseif ( i_actyp = '02' and tfk047l-actyp = '02' ) or
               ( i_actyp = '02' and tfk047l-actyp = 'M2' ) or
               ( i_actyp = '03' and tfk047l-actyp = '03' ) .
          append _t_tfk047m to t_tfk047m.
        endif.
      else.
        exit.
      endif.
    endloop.

*   2. guess ignore currency (general activities)
    if not i_waers is initial.
      loop at _t_tfk047m where mahnv =  i_mahnv
                         and   mahns =  i_mahns
                         and   waers =  space
                         and   mabtr <= i_mabtr               "<= INSERT
                         and   bonit <= i_bonit.
        read table t_tfk047m with key accnt = _t_tfk047m-accnt.
        if sy-subrc <> 0.
          select single * from tfk047l where ackey = _t_tfk047m-ackey.
          if i_actyp = '01'.
            if tfk047l-actyp = '  ' or tfk047l-actyp = '01' or
               tfk047l-actyp = 'M1'.
              append _t_tfk047m to t_tfk047m.
            endif.
          elseif ( i_actyp = '02' and tfk047l-actyp = '02' ) or
                 ( i_actyp = '02' and tfk047l-actyp = 'M2' ) or
                 ( i_actyp = '03' and tfk047l-actyp = '03' ) .
            append _t_tfk047m to t_tfk047m.
          endif.
        else.
          exit.
        endif.
      endloop.
    endif.
*   The following sort results in a different result for T_TFK047M
*   when the function module is called a second time.
*   The table has already been sorted above!           GD  Jan 2002
*    SORT _t_tfk047m BY accnt.                             "<= INSERT
    sort t_tfk047m by accnt.
  endif.

endfunction.
