FUNCTION fkk_sample_0395_delete_cc .
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"  TABLES
*"      IT_FKKMAZE STRUCTURE  FKKMAZE
*"----------------------------------------------------------------------

  DATA lt_dfkkcoh LIKE dfkkcoh OCCURS 10000 WITH HEADER LINE.

* Get all correspondence headers belonging to the dunning header:
* (Function module FKK_DUNNING_2_CONTAINER put the counter MAZAE
* into the field DFKKCOH-DATA1)
  SELECT * FROM dfkkcoh INTO TABLE lt_dfkkcoh
                  WHERE cotyp = '0003'          AND
                        laufd = i_fkkmako-laufd AND
                        laufi = i_fkkmako-laufi AND
                        org_gpart = I_fkkmako-gpart and
                        vkont = i_fkkmako-vkont and
                        data1 = i_fkkmako-mazae and
                        copri = '00000000'.    " only not printed!
* If no valid correspondence container found => nothing to do:
  check sy-subrc = 0.

* Fill global internal tables
  LOOP AT lt_dfkkcoh.
    append lt_dfkkcoh to gt_dfkkcoh_to_delete.
    select single * from dfkkcohi  into gt_dfkkcohi_to_delete
                                   WHERE cotyp = lt_dfkkcoh-cotyp
                                   AND   cokey = lt_dfkkcoh-cokey.
    append gt_dfkkcohi_to_delete.
  ENDLOOP.

* Execute the deletion on COMMIT
  PERFORM delete_corresp_containers ON COMMIT.

ENDFUNCTION.

*&---------------------------------------------------------------------*
*&      Form  delete_corresp_containers
*&---------------------------------------------------------------------*
FORM delete_corresp_containers.

  DELETE dfkkcoh  FROM TABLE gt_dfkkcoh_to_delete.
  DELETE dfkkcohi FROM TABLE gt_dfkkcohi_to_delete.
  REFRESH gt_dfkkcoh_to_delete.
  REFRESH gt_dfkkcohi_to_delete.

ENDFORM.                    " delete_corresp_containers
