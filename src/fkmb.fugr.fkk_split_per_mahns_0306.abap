FUNCTION FKK_SPLIT_PER_MAHNS_0306.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I0306_PARA_0300) LIKE  FKKMA_0300 STRUCTURE
*"        FKKMA_0300 OPTIONAL
*"     REFERENCE(I0306_FKKVKP) LIKE  FKKVKP STRUCTURE  FKKVKP OPTIONAL
*"  TABLES
*"      T0306_FKKMAVS STRUCTURE  FKKMAVS
*"      T0306_FKKMAGRP STRUCTURE  FKKMAGRP
*"----------------------------------------------------------------------

* Data declaration -----------------------------------------
  data l_group_number like sy-tabix.
  data lt_mahns type mahns_kk occurs 1 with header line.
  data l_no_groups like sy-tfill.
  data lt_new_groups like t0306_fkkmagrp occurs 0.
  data l_highest_mahns type mahns_kk.

* Preparational steps ---------------------------------------
* Sort items with increasing group number
* (Just to make sure, probably the table is already sorted.)
  sort t0306_fkkmavs by mgrpx ascending.
* Look how many groups are input
  describe table t0306_fkkmagrp lines l_no_groups.
* Refresh table of additional dunning groups.
  clear lt_new_groups. refresh lt_new_groups.

* Main functionality ----------------------------------------
* Take successively all dunning groups
  loop at t0306_fkkmagrp.
*   Optionally split goups only for specific gouping types
*       check t0306_fkkmagrp-mgrup = 'XY'. <= Example!
*   The index SY-TABIX of this loop is equal to
*   the field T0306_FKKMAVS-MGRPX in the corresponding dunning lines
    l_group_number = sy-tabix.
*   Make a list of all the different dunning levels which are
*   contained in this group (LT_MAHNS)
    clear lt_mahns. refresh lt_mahns.
    loop at t0306_fkkmavs where mgrpx = l_group_number.
*     Only dunning levels from positive items count
*     (Remark: the XINFO indicator may be set later in Event 0302)
      IF t0306_fkkmavs-betrw > 0.
*       Take the dunning level into the list of dunning levels
        collect t0306_fkkmavs-mahns into lt_mahns.
      endif.
    endloop.
*   Get highest dunning level in this group
    sort lt_mahns descending.
    read table lt_mahns index 1 into l_highest_mahns.
*   Sort the dunning levels lowest level first
    sort lt_mahns ascending.
*   Create a new dunning group if there is more than one dunning level
    loop at lt_mahns.
      check sy-tabix > 1.    " Skip first entry (lowest dunning level)
*     Determine the number of the new group
      l_no_groups = l_no_groups + 1.
*     Take the present group as a new one
      append t0306_fkkmagrp to lt_new_groups.
*     (Remark: the group number MGRPX is not filled in T0306_FKKMAGRP!)
*     Set the new group number into the corresponding lines
*     All negative items are put into the dunning group with the
*     highest dunning level. (There is no balance check)
      loop at t0306_fkkmavs where mgrpx = l_group_number.
        if t0306_fkkmavs-mahns = lt_mahns or   " Exact dunning level or
           ( lt_mahns = L_highest_mahns and    " highest level group and
             t0306_fkkmavs-betrw < 0 ).        "       Negative item
          t0306_fkkmavs-mgrpx = l_no_groups.
          modify t0306_fkkmavs.
        endif.
      endloop.                 " loop at t0306_fkkmavs
    endloop.                   " loop at lt_mahns
  endloop.                     " loop at T0306_FKKMAGRP
* Sort the item table (for aestetic reasons,
* command probably not needed)
  sort t0306_fkkmavs by mgrpx ascending.
* Add the new groups as new lines of the original group table
* (In this command the order of the lines is not changed and the
* new lines follow the old lines.)
  append lines of lt_new_groups to t0306_fkkmagrp.

ENDFUNCTION.
