FUNCTION fkk_get_dunning_charges.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  TABLES
*"      T_FIMSG STRUCTURE  FIMSG OPTIONAL
*"  CHANGING
*"     REFERENCE(C_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"----------------------------------------------------------------------

* Data declaration
  DATA lt_fkkchg  LIKE fkkchg OCCURS 3 WITH HEADER LINE.

* Get credit rating for Business partner
  CALL FUNCTION 'FKK_CALCULATE_CREDIT_RATING'
       EXPORTING
            i_gpart = c_fkkmako-gpart
            i_datum = c_fkkmako-ausdt
       IMPORTING
            e_bonit = c_fkkmako-bonit.

* Get Charge schedule
  data l_tfk047b type tfk047b.
  IF c_fkkmako-chgid IS INITIAL.
    PERFORM READ_TFK047B USING c_fkkmako-mahnv
                               c_fkkmako-mahns
                         changing l_tfk047b.
*    SELECT SINGLE * FROM tfk047b
*            WHERE mahnv = c_fkkmako-mahnv
*              AND mahns = c_fkkmako-mahns.
    IF sy-subrc = 4.
      MESSAGE e213(>3) WITH c_fkkmako-mahnv c_fkkmako-mahns.
    ELSE.
      c_fkkmako-chgid = l_tfk047b-chgid.
    ENDIF.
  ENDIF.

  REFRESH lt_fkkchg.
  CALL FUNCTION 'FKK_CALC_CHARGES'
       EXPORTING
            i_waers       = c_fkkmako-waers
            i_betrw       = c_fkkmako-msalm
            i_bonit       = c_fkkmako-bonit
            i_chgid       = c_fkkmako-chgid
       TABLES
            t_fkkchg      = lt_fkkchg
       EXCEPTIONS
            error_message = 1.
  IF sy-subrc = 1.
    PERFORM message_append USING sy-msgid sy-msgty sy-msgno
                         sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
                         '1'.
    mac_appl_log_msg sy-msgty sy-msgid sy-msgno
                         sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
                         '1' space.
    PERFORM message_append USING '>3' 'S' '340'
                         c_fkkmako-gpart space space space
                         space.
    mac_appl_log_msg 'S' '>3' '340'
                         c_fkkmako-gpart space space space
                         '4' space.
    IF 1 = 0. MESSAGE s340(>3). ENDIF.   " Verwendungsnachweis
    EXIT.
  ELSE.
*   Write all available changes into the dunning header
*   First Charge
    READ TABLE lt_fkkchg INDEX 1.
    IF sy-subrc = 0.
      c_fkkmako-mge1m = lt_fkkchg-betrg.
      c_fkkmako-mg1ty = lt_fkkchg-chgty.
*     Second Charge
      READ TABLE lt_fkkchg INDEX 2.
      IF sy-subrc = 0.
        c_fkkmako-mge2m = lt_fkkchg-betrg.
        c_fkkmako-mg2ty = lt_fkkchg-chgty.
*       Third Charge
        READ TABLE lt_fkkchg INDEX 3.
        IF sy-subrc = 0.
          c_fkkmako-mge3m = lt_fkkchg-betrg.
          c_fkkmako-mg3ty = lt_fkkchg-chgty.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.

ENDFUNCTION.
