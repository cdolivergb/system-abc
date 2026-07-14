FUNCTION fkk_sample_0395_tel_item.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"  TABLES
*"      IT_FKKMAZE STRUCTURE  FKKMAZE
*"----------------------------------------------------------------------

  DATA: lt_fkkmakt LIKE fkkmakt OCCURS 0 WITH HEADER LINE.
  CONSTANTS: con_tel_list TYPE tabname VALUE 'DFKKCFDUNTEL'.
  DATA l_fkkcfduntel_key TYPE fkkcfduntel_key.

* Get all activity entries which created an entry in the telephone list
  SELECT * FROM fkkmakt INTO TABLE lt_fkkmakt
                                       WHERE laufi = i_fkkmako-laufi
                                       AND   laufd = i_fkkmako-laufd
                                       AND   gpart = i_fkkmako-gpart
                                       AND   vkont = i_fkkmako-vkont
                                       AND   mazae = i_fkkmako-mazae
                                       AND   tabname = con_tel_list.
  LOOP AT lt_fkkmakt.
*   Put the content (important is only the key) into the correct struc
*   (Two steps in order to be unicode-compatible!)
    MOVE lt_fkkmakt-tabkey TO l_fkkcfduntel_key.
    MOVE-CORRESPONDING l_fkkcfduntel_key TO gt_dutl_delete.
*   Keep this entry in global memory
    APPEND gt_dutl_delete.
    PERFORM delete_dfkkcfduntel_entries ON COMMIT.
  ENDLOOP.


ENDFUNCTION.

*&---------------------------------------------------------------------*
*&      Form  delete_dfkkcfduntel_entries
*&---------------------------------------------------------------------*
FORM delete_dfkkcfduntel_entries.

  DELETE dfkkcfduntel FROM TABLE gt_dutl_delete.
  REFRESH gt_dutl_delete.

ENDFORM.                    " delete_dfkkcfduntel_entries
