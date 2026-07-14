FUNCTION fkk_account_get_bank_id.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(X_GPART) LIKE  FKKVKP-GPART OPTIONAL
*"     REFERENCE(X_VKONT) LIKE  FKKVKP-VKONT OPTIONAL
*"     REFERENCE(X_FKKVKP) LIKE  FKKVKP STRUCTURE  FKKVKP OPTIONAL
*"     REFERENCE(X_DATUM) LIKE  SY-DATUM DEFAULT SY-DATUM
*"     REFERENCE(X_MASS_ACCESS) LIKE  BOOLE-BOOLE OPTIONAL
*"  EXPORTING
*"     REFERENCE(Y_EBVTY) LIKE  FKKVKP-EBVTY
*"     REFERENCE(Y_CCARD_ID) LIKE  FKKVKP-CCARD_ID
*"     REFERENCE(Y_EZASP) LIKE  FKKVKP-EZASP
*"     REFERENCE(Y_EZAWE) LIKE  FKKVKP-EZAWE
*"     REFERENCE(Y_XCASH) TYPE  XCASH_KK
*"     REFERENCE(Y_XVERR) LIKE  TFK042Z-XVERR
*"  EXCEPTIONS
*"      FAULT
*"----------------------------------------------------------------------

  DATA ls_structure LIKE dfkkop.
  DATA et_locks LIKE dfkklocks OCCURS 0 WITH HEADER LINE.
  DATA h_fkk042z LIKE fkk042z.
  DATA l_fkkvkp TYPE fkkvkp.
  DATA l_mass_access TYPE boole-boole.
  DATA l_save_gpart TYPE fkkvkp-gpart.
  DATA l_save_vkont TYPE fkkvkp-vkont.

  IF x_fkkvkp-vkont IS INITIAL.
    CALL FUNCTION 'FKK_ACCOUNT_READ'
      EXPORTING
        i_vkont      = x_vkont
        i_gpart      = x_gpart
        i_only_gpart = 'X'
      IMPORTING
        e_fkkvkp     = l_fkkvkp
      EXCEPTIONS
        not_found    = 1
        foreign_lock = 2
        OTHERS       = 3.
    IF sy-subrc NE 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno  WITH
        sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 RAISING fault.
    ENDIF.
  ELSE.
    l_fkkvkp = x_fkkvkp.
  ENDIF.

* Remember the business partner and the contract account because
* the content of l_fkkvkp may be changed below:
  l_save_gpart = l_fkkvkp-gpart.
  l_save_vkont = l_fkkvkp-vkont.

* Ist abweichender Regulierer gesetzt, sind Bankdaten dort abgelegt
  IF NOT l_fkkvkp-vkonv IS INITIAL.
*   Wir haben ein anderes Vertragskonto, über das reguliert wird
*   Massenzugriff fuer Sperren ist nicht möglich, da die interne
*   Tabelle von FKK_S_LOCK_GET durcheinanderkommen würde.
    CLEAR l_mass_access.
    IF l_fkkvkp-gparv IS INITIAL OR l_fkkvkp-gparv = l_fkkvkp-gpart.
*     Es ist ein Vertragskonto des selben Geschaeftspartners
      CALL FUNCTION 'FKK_ACCOUNT_READ'
        EXPORTING
          i_vkont      = l_fkkvkp-vkonv
          i_gpart      = l_fkkvkp-gpart
          i_only_gpart = 'X'
        IMPORTING
          e_fkkvkp     = l_fkkvkp
        EXCEPTIONS
          not_found    = 1
          foreign_lock = 2
          OTHERS       = 3.
      IF sy-subrc NE 0.
        MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno  WITH
          sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 RAISING fault.
      ENDIF.
    ELSE.
*     Es ist ein Vertragskonto eines anderen Geschaeftspartners
      CALL FUNCTION 'FKK_ACCOUNT_READ'
        EXPORTING
          i_vkont      = l_fkkvkp-vkonv
          i_gpart      = l_fkkvkp-gparv
          i_only_gpart = 'X'
        IMPORTING
          e_fkkvkp     = l_fkkvkp
        EXCEPTIONS
          not_found    = 1
          foreign_lock = 2
          OTHERS       = 3.
      IF sy-subrc NE 0.
        MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno  WITH
          sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 RAISING fault.
      ENDIF.
    ENDIF.
  ELSE.
    l_mass_access = x_mass_access.
  ENDIF.

* Payment locks are relevant for both the original contract acccount
* and the regulating contract acccount.
* First the original one:
  ls_structure-gpart = l_save_gpart.
  ls_structure-vkont = l_save_vkont.
* Mass access is okay only for original contract account
  CALL FUNCTION 'FKK_S_LOCK_GET'
    EXPORTING
      i_keystructure          = ls_structure
      i_lotyp                 = gc_lotyp_partner_account
      i_proid                 = gc_proid_inc_pay
      i_lockdate              = x_datum
      i_x_mass_access         = x_mass_access " !!!
      i_x_dependant_locktypes = space
    TABLES
      et_locks                = et_locks.
  READ TABLE et_locks INDEX 1.
  IF sy-subrc = 0.
    y_ezasp = et_locks-lockr.
  ELSE.
    CLEAR y_ezasp.
  ENDIF.
* Secondly the regulating contract account (if different):
* (It is enough if we have already found a payment lock.)
  IF ( l_save_gpart <> l_fkkvkp-gpart OR
       l_save_vkont <> l_fkkvkp-vkont    )    AND
       y_ezasp IS INITIAL.
    ls_structure-gpart = l_fkkvkp-gpart.
    ls_structure-vkont = l_fkkvkp-vkont.
    CALL FUNCTION 'FKK_S_LOCK_GET'
      EXPORTING
        i_keystructure          = ls_structure
        i_lotyp                 = gc_lotyp_partner_account
        i_proid                 = gc_proid_inc_pay
        i_lockdate              = x_datum
        i_x_mass_access         = l_mass_access " !!!
        i_x_dependant_locktypes = space
      TABLES
        et_locks                = et_locks.
    READ TABLE et_locks INDEX 1.
    IF sy-subrc = 0.
      y_ezasp = et_locks-lockr.
    ELSE.
      CLEAR y_ezasp.
    ENDIF.
  ENDIF.

* Wenn Eingangszahlweg gesetzt und keine Einzugssperre gesetzt ist,
* handelt es sich um einen Abbucher:
  IF NOT     l_fkkvkp-ezawe IS INITIAL
      AND  l_fkkvkp-ezasp IS INITIAL " old concept, field no more used
        AND  y_ezasp IS INITIAL.
*   Account has incoming payment method which is not locked
    y_xcash = space.  " Bedeutung: 'Zahlung kann eingezogen werden'
  ELSE.
    y_xcash = 'X'.    " Bedeutung: 'Kunde zahlt selber'
  ENDIF.

* in case of realtime payment we have to check if the payment method is a RTP
* payment method. If yes, this is self payer scenario and dunning should be possible
* (change Y_XCASH from SPACE to X in case of RTP)
  statics: ls_tfk001b type tfk001b.
  data:    lv_pybuk   type pybuk_kk.
* ...determine TFK001B-XRTPA, if we have an incoming payment method and no payment lock
  if y_xcash eq space.
    CALL FUNCTION 'FKK_OPBUK_CHECK'
      EXPORTING
        I_OPBUK       = l_fkkvkp-opbuk
      IMPORTING
        E_PYBUK       = lv_pybuk.
    if ls_tfk001b-bukrs ne lv_pybuk.
      CALL FUNCTION 'FKK_COMP_CODE_DATA'
        EXPORTING
          I_BUKRS     = lv_pybuk
        IMPORTING
          E_TFK001B   = ls_tfk001b.
    endif.
  endif.

  y_ebvty = l_fkkvkp-ebvty.
  y_ccard_id = l_fkkvkp-ccard_id.
  y_ezawe = l_fkkvkp-ezawe.

  IF y_xverr IS REQUESTED
  or ls_tfk001b-xrtpa ne space.                      "check payment method: is it RTP?
    IF l_fkkvkp-ezawe IS INITIAL.
      CLEAR y_xverr.
    ELSE.
      CALL FUNCTION 'FKK_PAYMENT_METHOD_READ'
           EXPORTING
                i_opbuk              = l_fkkvkp-opbuk
*             I_LAND1              =
                i_pymet              = l_fkkvkp-ezawe
*             I_APPLK              =
           IMPORTING
                e_fkk042z            = h_fkk042z
           EXCEPTIONS
                OTHERS               = 5
                .
      IF sy-subrc <> 0.
        MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
               WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 RAISING fault.
      ENDIF.
      y_xverr = h_fkk042z-xverr.
      if h_fkk042z-rtpty ne space.                    "it is RTP => set self payer flag TRUE
        y_xcash = 'X'.
      endif.
    ENDIF.
  ENDIF.

ENDFUNCTION.
