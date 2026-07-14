FUNCTION fkk_sample_0350.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(X_AKTYP) TYPE  AKTYP_KK OPTIONAL
*"     REFERENCE(X_RESKY) TYPE  RESKY_KK OPTIONAL
*"     REFERENCE(X_RESOB) TYPE  RESOB_KK OPTIONAL
*"     REFERENCE(CT_FBSTAB_0351) TYPE  TFKFBC_T OPTIONAL
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"      T_FKKMAKT STRUCTURE  FKKMAKT
*"      T_FKKMACTIVITIES STRUCTURE  FKKMACTIVITIES OPTIONAL
*"      T_FKKMAREDUCT STRUCTURE  FKKMAREDUCT OPTIONAL
*"      T_FKKOP STRUCTURE  FKKOP
*"      T_FKKOPK STRUCTURE  FKKOPK
*"      T_FIMSG STRUCTURE  FIMSG
*"  CHANGING
*"     REFERENCE(C_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     REFERENCE(C_FKKKO) LIKE  FKKKO STRUCTURE  FKKKO
*"----------------------------------------------------------------------

* Declaration
  DATA: h_tfk047l LIKE tfk047l,
        t_tfk047m LIKE tfk047m OCCURS 10 WITH HEADER LINE.
  DATA: lt_fkkmakt        TYPE TABLE OF fkkmakt,
        lt_fkkmactivities TYPE TABLE OF fkkmactivities.

  DATA: lt_fimsg_0351  TYPE fkk_tab_corr_fimsg,
        wa_fbstab_0351 TYPE tfkfbc,
        wa_fkkmakt     TYPE fkkmakt.

  DATA: max_akzae   TYPE akzae_kk,
        l_add_lines TYPE xfeld.


* Event 0351 only for dunning procedure/ dunning level
  IF      c_fkkmako-step IS INITIAL AND
      NOT ct_fbstab_0351 IS INITIAL.
*   Determine the dunning activities
    CALL FUNCTION 'FKK_GET_TFK047'
      EXPORTING
        i_mahnv     = c_fkkmako-mahnv
        i_mahns     = c_fkkmako-mahns
        i_mabtr     = c_fkkmako-msalm
        i_waers     = c_fkkmako-waers
        i_bonit     = c_fkkmako-bonit
        i_actyp     = '01'
      TABLES
        t_tfk047m   = t_tfk047m
      EXCEPTIONS
        no_tfk047b  = 1
        param_error = 2
        OTHERS      = 3.
    IF sy-subrc <> 0.
      PERFORM log_symsg USING space CHANGING t_fimsg. APPEND t_fimsg.
      EXIT.
    ENDIF.

*   Process dunning activities
    LOOP AT ct_fbstab_0351 INTO wa_fbstab_0351.
      CLEAR lt_fimsg_0351.
      CALL FUNCTION wa_fbstab_0351-funcc
        EXPORTING
          i_fkkmako  = c_fkkmako
        IMPORTING
          et_fimsg   = lt_fimsg_0351
        CHANGING
          ct_tfk047m = t_tfk047m[].
*     Messages from event 0351
      LOOP AT lt_fimsg_0351 INTO t_fimsg.
        APPEND t_fimsg.
      ENDLOOP.
    ENDLOOP.
    SET EXTENDED CHECK OFF.
*   Where-used list
    IF 0 = 1. CALL FUNCTION 'FKK_SAMPLE_0351'. ENDIF.
    SET EXTENDED CHECK ON.

*   Dunning activities added or deleted?
    LOOP AT t_fkkmactivities.
      IF max_akzae < t_fkkmactivities-akzae.
        MOVE t_fkkmactivities-akzae TO max_akzae.
      ENDIF.
      READ TABLE t_tfk047m WITH KEY ackey = t_fkkmactivities-ackey.
      IF NOT sy-subrc IS INITIAL.
        MOVE '2' TO t_fkkmactivities-status.
        MODIFY t_fkkmactivities.
      ENDIF.
    ENDLOOP.

    LOOP AT t_tfk047m.
      READ TABLE t_fkkmactivities WITH KEY ackey = t_tfk047m-ackey.
      IF NOT sy-subrc IS INITIAL.
        max_akzae = max_akzae + 1.
        MOVE: c_fkkmako-laufd TO t_fkkmactivities-laufd,
              c_fkkmako-laufi TO t_fkkmactivities-laufi,
              c_fkkmako-gpart TO t_fkkmactivities-gpart,
              c_fkkmako-vkont TO t_fkkmactivities-vkont,
              c_fkkmako-mazae TO t_fkkmactivities-mazae,
              max_akzae       TO t_fkkmactivities-akzae,
              t_tfk047m-ackey TO t_fkkmactivities-ackey,
              '1'             TO t_fkkmactivities-status.
        APPEND t_fkkmactivities.
      ENDIF.
    ENDLOOP.

  ELSE.
    LOOP AT t_fkkmactivities.
      IF max_akzae < t_fkkmactivities-akzae.
        MOVE t_fkkmactivities-akzae TO max_akzae.
      ENDIF.
    ENDLOOP.
  ENDIF.


* Execute the activities
  LOOP AT t_fkkmactivities WHERE NOT status EQ '2'.
*   Determine dunning FB
    CALL FUNCTION 'FKK_GET_TFK047L'
      EXPORTING
        i_ackey   = t_fkkmactivities-ackey
      IMPORTING
        e_tfk047l = h_tfk047l
      EXCEPTIONS
        not_found = 1
        no_fb     = 2
        OTHERS    = 3.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ELSE.
      CALL FUNCTION h_tfk047l-actfb
        EXPORTING
          i_tfk047l        = h_tfk047l
          i_fkkmactivities = t_fkkmactivities "header line with activity in process
        TABLES
          t_fkkmaze        = t_fkkmaze
          t_fkkmakt        = lt_fkkmakt       "dunning activity fills this table
          t_fkkmareduct    = t_fkkmareduct
          t_fkkop          = t_fkkop
          t_fkkopk         = t_fkkopk
          t_fimsg          = t_fimsg
          t_tfk047m        = t_tfk047m
        CHANGING
          c_fkkmako        = c_fkkmako
          c_fkkko          = c_fkkko
        EXCEPTIONS
          OTHERS           = 0.
*       Error handling works by
*             EXCEPTIONS ERROR_MESSAGE = 1
*       at the point where FKK_SAMPLE_0350 is called.
    ENDIF.

*--fill form bundle number for dunning charge
      FIELD-SYMBOLS : <fbnum_1> TYPE any,
                      <fbnum_2> TYPE any.
      DATA : flg_active TYPE flag.
      CALL FUNCTION 'FKK_CHECK_SWITCH_ACTIVE'
        EXPORTING
          i_switch = 'PSCD_TRM_CC_1'
        IMPORTING
          e_active = flg_active.
      IF flg_active EQ abap_true.
        READ TABLE t_fkkmaze INDEX 1.
        ASSIGN COMPONENT 'FBNUM' OF STRUCTURE t_fkkmaze TO <fbnum_1>.
        IF sy-subrc IS INITIAL
          AND <fbnum_1> IS NOT INITIAL.
          LOOP AT t_fkkop.
            ASSIGN COMPONENT 'FBNUM' OF STRUCTURE t_fkkop TO <fbnum_2>.
            IF sy-subrc IS INITIAL.
              <fbnum_2> = <fbnum_1>.
              MODIFY t_fkkop.
            ENDIF.
          ENDLOOP.
        ENDIF.
      ENDIF.

    LOOP AT lt_fkkmakt INTO wa_fkkmakt.
      IF l_add_lines IS INITIAL.
*       First line. AKZAE must be the same as in t_fkkmactivities.
        MOVE t_fkkmactivities-akzae TO wa_fkkmakt-akzae.
        MOVE 'X' TO l_add_lines.
      ELSE.
*       More than one lt_fkkmakt line
        max_akzae = max_akzae + 1.
        MOVE: max_akzae TO wa_fkkmakt-akzae,
              max_akzae TO t_fkkmactivities-akzae.
*       Additional lines for t_fkkmactivities.
        APPEND t_fkkmactivities TO lt_fkkmactivities.
      ENDIF.
      APPEND wa_fkkmakt TO t_fkkmakt.
    ENDLOOP.

    CLEAR: lt_fkkmakt, wa_fkkmakt, l_add_lines.
  ENDLOOP.

  APPEND LINES OF lt_fkkmactivities TO t_fkkmactivities.


* Log error in case of no activities (empty loop)
* Only possible if dunning activities changed (event 0351). Only dunning with MAHNV.
  IF sy-subrc <> 0.
    MESSAGE e237(>3) WITH c_fkkmako-mahnv c_fkkmako-mahns.
  ENDIF.

ENDFUNCTION.
