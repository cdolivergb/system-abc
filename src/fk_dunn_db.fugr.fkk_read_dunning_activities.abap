FUNCTION fkk_read_dunning_activities.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_DUNNING_KEY) TYPE  FKKMAKO_KEY
*"  TABLES
*"      ET_ACTIVITIES STRUCTURE  FKKMACTIVITY
*"----------------------------------------------------------------------

* Switch check exchanged - SBS
  IF cl_fkk_switch_check=>fica_ehp2( ) IS INITIAL.  "FI-CA EHP switch not active
*       Für Table Control
    SELECT * FROM  fkkmakt INTO CORRESPONDING FIELDS OF TABLE et_activities
           WHERE  laufd       = I_DUNNING_KEY-laufd
           AND    laufi       = I_DUNNING_KEY-laufi
           AND    gpart       = I_DUNNING_KEY-gpart
           AND    vkont       = I_DUNNING_KEY-vkont
           AND    mazae       = I_DUNNING_KEY-mazae.
  ELSE.
    SELECT a~laufd a~laufi a~gpart a~vkont a~mazae a~akzae a~ackey
           b~atext b~tabname b~tabkey a~center a~unit a~agent
             FROM fkkmactivities AS a LEFT OUTER JOIN
                  fkkmakt        AS b
             ON   a~laufd = b~laufd AND
                  a~laufi = b~laufi AND
                  a~gpart = b~gpart AND
                  a~vkont = b~vkont AND
                  a~mazae = b~mazae AND
                  a~akzae = b~akzae
            INTO TABLE et_activities
            WHERE a~laufd  =  I_DUNNING_KEY-laufd AND
                  a~laufi  =  I_DUNNING_KEY-laufi AND
                  a~gpart  =  I_DUNNING_KEY-gpart AND
                  a~vkont  =  I_DUNNING_KEY-vkont AND
                  a~mazae  =  I_DUNNING_KEY-mazae AND
                  a~status <> '2'.
    IF sy-subrc <> 0.
*         Old FKKMAKT entries (without corresponding FKKMACTIVITIES entry)
      SELECT * FROM  fkkmakt INTO CORRESPONDING FIELDS OF TABLE et_activities
             WHERE  laufd       = I_DUNNING_KEY-laufd
             AND    laufi       = I_DUNNING_KEY-laufi
             AND    gpart       = I_DUNNING_KEY-gpart
             AND    vkont       = I_DUNNING_KEY-vkont
             AND    mazae       = I_DUNNING_KEY-mazae.
    ENDIF.
  ENDIF.

  IF LINES( et_activities ) GT 0.
*   Switch check exchanged - SBS
    IF NOT cl_fkk_switch_check=>fica_ehp2( ) IS INITIAL. "FI-CA EHP switch active
      LOOP AT et_activities WHERE     atext IS INITIAL AND
                              NOT ackey IS INITIAL.     "Old entries have no ackey
*         Activity text if FKKMAKT has no text
        CALL FUNCTION 'FKK_GET_TFK047L'
          EXPORTING
            i_ackey = et_activities-ackey
          IMPORTING
            e_atext = et_activities-atext
          EXCEPTIONS
            OTHERS  = 1.
        IF sy-subrc EQ 0.
          MODIFY et_activities.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDIF.


ENDFUNCTION.
