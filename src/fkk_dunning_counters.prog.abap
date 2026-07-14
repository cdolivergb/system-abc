*----------------------------------------------------------------------*
*   INCLUDE FKK_DUNNING_COUNTERS
*----------------------------------------------------------------------*

* The counters defined here should be identical to the table
* content of TFK090_COUNTER for mass activity 'MAHN'
constants:
  con_count_selected_groups  type FKK_MASS_ACT_COUNT-COUNTID value '01',
  con_count_selected_items   type FKK_MASS_ACT_COUNT-COUNTID value '02',
  con_count_dunnlock_account type FKK_MASS_ACT_COUNT-COUNTID value '05',
  con_count_postlock_account type FKK_MASS_ACT_COUNT-COUNTID value '06',
  con_count_built_groups     type FKK_MASS_ACT_COUNT-COUNTID value '50',
  con_count_main_rec_missing type FKK_MASS_ACT_COUNT-COUNTID value '60',
  con_count_dunnings_in_prop type FKK_MASS_ACT_COUNT-COUNTID value '99'.
