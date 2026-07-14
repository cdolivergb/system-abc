FUNCTION fkk_split_dunning_line .
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(IS_SPLITO) LIKE  FKKSPLITVZO STRUCTURE  FKKSPLITVZO
*"     VALUE(IV_UPDATE_TASK) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"  TABLES
*"      IT_SPLIT STRUCTURE  FKKSPLITVZ
*"  EXCEPTIONS
*"      NOT_FOUND
*"----------------------------------------------------------------------

* Modification-free activation of split function:
* The customer has to create a customer specific program
* Which has to look like the following:

* PROGRAM Z_FKK_DUNNING_SPLIT.
* FORM SPLIT_DUNNING_CHECK changing xactive type xfeld.
*   XACTIVE = 'X'.
* ENDFORM.

* Look if the split should be done:
  DATA: xactive TYPE xfeld VALUE space.
  PERFORM split_dunning_check IN PROGRAM Z_FKK_DUNNING_SPLIT
          CHANGING xactive
          IF FOUND.
  IF xactive = space.
    EXIT.
  ENDIF.

  DATA lt_fkkmaze_old TYPE fkkmaze OCCURS 0.
  DATA lt_fkkmaze_new TYPE fkkmaze OCCURS 0 WITH HEADER LINE.
* Get all relevant dunning history lines
  SELECT * FROM fkkmaze  INTO TABLE lt_fkkmaze_old
                         WHERE opbel = is_splito-opbel
                          AND opupw = is_splito-opupw
                          AND opupk = is_splito-opupk
                          AND opupz = is_splito-opupz
                          AND xmsto = space.  " no reversed dunnnings

  DESCRIBE TABLE lt_fkkmaze_old.
  CHECK sy-tfill > 0.

* -- split each dunning line
  LOOP AT lt_fkkmaze_old INTO lt_fkkmaze_new.
    PERFORM clear_amounts CHANGING lt_fkkmaze_new.
* Setze das technische Kennzeiche, damit die hinzugefuegten
* Posten mit ihrem besonderen Status erkennbar bleiben
    lt_fkkmaze_new-xmsus = 'X'.
    LOOP AT it_split WHERE opupz <> lt_fkkmaze_new-opupz.
      lt_fkkmaze_new-opupz = it_split-opupz.
      APPEND lt_fkkmaze_new.
    ENDLOOP.
  ENDLOOP.

* -- remember changed records in global table for update on commit
  APPEND LINES OF lt_fkkmaze_new TO gt_fkkmaze_update.
  PERFORM update_fkkmaze ON COMMIT.

* -- save flag 'update task' for use during perform on commit
  gv_update_task = iv_update_task.

ENDFUNCTION.

*---------------------------------------------------------------------*
*       FORM update_fkkmaze                                          *
*---------------------------------------------------------------------*
FORM update_fkkmaze.

  IF gv_update_task = 'X'.
    CALL FUNCTION 'FKK_SPLIT_DUNNING_LINES_MODIFY' IN UPDATE TASK
      TABLES
        it_fkkmaze = gt_fkkmaze_update.
  ELSE.
    CALL FUNCTION 'FKK_SPLIT_DUNNING_LINES_MODIFY'
      TABLES
        it_fkkmaze = gt_fkkmaze_update.
  ENDIF.

  CLEAR gt_fkkmaze_update.

ENDFORM.                    " update_fkkmaze

*---------------------------------------------------------------------*
*       FORM clear_amounts                                          *
*---------------------------------------------------------------------*
FORM clear_amounts CHANGING p_fkkmaze TYPE fkkmaze.

* No customer amount fields are cleared. The few customers which use
* this function are assumed to have no amount fields in their
* customer include.

  CLEAR: p_fkkmaze-mbetm,
         p_fkkmaze-mbeth,
         p_fkkmaze-mintm.

ENDFORM.                    " clear_amounts
