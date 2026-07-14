FUNCTION fkk_total_dunn_statistic_1799 .
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     VALUE(I_FKKCOCC) LIKE  FKKCOCC STRUCTURE  FKKCOCC
*"     VALUE(I_FKK_PROT) LIKE  FKKPROT STRUCTURE  FKKPROT
*"     REFERENCE(I_BASICS) TYPE  FKK_MAD_BASICS OPTIONAL
*"  TABLES
*"      T_FIMSG STRUCTURE  FIMSG
*"      T_FKKCOINFO STRUCTURE  FKKCOINFO
*"----------------------------------------------------------------------

* This function module needs
* the following includes:
*  include lfkkaktiv2con.
*  include lfkkaktiv2mac.

* Declarations
  DATA t_waers TYPE tfk047c-waers OCCURS 0 WITH HEADER LINE.
  DATA l_fimsg TYPE fimsg.
  DATA l_sum   TYPE fkkmako-msalm.
  DATA l_count TYPE syst-dbcnt.
  DATA: l_output(20).                  " Ausgabe Zahlen und Betrag

* Only for dunning proposal run
  CHECK i_basics-runkey-aktyp = 'MAHN'.

* Only if more than one job has been involved
  DESCRIBE TABLE i_basics-tech-processes.
  check ( sy-tfill > 0 ) OR ( i_basics-tech-jobs_load_bala > 1 ).

  CLEAR l_fimsg.
* Use message 189(>U)               " Note 1404315
  SET EXTENDED CHECK OFF.
  IF 1 = 2. MESSAGE s051(>W). ENDIF.
  SET EXTENDED CHECK ON.
  l_fimsg-msgid = '>U'.             " Note 1404315
  l_fimsg-msgty = 'S'.
  l_fimsg-msgno = '189'.            " Note 1404315
  l_fimsg-msgpr = '2'.

  PERFORM put_message_1799 USING l_fimsg i_basics-appllog-probclass.

  SELECT COUNT( * ) FROM fkkmako INTO l_count
                      WHERE laufd = i_basics-runkey-laufd
                      AND   laufi = i_basics-runkey-laufi.
  WRITE l_count TO l_output.
* Use message 053(>W)               " Note 1404315
  SET EXTENDED CHECK OFF.
  IF 1 = 2. MESSAGE s053(>W). ENDIF.
  SET EXTENDED CHECK ON.
  l_fimsg-msgid = '>W'.
  l_fimsg-msgty = 'S'.
  l_fimsg-msgno = '053'.
  l_fimsg-msgpr = '2'.
  l_fimsg-msgv1 = l_output.         " Note 1404315
  PERFORM put_message_1799 USING l_fimsg i_basics-appllog-probclass.

  PERFORM determine_relevant_currencies TABLES t_waers.

* One sum for each currency
  SET EXTENDED CHECK OFF.           " Note 1404315
  IF 1 = 2. MESSAGE s052(>W). ENDIF.
  SET EXTENDED CHECK ON.
  l_fimsg-msgid = '>W'.
  l_fimsg-msgty = 'S'.
  l_fimsg-msgno = '052'.
  l_fimsg-msgpr = '2'.              " Note 1404315
  LOOP AT t_waers.
    SELECT SUM( msalm ) FROM fkkmako INTO l_sum
                        WHERE laufd = i_basics-runkey-laufd
                        AND   laufi = i_basics-runkey-laufi
                        AND   waers = t_waers.
    IF l_sum > 0.
      WRITE l_sum TO l_output NO-SIGN CURRENCY t_waers.
      l_fimsg-msgv1 = l_output.
      l_fimsg-msgv2 = t_waers.
      PERFORM put_message_1799 USING l_fimsg i_basics-appllog-probclass.
    ENDIF.
  ENDLOOP.


ENDFUNCTION.


*&---------------------------------------------------------------------*
*&      Form  PUT_MESSAGE_1799
*&---------------------------------------------------------------------*
FORM put_message_1799 USING p_fimsg     TYPE fimsg
                            p_probclass TYPE fkk_mad_appllog-probclass.

  DATA: l_probclass TYPE balprobcl,
        l_desired   TYPE balprobcl.


  IF p_probclass IS INITIAL.
    CALL FUNCTION 'FI_MESSAGE_COLLECT'
         EXPORTING
              i_fimsg = p_fimsg
              i_xappn = 'X'.
  ELSE.
*    mac_appl_log_msg p_fimsg-msgty p_fimsg-msgid p_fimsg-msgno
*          p_fimsg-msgv1 p_fimsg-msgv2 p_fimsg-msgv3 p_fimsg-msgv4
*          p_fimsg-msgpr p_probclass.
    MOVE: t_fimsg-msgpr TO l_probclass,
          p_probclass   TO l_desired.
    CALL FUNCTION 'FKK_AKTIV2_APPL_LOG_MSG'
      EXPORTING
        i_msgty                  = p_fimsg-msgty
        i_msgid                  = p_fimsg-msgid
        i_msgno                  = p_fimsg-msgno
        i_msgv1                  = p_fimsg-msgv1
        i_msgv2                  = p_fimsg-msgv2
        i_msgv3                  = p_fimsg-msgv3
        i_msgv4                  = p_fimsg-msgv4
        i_probclass_this_message = l_probclass
      CHANGING
        i_desired_probclass      = l_desired.
  ENDIF.

ENDFORM.                           " PUT_MESSAGE_1799

*&---------------------------------------------------------------------*
*&      Form  DETERMINE_RELEVANT_CURRENCIES
*&---------------------------------------------------------------------*
*       All currencies contained in TFK047C are taken
*&---------------------------------------------------------------------*
FORM determine_relevant_currencies TABLES t_waers.

  CLEAR t_waers. REFRESH t_waers.
  SELECT waers FROM tfk047c INTO t_waers.
    IF NOT t_waers IS INITIAL.
      COLLECT t_waers.
    ENDIF.
  ENDSELECT.
* When Customizing is bad take at least two important currencies:
  DESCRIBE TABLE t_waers.
  IF sy-tfill = 0.
    t_waers = 'EUR'.
    APPEND t_waers.
    t_waers = 'USD'.
    APPEND t_waers.
  ENDIF.

ENDFORM.           " FORM determine_relevant_currencies
