FUNCTION fkk_sample_0395_unlock_vkont.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"  TABLES
*"      IT_FKKMAZE STRUCTURE  FKKMAZE
*"----------------------------------------------------------------------

  DATA: con_dummy TYPE dfkklocks VALUE IS INITIAL.
  DATA: lt_fkkmakt LIKE fkkmakt OCCURS 0 WITH HEADER LINE.
  DATA: l_fkklock  TYPE dfkklocks.

* Get all activity entries which created a lock
  SELECT * from fkkmakt INTO table lt_fkkmakt
                                       WHERE laufi = i_fkkmako-laufi
                                       AND   laufd = i_fkkmako-laufd
                                       AND   gpart = i_fkkmako-gpart
                                       AND   vkont = i_fkkmako-vkont
                                       AND   mazae = i_fkkmako-mazae
                                       AND   tabname = con_lockstable.
  LOOP AT lt_fkkmakt.
*   Put lock from generic field into lock structure
    MOVE lt_fkkmakt-tabkey TO l_fkklock.
*   The following update could also be put into a form which is
*   called on COMMIT. (Then the locks would have to be collected
*   in a global table.)
    CALL FUNCTION 'FKK_DB_LOCK_UPDATE'
         EXPORTING
              i_lock        = con_dummy " non-opt but not needed here
              i_oldlock     = l_fkklock " Lock to be deleted
              i_x_lock_del  = 'X'
         EXCEPTIONS
              update_failed = 1
              OTHERS        = 2.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
             WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.
  ENDLOOP.


ENDFUNCTION.
