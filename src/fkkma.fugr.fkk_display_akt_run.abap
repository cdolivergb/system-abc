FUNCTION FKK_DISPLAY_AKT_RUN.
*"----------------------------------------------------------------------
*"*"Globale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_BASICS) TYPE  FKK_MAD_BASICS
*"----------------------------------------------------------------------
TYPES:   BEGIN OF sub_rfdt,
            mandt  TYPE mandt,
            srtfd  LIKE rfdt-srtfd,
         END OF sub_rfdt.

  DATA: h_basics TYPE fkk_mad_basics,
        h_runkey TYPE fkk_mad_runkey,
        h_fkk_mad_mahn TYPE fkk_mad_mahn,
        h_param_id     LIKE tfk090a-param_id,
        h_like_string(10) TYPE c,
        f4help   TYPE xfeld VALUE 'X'.
  DATA: lt_sub_rfdt       TYPE TABLE OF sub_rfdt,
        laufd1 TYPE laufd_kk,
        laufi1 TYPE laufi_kk,
        l_called_activity TYPE aktyp_kk.

  FIELD-SYMBOLS: <sub_rfdt> TYPE sub_rfdt.

* Start dunning run (FPVB) from dunning proposal (FPVA)
  IF I_BASICS-RUNKEY-AKTYP  = g_aktyp_dun_proposal_fica.
    l_called_activity = g_aktyp_dun_activity_fica.
*   prepare h_like_string for SELECT from rfdt
    CONCATENATE l_called_activity '%' INTO h_like_string.
*   select from RFDT
    SELECT mandt srtfd FROM rfdt
           INTO TABLE lt_sub_rfdt
           WHERE relid = gc_rfdt_relid
           AND   srtfd LIKE h_like_string
           AND   srtf2 = '0'.
*   The parameter F4ID is not exported   - solved with note 1017081
*   Loop for all selected dunning runs and look for dunning proposal
    LOOP AT lt_sub_rfdt ASSIGNING <sub_rfdt>.
      laufd1 = <sub_rfdt>-srtfd+4(8).
      laufi1 = <sub_rfdt>-srtfd+12(6).
      CHECK laufd1 <> '00000000'.
*     Read from database
      PERFORM READ_ALL_FROM_DB(SAPLFKKAKTIV2)
             USING l_called_activity
                   laufd1
                   laufi1.
      IMPORT addons TO h_fkk_mad_mahn
                    FROM MEMORY ID 'FKKMADADDONS'.
      IF h_fkk_mad_mahn-laufd = I_BASICS-runkey-laufd AND
         h_fkk_mad_mahn-laufi = I_BASICS-runkey-laufi.
        IMPORT basics TO h_basics
                      FROM MEMORY ID 'FKKMADBASICS'.
        IF h_basics-runkey-laufd <> '00000000'.
*         Find first
          exit.
        ENDIF.
      ELSE.
        CLEAR h_fkk_mad_mahn.
      ENDIF.
    ENDLOOP.
* Start dunning proposal (FPVA) from dunning run (FPVB)
  ELSEIF I_BASICS-RUNKEY-AKTYP  = g_aktyp_dun_activity_fica.
    l_called_activity = g_aktyp_dun_proposal_fica.
* Read from database
    PERFORM READ_ALL_FROM_DB(SAPLFKKAKTIV2)
               USING I_BASICS-RUNKEY-AKTYP
                     I_BASICS-RUNKEY-LAUFD
                     I_BASICS-RUNKEY-LAUFI.

    IMPORT addons TO h_fkk_mad_mahn
                  FROM MEMORY ID 'FKKMADADDONS'.
  ENDIF.

* " If the corresponding run or proposal does not exist
* " than display default
  IF h_fkk_mad_mahn-laufd = '00000000'.
    h_fkk_mad_mahn-laufd = I_BASICS-RUNKEY-LAUFD.
    h_fkk_mad_mahn-laufi = I_BASICS-RUNKEY-LAUFI.
  ENDIF.

* Set parameter for the called mass transaction
    CALL FUNCTION 'FKK_AKTIV2_RUN_KEY_CONSTRUCT'
      EXPORTING
        i_aktyp  = l_called_activity
        i_laufd  = h_fkk_mad_mahn-laufd
        i_laufi  = h_fkk_mad_mahn-laufi
      IMPORTING
        e_runkey = h_runkey.

* determine parameter
    CALL FUNCTION 'FKK_AKTIV_GET_PARAM_FOR_AKTYP'
      EXPORTING
        i_aktyp    = l_called_activity
      IMPORTING
        e_param_id = h_param_id
      EXCEPTIONS
        not_found  = 1
        OTHERS     = 2.

    IF sy-subrc = 0.
      SET PARAMETER ID h_param_id FIELD h_runkey.
    ENDIF.

* call the needed transaction
  CASE I_BASICS-RUNKEY-AKTYP.
    WHEN g_aktyp_dun_proposal_fica.
      LEAVE TO TRANSACTION 'FPVB'.
    WHEN g_aktyp_dun_activity_fica.
      LEAVE TO TRANSACTION 'FPVA'.
  ENDCASE.

ENDFUNCTION.
