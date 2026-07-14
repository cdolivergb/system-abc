FUNCTION fkk_mahn_read_execution_var.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_AKTYP) TYPE  AKTYP_KK
*"     REFERENCE(I_LAUFD) TYPE  LAUFD_KK
*"     REFERENCE(I_LAUFI) TYPE  LAUFI_KK
*"  EXPORTING
*"     REFERENCE(E_AUSFV) TYPE  AUSFV_KK
*"     REFERENCE(E_AUSFVTEXT) TYPE  CHAR50
*"----------------------------------------------------------------------

  TYPES: BEGIN OF type_ausfv,
           ausfv TYPE ausfv_kk,
         END OF type_ausfv.
  DATA:  wa_ausfv TYPE type_ausfv.

  DATA: l_version          TYPE fkk_para_version,
        l_laufkey          TYPE fkk_mad_runkey,
        h_exc               TYPE REF TO cx_sy_import_mismatch_error,"note   1558714
        l_addons_2005       TYPE fkk_mad_mahn_2005,
        l_addons_2005b      TYPE fkk_mad_mahn_2005b, " note 1558714
        l_addons_2005_ehp4  TYPE fkk_mad_mahn_2005_ehp4, "Version for EhP2 and EhP4
        l_addons_2005_ehp4b TYPE fkk_mad_mahn_2005_ehp4b, "note  1558714
        l_addons            TYPE fkk_mad_mahn,
        l_addonsb           TYPE fkk_mad_mahnb. "note   1558714

  STATICS: s_count LIKE sy-dbcnt,
           s_read LIKE boole-boole.

  FIELD-SYMBOLS <addons> TYPE any.


* Execution variant used?
  IF s_read IS INITIAL.
    SELECT COUNT(*) FROM tfk048c INTO  s_count
                                 WHERE aktyp EQ 'MAHN'. "#EC CI_NOWHERE
    MOVE 'X' TO s_read.
  ENDIF.
  CHECK s_count > 0.

* Concatenate runkey
  CONCATENATE i_aktyp i_laufd i_laufi INTO l_laufkey.

* Read version from database
  IMPORT version TO l_version FROM DATABASE rfdt(kk) ID l_laufkey.

* Pick up accordingly to version
  CASE l_version.
    WHEN gc_ma_version_451.
*     Execution variant exists as of ERP2005
      EXIT.
    WHEN gc_ma_version_461.
      EXIT.
    WHEN gc_ma_version_462.
      EXIT.
    WHEN gc_ma_version_464.
      EXIT.
    WHEN gc_ma_version_471.
      EXIT.
    WHEN gc_ma_version_472.
      EXIT.

    WHEN gc_ma_version_erp2005.
      ASSIGN l_addons_2005 TO <addons>.
    WHEN gc_ma_version_erp2005_ehp2.
      ASSIGN l_addons_2005_ehp4 TO <addons>.
    WHEN gc_ma_version_erp2005_ehp4.
      ASSIGN l_addons_2005_ehp4 TO <addons>.
    WHEN OTHERS.
      ASSIGN l_addons TO <addons>.
  ENDCASE.

  CHECK <addons> IS ASSIGNED.
  TRY. "<<  1558714
    IMPORT addons TO <addons> FROM DATABASE rfdt(kk) ID l_laufkey.
  CATCH cx_sy_import_mismatch_error INTO h_exc. "   1558714
    CASE l_version.
      WHEN gc_ma_version_erp2005.
        ASSIGN l_addons_2005b TO <addons>.
      WHEN gc_ma_version_erp2005_ehp2.
        ASSIGN l_addons_2005_ehp4b TO <addons>.
      WHEN gc_ma_version_erp2005_ehp4.
        ASSIGN l_addons_2005_ehp4b TO <addons>.
      WHEN OTHERS.
        ASSIGN l_addonsb TO <addons>.
    ENDCASE.

    IMPORT addons TO <addons> FROM DATABASE rfdt(kk) ID l_laufkey.
  ENDTRY.">>note   1558714

  CHECK sy-subrc IS INITIAL.
  MOVE-CORRESPONDING <addons> TO wa_ausfv.

  CHECK NOT wa_ausfv-ausfv IS INITIAL.

  MOVE wa_ausfv-ausfv TO e_ausfv.
  CALL FUNCTION 'FKK_DB_TFK048CT_SINGLE'
    EXPORTING
      i_aktyp = 'MAHN'
      i_ausfv = wa_ausfv-ausfv
    IMPORTING
      e_txt50 = e_ausfvtext
    EXCEPTIONS
      OTHERS  = 0.

ENDFUNCTION.
