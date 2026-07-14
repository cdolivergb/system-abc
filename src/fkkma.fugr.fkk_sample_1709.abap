FUNCTION fkk_sample_1709.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_LAUFD) LIKE  FKKCOCC-LAUFD OPTIONAL
*"     REFERENCE(I_LAUFI) LIKE  FKKCOCC-LAUFI OPTIONAL
*"     REFERENCE(I_WMODE) LIKE  FKKOOGEN-WMODE OPTIONAL
*"     REFERENCE(I_COPYD) LIKE  FKKCOCC-COPYD OPTIONAL
*"     REFERENCE(I_COPYI) LIKE  FKKCOCC-COPYI OPTIONAL
*"     REFERENCE(I_AKTYP) TYPE  AKTYP_KK OPTIONAL
*"     REFERENCE(I_SOURCE_LAUFD) TYPE  LAUFD_KK OPTIONAL
*"     REFERENCE(I_SOURCE_LAUFI) TYPE  LAUFI_KK OPTIONAL
*"     REFERENCE(I_TARGET_LAUFD) TYPE  LAUFD_KK OPTIONAL
*"     REFERENCE(I_TARGET_LAUFI) TYPE  LAUFI_KK OPTIONAL
*"     REFERENCE(I_NUMBER_OF_DAYS) TYPE  ALIGN_NUMBER_KK OPTIONAL
*"  EXCEPTIONS
*"      SOURCE_NOT_FOUND
*"      TARGET_STORE_PROBLEM
*"----------------------------------------------------------------------

* declarations
  DATA: h_runkey_source TYPE fkk_mad_runkey.
  DATA: h_runkey_target TYPE fkk_mad_runkey.

* parameters from RFDT
  DATA:
    h_version TYPE fkk_para_version,
    h_basics TYPE fkk_mad_basics,
    h_addons TYPE fkk_mad_mahn.
* dates to be aligned
  DATA:
    h_ausdt TYPE ausdt_kk,
    h_faedn_low TYPE faedn_kk,
    h_faedn_high TYPE faedn_kk,
    h_aldate_del TYPE aldate_del,
    l_tech TYPE fkk_mad_basics-tech,
    l_todat TYPE fkk_mad_mahn-todat,
    l_freesel TYPE fkk_mad_basics-freesel.

* read from db
  CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
    EXPORTING
      i_aktyp  = i_aktyp
      i_laufd  = i_source_laufd
      i_laufi  = i_source_laufi
    IMPORTING
      e_runkey = h_runkey_source.

  IMPORT version TO h_version
         basics TO h_basics
         addons TO h_addons
         FROM DATABASE rfdt(kk) ID h_runkey_source. "#EC ENHOK

  IF sy-subrc <> 0.
    MESSAGE e156(>6) WITH i_source_laufd i_source_laufi
                          RAISING source_not_found.
  ENDIF.

* store old values
  h_ausdt = h_basics-dates-ausdt.
  h_faedn_low = h_basics-dates-faedn_low.
  h_faedn_high = h_basics-dates-faedn_high.
  h_aldate_del = h_basics-appllog-aldate_del.
  l_tech = h_basics-tech.
  l_todat = h_addons-todat.
  l_freesel = h_basics-freesel.

* Modify values
  CALL FUNCTION 'FKK_AKTIV2_BASICS_INITIALIZE'
    EXPORTING
      i_aktyp  = i_aktyp
      i_laufd  = i_target_laufd
      i_laufi  = i_target_laufi
    CHANGING
      c_basics = h_basics.

  DATA: l_latest_day TYPE datum.
  CONSTANTS const_last_day TYPE datum VALUE '99991231'.
* Determine the highest date for which a regular shift is possible
  l_latest_day = const_last_day .
  IF i_number_of_days > 0.
    l_latest_day = l_latest_day - i_number_of_days.
  ENDIF.

  h_basics-runkey-laufd = i_target_laufd.
  h_basics-runkey-laufi = i_target_laufi.
  IF NOT h_ausdt IS INITIAL.
    h_basics-dates-ausdt = h_ausdt + i_number_of_days.
  ENDIF.
  IF NOT h_faedn_low IS INITIAL.
    h_basics-dates-faedn_low = h_faedn_low + i_number_of_days.
  ENDIF.
  IF NOT h_faedn_high IS INITIAL.
*   Avoid date overflow
    IF h_faedn_high <= l_latest_day.
*     Do a regular shift
      h_basics-dates-faedn_high = h_faedn_high + i_number_of_days.
    ELSE.
*     Do NO shift but simply set to the upper limit
      h_basics-dates-faedn_high = const_last_day.
    ENDIF.
  ENDIF.
  IF NOT h_aldate_del IS INITIAL.
    h_basics-appllog-aldate_del = h_aldate_del + i_number_of_days.
  ENDIF.
  h_basics-tech = l_tech.
  IF NOT l_todat IS INITIAL.
    h_addons-todat = l_todat + i_number_of_days.
  ENDIF.
  h_basics-freesel = l_freesel.
* Special case: put run ID for proposal run into addons
* (Functionality is used when running report RFKK_MASS_ACT_PARAMETER.
*  There you can enter a dunning proposal run ID.)
  IF NOT i_copyd IS INITIAL.
    h_addons-laufd = i_copyd.
  ENDIF.
  IF NOT i_copyi IS INITIAL.
    h_addons-laufi = i_copyi.
  ENDIF.

* write to db
  EXPORT basics FROM h_basics TO MEMORY ID 'FKKMADBASICS'.
  EXPORT addons FROM h_addons TO MEMORY ID 'FKKMADADDONS'.

  PERFORM write_all_to_db(saplfkkaktiv2).

ENDFUNCTION.
