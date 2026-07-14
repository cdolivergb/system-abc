FUNCTION fkk_reverse_corr_dunning_data.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_LAUFD) LIKE  DFKKCOMA-LAUFD
*"     REFERENCE(I_LAUFI) LIKE  DFKKCOMA-LAUFI
*"     REFERENCE(I_COKEY) LIKE  DFKKCOMA-COKEY
*"  EXCEPTIONS
*"      NOT_FOUND
*"----------------------------------------------------------------------

  DATA l_dfkkcoma TYPE dfkkcoma_key.

* Build Dunning item with
  l_dfkkcoma-laufd = i_laufd.
  l_dfkkcoma-laufi = i_laufi.
  l_dfkkcoma-cokey = i_cokey.
  APPEND l_dfkkcoma TO gt_dfkkcoma_to_be_reversed.

  PERFORM commit_set_xmsto ON COMMIT.

ENDFUNCTION.

*&--------------------------------------------------------------------*
*&      Form  commit_set_xmsto
*&--------------------------------------------------------------------*
FORM commit_set_xmsto.

  FIELD-SYMBOLS <wa_coma> TYPE dfkkcoma_key.

  LOOP AT gt_dfkkcoma_to_be_reversed ASSIGNING <wa_coma>.
    UPDATE dfkkcoma SET xmsto = 'X'
                  WHERE laufd = <wa_coma>-laufd
                    AND laufi = <wa_coma>-laufi
                    AND cokey = <wa_coma>-cokey.
*   Do NOT check whether the update was successful
    IF 0 = 1.
      RAISE not_found.   " is never raised!
    ENDIF.
  ENDLOOP.

  REFRESH gt_dfkkcoma_to_be_reversed.

ENDFORM.                    "commit_set_xmsto
