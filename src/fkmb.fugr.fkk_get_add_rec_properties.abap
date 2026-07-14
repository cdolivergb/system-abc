FUNCTION fkk_get_add_rec_properties.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_APPLK) TYPE  APPLK_KK
*"     REFERENCE(I_OPBUK) TYPE  OPBUK_KK
*"     REFERENCE(I_HVORG) TYPE  HVORG_KK
*"     REFERENCE(I_TVORG) TYPE  TVORG_KK
*"  EXPORTING
*"     REFERENCE(E_INTER) TYPE  TFK058A-INTER
*"     REFERENCE(E_CDUNN) TYPE  TFK058A-CDUNN
*"     REFERENCE(E_PDUNN) TYPE  TFK058A-PDUNN
*"     REFERENCE(E_IKEY) TYPE  TFK058A-IKEY
*"     REFERENCE(E_SETDL) TYPE  TFK058A-SETDL
*"  EXCEPTIONS
*"      TRANSACTION_NOT_FOUND
*"      ADD_REC_RULE_NOT_DEFINED
*"----------------------------------------------------------------------

* Assumption: The value I_APPLK does not change during existence of
* global memory

  STATICS no_rladdr_used TYPE xfeld.
  DATA l_tfk058a TYPE tfk058a.
  DATA l_rladdr TYPE rladdr_kk.

* Check whether TFKTVO has been read before
  CLEAR gt_tfktvo_rladdr.
  READ TABLE gt_tfktvo_rladdr WITH KEY applk = i_applk.
  IF sy-subrc = 4.
    IF no_rladdr_used = 'X'.
*     Simplest case: there are no additional receivables defined.
*     No item is regarded as an additional receivable:
*     1. Item may be calculated interest for
      e_inter = 'X'.
*     2. Item may trigger dunning notice
      e_cdunn = 'X'.
*     3. Item may be included in dunning sum
      e_pdunn = 'X'.
*     4. No special interest key exists
      CLEAR e_ikey.
*     4. Dunning level is taken from the items own dunning history
      e_setdl = ' '.
      EXIT.             " Exit from function module
    ENDIF.
    SELECT * FROM tfktvo INTO TABLE gt_tfktvo_rladdr
                          WHERE applk = i_applk
                          AND   rladdr <> space.
    IF sy-subrc = 4.
      no_rladdr_used = 'X'.
*     Comments see above
      e_inter = 'X'.
      e_cdunn = 'X'.
      e_pdunn = 'X'.
      CLEAR e_ikey.
      e_setdl = ' '.
      EXIT.           " Exit from function module
    ELSE.
      CLEAR no_rladdr_used.
    ENDIF.
  ENDIF.

* Get the key for additional receivable rule
  READ TABLE gt_tfktvo_rladdr WITH KEY applk = i_applk
                                       hvorg = i_hvorg
                                       tvorg = i_tvorg.
  IF sy-subrc = 4.
*   We have a transaction HVORG/TVORG which is not an
*   additional receivable. => Set default values.
    E_INTER = 'X'.
    e_cdunn = 'X'.
    e_pdunn = 'X'.
    CLEAR e_ikey.
    e_setdl = ' '.
    EXIT.           " Exit from function module
  ELSEIF gt_tfktvo_rladdr-rladdr IS INITIAL.
*   should not happen because ONLY and ALL table entries with
*   non-initial rladdr should have been read
    MESSAGE e308(>3) WITH 'FKK_GET_ADD_REC_PROPERTIES'
                          'TRANSACTION_NOT_FOUND'
                          RAISING transaction_not_found.
  ENDIF.
  l_rladdr = gt_tfktvo_rladdr-rladdr.

  SELECT SINGLE * FROM tfk058a INTO l_tfk058a
                      WHERE rladdr = l_rladdr
                      AND opbuk = i_opbuk.
  IF sy-subrc = 4.
*   Take default value SPACE for opbuk
    SELECT SINGLE * FROM tfk058a INTO l_tfk058a
                         WHERE rladdr = l_rladdr
                         AND opbuk = space.
    IF sy-subrc = 4.
      MESSAGE e412(>3) WITH l_rladdr i_opbuk i_hvorg i_tvorg
              raising ADD_REC_RULE_NOT_DEFINED.
*      PERFORM message_append USING '>3' 'E' '412'
*                 l_rladdr i_opbuk
*                 i_hvorg i_tvorg '2'.
*     Comments see above
      e_inter = 'X'.
      e_cdunn = 'X'.
      e_pdunn = 'X'.
      CLEAR e_ikey.
      e_setdl = ' '.
      EXIT.           " Exit from function module
    ELSE.
*     Properties found successfully.
*     Return the values as defined in additional receivable rule:
      e_inter = l_tfk058a-inter.
      e_cdunn = l_tfk058a-cdunn.
      e_pdunn = l_tfk058a-pdunn.
      e_ikey  = l_tfk058a-ikey.
      e_setdl = l_tfk058a-setdl.
    ENDIF.
  ELSE.
*   Properties found successfully.
*   Return the values as defined in additional receivable rule:
    e_inter = l_tfk058a-inter.
    e_cdunn = l_tfk058a-cdunn.
    e_pdunn = l_tfk058a-pdunn.
    e_ikey  = l_tfk058a-ikey.
    e_setdl = l_tfk058a-setdl.
  ENDIF.

ENDFUNCTION.
