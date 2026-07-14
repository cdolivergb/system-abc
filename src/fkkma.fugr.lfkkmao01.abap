*----------------------------------------------------------------------*
***INCLUDE LVKKMAO01 .
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Module  FILL_ICONS  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE fill_icons OUTPUT.
  PERFORM fill_icons_out.
ENDMODULE.                 " FILL_ICONS  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  INIT_1000  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE init_1000 OUTPUT.
  PERFORM init_1000.
ENDMODULE.                 " INIT_1000  OUTPUT
*&---------------------------------------------------------------------*
*&      Module  STATUS_1000  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE status_1000 OUTPUT.
  SET PF-STATUS 'POPUP'.
  SET TITLEBAR '1000'.
ENDMODULE.                 " STATUS_1000  OUTPUT
*&---------------------------------------------------------------------*
*&      Module  IMPORT_DATA_1260  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE import_data_1260 OUTPUT.
  IMPORT addons TO g_addons FROM MEMORY ID 'FKKMADADDONS'.
  CLEAR gt_mahnv.
  REFRESH gt_mahnv.

  gt_mahnv[] = g_addons-r_mahnv[].

* Move first line to include line to dynpro structure
  CLEAR fkkma_dynp_1260-lo.
  CLEAR fkkma_dynp_1260-hi.
  CLEAR fkkma_dynp_1260-ausfv.
  LOOP AT gt_mahnv.
    IF gt_mahnv-sign = 'I' AND
           ( gt_mahnv-option = 'EQ' OR gt_mahnv-option = 'BT' ).
      fkkma_dynp_1260-lo = gt_mahnv-low.
      fkkma_dynp_1260-hi = gt_mahnv-high.
      EXIT.
    ENDIF.
  ENDLOOP.
  MOVE g_addons-ausfv TO fkkma_dynp_1260-ausfv.
ENDMODULE.                 " IMPORT_DATA_1270  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  IMPORT_DATA_1270  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE import_data_1270 OUTPUT.
  IMPORT addons TO g_addons FROM MEMORY ID 'FKKMADADDONS'.
  fkkma_dynp_1270-xprin = g_addons-xprin.
ENDMODULE.                 " IMPORT_DATA_1270  OUTPUT
*&---------------------------------------------------------------------*
*&      Module  INITIALIZE_1270  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE initialize_1270 OUTPUT.
  DATA: h_wmode TYPE wmode_kk.

  CALL FUNCTION 'FKK_AKTIV2_WMODE_GET'
    IMPORTING
      e_wmode = h_wmode.

  IF h_wmode = '03'.
    LOOP AT SCREEN.
      CHECK screen-group1 EQ 'IO'.
      screen-input = 0.
      MODIFY SCREEN.
    ENDLOOP.
  ENDIF.

ENDMODULE.                 " INITIALIZE_1270  OUTPUT
*&---------------------------------------------------------------------*
*&      Module  IMPORT_DATA_1280  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE import_data_1280 OUTPUT.
  IMPORT basics TO g_basics FROM MEMORY ID 'FKKMADBASICS'.
  IMPORT addons TO g_addons FROM MEMORY ID 'FKKMADADDONS'.

  MOVE-CORRESPONDING g_addons TO fkkma_dynp_1280.
  IF fkkma_dynp_1280-xrelea IS INITIAL.
    IF fkkma_dynp_1280-laufd = '00000000'.
      fkkma_dynp_1280-laufd = g_basics-runkey-laufd.
    ENDIF.
    IF fkkma_dynp_1280-laufi = space.
      fkkma_dynp_1280-laufi = g_basics-runkey-laufi.
    ENDIF.
  ELSE.
    CLEAR: fkkma_dynp_1280-laufd, fkkma_dynp_1280-laufi.
  ENDIF.
ENDMODULE.                             " IMPORT_DATA_1280  OUTPUT
*&---------------------------------------------------------------------*
*&      Module  INITIALIZE_1280  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE initialize_1280 OUTPUT.
  CLEAR h_wmode.

  CALL FUNCTION 'FKK_AKTIV2_WMODE_GET'
    IMPORTING
      e_wmode = h_wmode.

  IF h_wmode = '03'.
    LOOP AT SCREEN.
      CHECK screen-group1 EQ 'IO'.
      screen-input = 0.
      MODIFY SCREEN.
    ENDLOOP.
  ENDIF.

  CHECK sy-tcode = 'VPVB'.
  LOOP AT SCREEN.
    CHECK screen-group2 EQ 'REL'.
    screen-active = 0.
    MODIFY SCREEN.
  ENDLOOP.
ENDMODULE.                 " INITIALIZE_1280  OUTPUT
*&---------------------------------------------------------------------*
*&      Module  INITIALIZE_1260  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE initialize_1260 OUTPUT.

  PERFORM fill_icons_1260.

  PERFORM toggle_1260.

ENDMODULE.                 " INITIALIZE_1260  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  IMPORT_DATA_1250  OUTPUT
*&---------------------------------------------------------------------*
MODULE import_data_1250 OUTPUT.

  IMPORT addons TO g_addons FROM MEMORY ID 'FKKMADADDONS'.
  fkkma_dynp_1250-xdpro = g_addons-xdpro.

ENDMODULE.                 " IMPORT_DATA_1250  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  INITIALIZE_1250  OUTPUT
*&---------------------------------------------------------------------*
MODULE initialize_1250 OUTPUT.

  CALL FUNCTION 'FKK_AKTIV2_WMODE_GET'
    IMPORTING
      e_wmode = h_wmode.

  IF h_wmode = '03'.
    LOOP AT SCREEN.
      CHECK screen-group1 EQ 'IO'.
      screen-input = 0.
      MODIFY SCREEN.
    ENDLOOP.
  ENDIF.

ENDMODULE.                 " INITIALIZE_1250  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  IMPORT_DATA_1290  OUTPUT
*&---------------------------------------------------------------------*
MODULE import_data_1290 OUTPUT.

  IMPORT addons TO g_addons FROM MEMORY ID 'FKKMADADDONS'.
  fkkma_dynp_1290-todat = g_addons-todat.

ENDMODULE.                 " IMPORT_DATA_1290  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  INITIALIZE_1290  OUTPUT
*&---------------------------------------------------------------------*
MODULE initialize_1290 OUTPUT.

  PERFORM toggle_1290.

ENDMODULE.                 " INITIALIZE_1290  OUTPUT
*&---------------------------------------------------------------------*
*&      Module  text_get_1260  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE text_get_1260 OUTPUT.

  IF NOT fkkma_dynp_1260-ausfv IS INITIAL.
    CALL FUNCTION 'FKK_DB_TFK048CT_SINGLE'
      EXPORTING
        i_aktyp   = 'MAHN'
        i_ausfv   = fkkma_dynp_1260-ausfv
      IMPORTING
        e_txt50   = fkkma_dynp_1260-ausfvtext
      EXCEPTIONS
        not_found = 1
        OTHERS    = 2.

    IF sy-subrc <> 0.
      CLEAR fkkma_dynp_1260-ausfvtext.
    ENDIF.

  ELSE.
    CLEAR fkkma_dynp_1260-ausfvtext.
  ENDIF.

ENDMODULE.                 " text_get_1260  OUTPUT
*&---------------------------------------------------------------------*
*&      Module  IMPORT_DATA_1300  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE import_data_1300 OUTPUT.
  IMPORT addons TO g_addons FROM MEMORY ID 'FKKMADADDONS'.

  MOVE g_addons-actbrftrace TO fkkma_0300-actbrftrace.
  MOVE g_addons-expdays     TO fkkma_0300-expdays.
ENDMODULE.                 " IMPORT_DATA_1300  OUTPUT
*&---------------------------------------------------------------------*
*&      Module  INITIALIZE_1300  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE initialize_1300 OUTPUT.
  DATA: lv_run_status   TYPE char1,
        lv_status_saved TYPE char1,
        lv_dunning_mode TYPE cm_dp_kk.

  CALL FUNCTION 'FKK_AKTIV2_WMODE_GET'
    IMPORTING
      e_wmode = h_wmode.

  IF h_wmode = '03'.
    LOOP AT SCREEN.
      CHECK screen-group1 EQ 'IO'.
      screen-input = 0.
      MODIFY SCREEN.
    ENDLOOP.
  ENDIF.

  IMPORT basics TO g_basics FROM MEMORY ID 'FKKMADBASICS'.
  IF sy-subrc IS INITIAL.
    CALL FUNCTION 'FKK_AKTIV2_RUN_STATUS_GET'
      EXPORTING
        i_basics     = g_basics
      IMPORTING
        e_run_status = lv_run_status
        e_saved      = lv_status_saved.

    IF lv_run_status IS INITIAL OR g_addons-actbrftrace IS INITIAL.
      LOOP AT SCREEN.
        CHECK screen-name EQ 'TRACE'.
        screen-active = 0.
        MODIFY SCREEN.
      ENDLOOP.
    ENDIF.

    IF lv_status_saved        IS INITIAL AND
       fkkma_0300-expdays     IS INITIAL AND
       fkkma_0300-actbrftrace IS INITIAL.
      MOVE 30 TO fkkma_0300-expdays.
    ENDIF.

    CALL FUNCTION 'FKK_DP_OR_CM_DUNNING'
      EXPORTING
        irt_bukrs  = g_basics-ranges-r_bukrs
      IMPORTING
        e_dp_or_cm = lv_dunning_mode.
    IF lv_dunning_mode EQ '1'.
*     If no company code with dunning by collection strategy in selection parameters
*     or no company codes specified and no dunning by collection strategy in this client
      LOOP AT SCREEN.
        screen-active = 0.
        MODIFY SCREEN.
      ENDLOOP.
    ENDIF.
  ENDIF.
ENDMODULE.                 " INITIALIZE_1300  OUTPUT
