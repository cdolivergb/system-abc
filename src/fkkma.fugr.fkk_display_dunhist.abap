FUNCTION fkk_display_dunhist.
*"----------------------------------------------------------------------
*"*"Globale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_BASICS) TYPE  FKK_MAD_BASICS
*"----------------------------------------------------------------------

  DATA:
    h_laufi TYPE fkk_mad_basics-runkey-laufi,
    h_laufd TYPE fkk_mad_basics-runkey-laufd,
    h_addons TYPE fkk_mad_mahn.

  CASE i_basics-runkey-aktyp.
    WHEN g_aktyp_dun_proposal_fica OR 'VMAH'.
      h_laufi = i_basics-runkey-laufi.
      h_laufd = i_basics-runkey-laufd.
    WHEN OTHERS.
* GD Nov 2007: Replace the following call...
*      CALL FUNCTION 'FKK_DUNNING_GET_PARA_ADDONS'
*           EXPORTING
*                I_AKTYP   = I_BASICS-RUNKEY-aktyp
*                I_LAUFD   = I_BASICS-RUNKEY-LAUFd
*                I_LAUFI   = I_BASICS-RUNKEY-LAUFI
*           IMPORTING
*                E_ADDONS  = h_addons
*           EXCEPTIONS
*                NOT_FOUND = 1
*                OTHERS    = 2.
*      IF SY-SUBRC <> 0.
*        exit.
*      ENDIF.
* ... by a simpler command without DB access:
      TRY.
          IMPORT addons TO h_addons FROM  MEMORY ID 'FKKMADADDONS'.
        CATCH cx_root.
* The program should never issue an exception under the assumption that
* the present function module is called as an entry in the "Environment"
* menu of a dunning mass activity which uses the structure FKK_MAD_MAHN
* as addon structure.
          ASSERT 0 = 1.
      ENDTRY.
* if LAUFD and LAUDI cannot be determined from addons,
* then take original values
      IF h_addons-laufd IS INITIAL.
        h_laufi = i_basics-runkey-laufi.
        h_laufd = i_basics-runkey-laufd.
      ELSE.
        h_laufd = h_addons-laufd.
        h_laufi = h_addons-laufi.
      ENDIF.

  ENDCASE.

  DATA: l_storn TYPE xselxmsto_kk VALUE IS INITIAL.
  IF i_basics-runkey-aktyp = 'MAST'.
    l_storn = 'X'.
  ENDIF.

  SUBMIT rfkkma02
        WITH laufi = h_laufi
        WITH laufd = h_laufd
        WITH p_storn = l_storn
        VIA SELECTION-SCREEN
        AND RETURN.

ENDFUNCTION.
