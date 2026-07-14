FUNCTION fkk_fetch_dunning_history.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_GPART) LIKE  FKKMAKO-GPART
*"     REFERENCE(I_VKONT) LIKE  FKKMAKO-VKONT DEFAULT SPACE
*"     REFERENCE(I_VTREF) LIKE  FKKMAKO-VTREF DEFAULT SPACE
*"     REFERENCE(I_SUBAP) TYPE  FKKMAKO-SUBAP DEFAULT SPACE
*"     REFERENCE(I_SORTED) TYPE  XFELD OPTIONAL
*"  EXPORTING
*"     REFERENCE(T_FKKMAZE_SORT) TYPE  FKKMAZE_SORT
*"  EXCEPTIONS
*"      GPART_NOT_IN_HISTORY
*"----------------------------------------------------------------------

  CALL FUNCTION 'FKK_READ_DUNNING_HISTORY'
    EXPORTING
      gpart          = i_gpart
      vkont          = i_vkont
      i_vtref        = i_vtref
      i_subap        = i_subap
*     CANCELLED_ALSO = ' '
      display_item   = 'X'
    TABLES
      i_fkkmako      = gt_fkkmako
      i_fkkmaze      = gt_fkkmaze
    EXCEPTIONS
      not_found      = 1
      OTHERS         = 2.

  IF sy-subrc = 1.
    CLEAR: gt_fkkmako,
           gt_fkkmako[],
           gt_fkkmaze,
           gt_fkkmaze[].

    RAISE gpart_not_in_history.
  ELSEIF i_sorted = 'X'.                          "Note 2129902
    t_fkkmaze_sort[] = gt_fkkmaze[].              "Note 2129902
  ENDIF.

ENDFUNCTION.
