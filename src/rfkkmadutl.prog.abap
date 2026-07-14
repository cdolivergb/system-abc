REPORT rfkkmadutl .

DATA l_deleted TYPE sy-dbcnt.
DATA lrt_bukrs TYPE fkk_rt_bukrs.
DATA lr_bukrs  TYPE fkkr_bukrs.
DATA l_date TYPE datum.
DATA l_count LIKE sy-dbcnt.
CONSTANTS: con_min_days_done         TYPE i VALUE 30,   " about one month old
           con_min_days_any          TYPE i VALUE 100,  " about three months old
           con_min_default_days_done TYPE i VALUE 100,  " about 3 months
           con_min_default_days_any  TYPE i VALUE 366.  " One year old

PARAMETERS: p_stdbk  TYPE fkkmako-stdbk,
            p_dtdone TYPE dutl_done_kk OBLIGATORY,
            p_dtany  TYPE dutl_any_kk OBLIGATORY,
            p_simu   TYPE allgtest DEFAULT 'X'.


INITIALIZATION.
  p_dtdone = sy-datum - con_min_default_days_done.
  p_dtany  = sy-datum - con_min_default_days_any.

AT SELECTION-SCREEN OUTPUT.
  " check for status of destruction object assignment
  CALL FUNCTION 'FKK_CHECK_STATUS_OF_ILM_OBJECT'
    EXPORTING
      i_ilmobj = 'FI_MKKDUTL_DESTRUCTION'
      i_prog   = 'RFKKMADUTL'.

AT SELECTION-SCREEN.
  IF p_dtdone < p_dtany.
    p_dtany = p_dtdone.
  ENDIF.
* Simply restrict the two selection dates (no message)
  l_date = sy-datum - con_min_days_done.
  IF p_dtdone > l_date.
    p_dtdone = l_date.
  ENDIF.
  l_date = sy-datum - con_min_days_any.
  IF p_dtany > l_date.
    p_dtany = l_date.
  ENDIF.

START-OF-SELECTION.

  IF NOT p_stdbk IS INITIAL.
*   Authority check for deleting entries for selected company code
    AUTHORITY-CHECK OBJECT 'F_KKDUTL'
      ID 'ACTVT' FIELD '06'
      ID 'BUKRS' FIELD p_stdbk.
    IF sy-subrc NE 0.
      MESSAGE e059(>3) WITH 'F_KKDUTL' '06' p_stdbk.
      SET SCREEN 0.
      LEAVE SCREEN.
    ENDIF.
    CLEAR lr_bukrs.
    lr_bukrs-sign = 'I'.
    lr_bukrs-option = 'EQ'.
    lr_bukrs-low = p_stdbk.
    REFRESH lrt_bukrs.
    APPEND lr_bukrs TO lrt_bukrs.
  ELSE.
*   Authority check for deleting entries for all company codes
    AUTHORITY-CHECK OBJECT 'F_KKDUTL'
      ID 'ACTVT' FIELD '06'
      ID 'BUKRS' FIELD '*'.
    IF sy-subrc NE 0.
      MESSAGE e059(>3) WITH 'F_KKDUTL' '06' '*'.
      SET SCREEN 0.
      LEAVE SCREEN.
    ENDIF.
    REFRESH lrt_bukrs.
  ENDIF.

  IF p_simu = space.
*   Delete with any status
    DELETE FROM dfkkcfduntel WHERE stdbk IN lrt_bukrs AND
                              ausdt < p_dtany.
    l_deleted = sy-dbcnt.
*   Delete status done
    DELETE FROM dfkkcfduntel WHERE stdbk IN lrt_bukrs AND
                            ausdt < p_dtdone     AND
                            state = '03'.
    l_deleted = l_deleted + sy-dbcnt.
*   Delete status done (transferred)
    DELETE FROM dfkkcfduntel WHERE stdbk IN lrt_bukrs AND
                            ausdt < p_dtdone     AND
                            state = '04'.
    l_deleted = l_deleted + sy-dbcnt.

*   Do the database changes
    COMMIT WORK.
  ELSE.
*   Look how many tables entries could be deleted:
    SELECT COUNT( * ) FROM  dfkkcfduntel INTO l_count
                      WHERE ( stdbk IN lrt_bukrs AND
                              ausdt < p_dtany         ) OR
                            ( stdbk IN lrt_bukrs AND
                              ausdt < p_dtdone   AND
                              state = '03'            ) OR
                            ( stdbk IN lrt_bukrs AND
                              ausdt < p_dtdone   AND
                              state = '04'            ).
    l_deleted = sy-dbcnt.
  ENDIF.

* Give a small output to inform user
  DATA: l_t_comments TYPE TABLE OF fkk_comment WITH HEADER LINE,
        l_header     TYPE char100.

  IF p_simu = 'X'.
    WRITE: TEXT-003 TO l_header.
  ELSE.
    WRITE: TEXT-004 TO l_header.
  ENDIF.
  WRITE: TEXT-001 TO l_t_comments.
  APPEND l_t_comments.
  WRITE: l_deleted TO l_t_comments.
  APPEND l_t_comments.
  IF p_simu = 'X'.
    WRITE: TEXT-002 TO l_t_comments.
    APPEND l_t_comments.
  ENDIF.

  PERFORM write_text(rfkk_alv_simple_texts) TABLES l_t_comments
                                            USING  l_header.
* End
