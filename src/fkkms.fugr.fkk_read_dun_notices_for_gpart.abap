FUNCTION fkk_read_dun_notices_for_gpart.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_GPART) TYPE  GPART_KK
*"     REFERENCE(I_CANCELLED_ALSO) TYPE  XFELD DEFAULT SPACE
*"     REFERENCE(I_DUNNING_PROPOSAL_ALSO) TYPE  XFELD DEFAULT SPACE
*"     REFERENCE(I_MIN_AUSDT) TYPE  AUSDT_KK DEFAULT '00010101'
*"  EXPORTING
*"     REFERENCE(ET_DUNNING_DATA) TYPE  FKK_DUNNING_DATA_T
*"  EXCEPTIONS
*"      NOT_FOUND
*"      NO_AUTHORIZATION
*"----------------------------------------------------------------------

  DATA lt_fkkmako TYPE fkkmako_t.
  DATA wa_dunning_data TYPE fkk_dunning_data.
  FIELD-SYMBOLS <mako> TYPE fkkmako.                        "#EC ENHOK

  CALL FUNCTION 'FKK_READ_DUNNING_HISTORY'
    EXPORTING
      gpart          = i_gpart
      cancelled_also = i_cancelled_also
      headers_only   = 'X'
      i_min_ausdt    = i_min_ausdt
    TABLES
      i_fkkmako      = lt_fkkmako
    EXCEPTIONS
      not_found      = 1
      OTHERS         = 2.
  IF sy-subrc <> 0.
    MESSAGE e045(>w) WITH i_gpart RAISING not_found.
  ENDIF.

  IF i_dunning_proposal_also = space.
* Drop the entries from non-executed dunning notices:
    LOOP AT lt_fkkmako TRANSPORTING NO FIELDS WHERE mdrkd = '00000000'.
      DELETE lt_fkkmako.
    ENDLOOP.
  ENDIF.

  DATA l_no_authorization TYPE boole-boole.
  DATA lt_fkkmako_plus TYPE TABLE OF fkkmako_plus.
  MOVE lt_fkkmako[] TO lt_fkkmako_plus[]. " Hintere Felder bleiben leer
  CALL FUNCTION 'FKK_DUNNING_HISTORY_AUTH_CHECK'
    IMPORTING
      e_x_lines_dropped = l_no_authorization
    TABLES
      ct_fkkmako        = lt_fkkmako_plus.
  IF l_no_authorization = 'X'.
    REFRESH et_dunning_data.
    MESSAGE e280(>3) RAISING no_authorization.
  ENDIF.

  IF LINES( lt_fkkmako ) = 0.
    MESSAGE e045(>w) WITH i_gpart RAISING not_found.
  ENDIF.

  LOOP AT lt_fkkmako ASSIGNING <mako>.
    CLEAR wa_dunning_data.
    wa_dunning_data-mako = <mako>.
    CALL FUNCTION 'FKK_READ_DUNNING_NOTICE'
      EXPORTING
        i_fkkmako         = <mako>
        i_skip_auth_check = 'X' " Authorization check already above
      IMPORTING
        e_texts           = wa_dunning_data-texts
        et_fkkmaze        = wa_dunning_data-lines
        et_fkkmactivity   = wa_dunning_data-activities
      EXCEPTIONS
        not_found         = 1
        no_lines          = 0  " put up with no lines
        no_authorization  = 0. " authorization check is skipped
    IF sy-subrc = 0.
      APPEND wa_dunning_data TO et_dunning_data.
    ELSE.
      CLEAR wa_dunning_data.
    ENDIF.
  ENDLOOP.


ENDFUNCTION.
