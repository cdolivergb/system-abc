FUNCTION fkk_mahn_adjust_parameters.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(I_AKTYP) TYPE  AKTYP_KK
*"     REFERENCE(I_LAUFD) TYPE  LAUFD_KK
*"     REFERENCE(I_LAUFI) TYPE  LAUFI_KK
*"     REFERENCE(I_FROM_VERSION) TYPE  FKK_PARA_VERSION
*"     REFERENCE(I_TO_VERSION) TYPE  FKK_PARA_VERSION
*"  EXCEPTIONS
*"      INVALID_INPUT
*"----------------------------------------------------------------------

  FIELD-SYMBOLS <from_addons> TYPE any.
  FIELD-SYMBOLS <to_addons> TYPE any.

  FIELD-SYMBOLS <any> TYPE any.


* declarations
  DATA: h_memory_written    TYPE xfeld,
        h_runkey            TYPE fkk_mad_runkey,
        h_exc               TYPE REF TO cx_sy_import_mismatch_error.
  DATA: h_addons_461        TYPE fkk_mad_mahn_461,
        h_addons_462        TYPE fkk_mad_mahn_462,
        h_addons_464        TYPE fkk_mad_mahn_464,
        h_addons_472        TYPE fkk_mad_mahn_472,       "Version for 471 and 472
        h_addons_472b       TYPE fkk_mad_mahn_472b,      "Version for 471 and 472
        h_addons_2005       TYPE fkk_mad_mahn_2005,
        h_addons_2005b      TYPE fkk_mad_mahn_2005b,
        h_addons_2005_ehp4  TYPE fkk_mad_mahn_2005_ehp4, "Version for EhP2 and EhP4
        h_addons_2005_ehp4b TYPE fkk_mad_mahn_2005_ehp4b, "Version for EhP2 and EhP4
        h_addons            TYPE fkk_mad_mahn,
        h_addonsb           TYPE fkk_mad_mahnb.

* Check input
  IF ( i_aktyp IS INITIAL ) OR
     ( i_laufd IS INITIAL ) OR
     ( i_laufi IS INITIAL ) OR
     ( i_to_version IS INITIAL ).
    RAISE invalid_input.
  ENDIF.


  CASE i_from_version.
    WHEN gc_ma_version_451.                   " '19990706'
      ASSIGN h_addons_461 TO <from_addons>.
    WHEN gc_ma_version_461.                   " '20000204'
      ASSIGN h_addons_461 TO <from_addons>.
    WHEN gc_ma_version_462.                   " '20000728'
      ASSIGN h_addons_462 TO <from_addons>.
    WHEN gc_ma_version_464.                   " '20011123'
      ASSIGN h_addons_464 TO <from_addons>.
    WHEN gc_ma_version_471.                   " '20021113'
      ASSIGN h_addons_472 TO <from_addons>.
    WHEN gc_ma_version_472.                   " '20031205'
      ASSIGN h_addons_472 TO <from_addons>.
    WHEN gc_ma_version_erp2005.               " '20050501'
      ASSIGN h_addons_2005 TO <from_addons>.

    WHEN gc_ma_version_erp2005_ehp2.          " '20070413'
      ASSIGN h_addons_2005_ehp4 TO <from_addons>.
    WHEN gc_ma_version_erp2005_ehp4.          " '20080531'
      ASSIGN h_addons_2005_ehp4 TO <from_addons>.
    WHEN OTHERS.
      ASSIGN h_addons      TO <from_addons>.
  ENDCASE.

  CASE i_to_version.
    WHEN gc_ma_version_461.
      ASSIGN h_addons_461 TO <to_addons>.
    WHEN gc_ma_version_462.
      ASSIGN h_addons_462 TO <to_addons>.
    WHEN gc_ma_version_464.
      ASSIGN h_addons_464 TO <to_addons>.
    WHEN gc_ma_version_471.
      ASSIGN h_addons_472 TO <to_addons>.
    WHEN gc_ma_version_472.
      ASSIGN h_addons_472 TO <to_addons>.
    WHEN gc_ma_version_erp2005.
      ASSIGN h_addons_2005 TO <to_addons>.

    WHEN gc_ma_version_erp2005_ehp2.          " '20070413'
      ASSIGN h_addons_2005_ehp4 TO <to_addons>.
    WHEN gc_ma_version_erp2005_ehp4.          " '20080531'
      ASSIGN h_addons_2005_ehp4 TO <to_addons>.
    WHEN OTHERS.
      ASSIGN h_addons      TO <to_addons>.
  ENDCASE.

* construct key
  CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
    EXPORTING
      i_aktyp  = i_aktyp
      i_laufd  = i_laufd
      i_laufi  = i_laufi
    IMPORTING
      e_runkey = h_runkey.


  IF <from_addons> IS ASSIGNED.
    TRY.
      IMPORT addons TO   <from_addons>
                    FROM DATABASE rfdt(kk)
                    ID   h_runkey.
    CATCH cx_sy_import_mismatch_error INTO h_exc.
       CASE i_from_version.
         WHEN gc_ma_version_471.
           ASSIGN h_addons_472b TO <from_addons>.
         WHEN gc_ma_version_472.
           ASSIGN h_addons_472b TO <from_addons>.
         WHEN gc_ma_version_erp2005.
           ASSIGN h_addons_2005b TO <from_addons>.
         WHEN gc_ma_version_erp2005_ehp2.          " '20070413'
           ASSIGN h_addons_2005_ehp4b TO <from_addons>.
         WHEN gc_ma_version_erp2005_ehp4.          " '20080531'
           ASSIGN h_addons_2005_ehp4b TO <from_addons>.
         WHEN OTHERS.
           ASSIGN h_addonsb TO <from_addons>.
       ENDCASE.

       TRY.
         IMPORT addons TO   <from_addons>
                       FROM DATABASE rfdt(kk)
                       ID   h_runkey.
       CATCH cx_sy_import_mismatch_error INTO h_exc.
         PERFORM next_version USING i_from_version CHANGING <from_addons>.
       ENDTRY.

    ENDTRY.
    MOVE-CORRESPONDING <from_addons> TO <to_addons>.
  ELSE.
    TRY.
      IMPORT addons TO   <to_addons>
                    FROM DATABASE rfdt(kk)
                    ID   h_runkey.
    CATCH cx_sy_import_mismatch_error INTO h_exc.
       CASE i_to_version.
         WHEN gc_ma_version_471.
           ASSIGN h_addons_472b TO <to_addons>.
         WHEN gc_ma_version_472.
           ASSIGN h_addons_472b TO <to_addons>.
         WHEN gc_ma_version_erp2005.
           ASSIGN h_addons_2005b TO <to_addons>.
         WHEN gc_ma_version_erp2005_ehp2.          " '20070413'
           ASSIGN h_addons_2005_ehp4b TO <to_addons>.
         WHEN gc_ma_version_erp2005_ehp4.          " '20080531'
           ASSIGN h_addons_2005_ehp4b TO <to_addons>.
         WHEN OTHERS.
           ASSIGN h_addonsb TO <to_addons>.
       ENDCASE.

       TRY.
         IMPORT addons TO   <to_addons>
                       FROM DATABASE rfdt(kk)
                       ID   h_runkey.
       CATCH cx_sy_import_mismatch_error INTO h_exc.
         PERFORM next_version USING i_to_version CHANGING <to_addons>.
       ENDTRY.

    ENDTRY.
  ENDIF.

  EXPORT addons FROM <to_addons> TO MEMORY ID 'FKKMADADDONS'.

ENDFUNCTION.

FORM next_version
  USING    version  TYPE fkk_para_version
  CHANGING addon    TYPE any.
* data type mishmash - the old structure is assigned correctly correct one should be newer one.

  DATA: h_memory_written    TYPE xfeld,
        h_runkey            TYPE fkk_mad_runkey,
        h_exc               TYPE REF TO cx_sy_import_mismatch_error,
        h_addons_461        TYPE fkk_mad_mahn_461,
        h_addons_462        TYPE fkk_mad_mahn_462,
        h_addons_464        TYPE fkk_mad_mahn_464,
        h_addons_472        TYPE fkk_mad_mahn_472,       "Version for 471 and 472
        h_addons_472b       TYPE fkk_mad_mahn_472b,      "Version for 471 and 472
        h_addons_2005       TYPE fkk_mad_mahn_2005,
        h_addons_2005b      TYPE fkk_mad_mahn_2005b,
        h_addons_2005_ehp4  TYPE fkk_mad_mahn_2005_ehp4, "Version for EhP2 and EhP4
        h_addons_2005_ehp4b TYPE fkk_mad_mahn_2005_ehp4b, "Version for EhP2 and EhP4
        h_addons            TYPE fkk_mad_mahn,
        h_addonsb           TYPE fkk_mad_mahnb.

  FIELD-SYMBOLS <any> TYPE any.

  ASSIGN addon TO <any>.

  CASE version.
    WHEN gc_ma_version_471.
      ASSIGN h_addons_2005b TO <any>.
    WHEN gc_ma_version_472.
      ASSIGN h_addons_2005b TO <any>.
    WHEN gc_ma_version_erp2005.
      ASSIGN h_addons_2005_ehp4b TO <any>.
    WHEN OTHERS.
      ASSIGN h_addonsb TO <any>.
  ENDCASE.

  IMPORT addons TO <any>
                   FROM DATABASE rfdt(kk)
                   ID   h_runkey.

  MOVE-CORRESPONDING <any> TO addon.

ENDFORM.
