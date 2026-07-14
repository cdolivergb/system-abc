FUNCTION FKK_FILL_SAMPLE_0350.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_TFK047L) LIKE  TFK047L STRUCTURE  TFK047L
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"      T_FKKMAKT STRUCTURE  FKKMAKT
*"      T_FKKOP STRUCTURE  FKKOP
*"      T_FKKOPK STRUCTURE  FKKOPK
*"      T_FIMSG STRUCTURE  FIMSG
*"  CHANGING
*"     VALUE(C_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     VALUE(C_FKKKO) LIKE  FKKKO STRUCTURE  FKKKO
*"  EXCEPTIONS
*"      ERROR
*"----------------------------------------------------------------------

*DATA l_next_akzae_for_fkkmakt LIKE fkkmakt-akzae.
*  SORT t_fkkmakt BY laufd laufi gpart vkont mazae akzae DESCENDING.
*  READ TABLE t_fkkmakt INDEX 1.
*  IF sy-subrc = 4.
*    l_next_akzae_for_fkkmakt = 1.
*  ELSE.
*    l_next_akzae_for_fkkmakt = t_fkkmakt-akzae + 1.
*  ENDIF.
*  CLEAR t_fkkmakt.
*  MOVE-CORRESPONDING c_fkkmako TO t_fkkmakt.
*  t_fkkmakt-akzae = l_next_akzae_for_fkkmakt.
*  DATA l_tfk047lt TYPE tfk047lt.
*  CALL FUNCTION 'FKK_GET_TFK047LT'
*       EXPORTING
*            i_ackey    = i_tfk047l-ackey
*       IMPORTING
*            e_tfk047lt = l_tfk047lt
*       EXCEPTIONS
*            not_found  = 1
*            OTHERS     = 2.
*  IF sy-subrc <> 0.
*    PERFORM message_append TABLES t_fimsg
*                     USING sy-msgid sy-msgty sy-msgno
*                     sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
*    CONCATENATE 'MESSAGE' sy-msgid 'TYPE' sy-msgty 'NUMBER' sy-msgno
*                'VARIABLES:' sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
*                INTO t_fkkmakt-atext SEPARATED BY ' '.
*  ELSE.
*    CONCATENATE i_tfk047l-ackey l_tfk047lt-atext
*                INTO t_fkkmakt-atext SEPARATED BY ' '.
*  ENDIF.
*  APPEND t_fkkmakt.

ENDFUNCTION.
