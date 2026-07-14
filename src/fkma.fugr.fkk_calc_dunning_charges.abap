FUNCTION fkk_calc_dunning_charges.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_WAERS) LIKE  FKKMAKO-WAERS
*"     REFERENCE(I_MSALM) LIKE  FKKMAKO-MSALM
*"     REFERENCE(I_BONIT) LIKE  TFK047I-BONIT
*"     REFERENCE(I_CHGID) LIKE  TFK047B-CHGID
*"     REFERENCE(I_CHGT1) LIKE  TFK047B-CHGT1
*"     REFERENCE(I_CHGT2) LIKE  TFK047B-CHGT2
*"     REFERENCE(I_CHGT3) LIKE  TFK047B-CHGT3
*"  EXPORTING
*"     REFERENCE(E_MGE1M) LIKE  FKKMAKO-MGE1M
*"     REFERENCE(E_MGE2M) LIKE  FKKMAKO-MGE2M
*"     REFERENCE(E_MGE3M) LIKE  FKKMAKO-MGE3M
*"     REFERENCE(E_CPOS1) TYPE  CPOST_KK
*"     REFERENCE(E_CPOS2) TYPE  CPOST_KK
*"     REFERENCE(E_CPOS3) TYPE  CPOST_KK
*"  EXCEPTIONS
*"      NOT_FOUND
*"----------------------------------------------------------------------

  IF NOT i_chgt1 IS INITIAL.
*   Berechnen der ersten Gebühr
    CALL FUNCTION 'FKK_CALC_CHARGE'
         EXPORTING
              i_waers = i_waers
              i_betrw = i_msalm
              i_bonit = i_bonit
              i_chgid = i_chgid
              i_chgty = i_chgt1
         IMPORTING
              e_betrg = e_mge1m
              e_cpost = e_cpos1
         EXCEPTIONS
              OTHERS  = 1.
    IF sy-subrc <> 0.
      MESSAGE e222(>3) WITH i_chgid i_chgt1 RAISING not_found.
    ENDIF.
*  PERFORM DETERMINE_CHARGES USING I_CHGID I_WAERS I_MSALM I_BONIT
*                                  I_CHGT1
*                            CHANGING E_MGE1M E_CPOS1.
  ENDIF.

  IF NOT i_chgt2 IS INITIAL.
*   Berechnen der zweiten Gebühr
    CALL FUNCTION 'FKK_CALC_CHARGE'
         EXPORTING
              i_waers = i_waers
              i_betrw = i_msalm
              i_bonit = i_bonit
              i_chgid = i_chgid
              i_chgty = i_chgt2
         IMPORTING
              e_betrg = e_mge2m
              e_cpost = e_cpos2
         EXCEPTIONS
              OTHERS  = 1.
    IF sy-subrc <> 0.
      MESSAGE e222(>3) WITH i_chgid i_chgt2 RAISING not_found.
    ENDIF.
*  PERFORM DETERMINE_CHARGES USING I_CHGID I_WAERS I_MSALM I_BONIT
*                                  I_CHGT2
*                            CHANGING E_MGE2M E_CPOS2.
  ENDIF.

  IF NOT i_chgt3 IS INITIAL.
*   Berechnen der dritten Gebühr
    CALL FUNCTION 'FKK_CALC_CHARGE'
         EXPORTING
              i_waers = i_waers
              i_betrw = i_msalm
              i_bonit = i_bonit
              i_chgid = i_chgid
              i_chgty = i_chgt3
         IMPORTING
              e_betrg = e_mge3m
              e_cpost = e_cpos3
         EXCEPTIONS
              OTHERS  = 1.
    IF sy-subrc <> 0.
      MESSAGE e222(>3) WITH i_chgid i_chgt3 RAISING not_found.
    ENDIF.
*  PERFORM DETERMINE_CHARGES USING I_CHGID I_WAERS I_MSALM I_BONIT
*                                  I_CHGT3
*                            CHANGING E_MGE3M E_CPOS3.
  ENDIF.

ENDFUNCTION.
