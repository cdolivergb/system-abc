FUNCTION fkk_not_post_0360.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_ONLY_CALC) TYPE  XFELD DEFAULT SPACE
*"  TABLES
*"      T_FKKMAZE STRUCTURE  FKKMAZE
*"      T_FKKMAKT STRUCTURE  FKKMAKT
*"      T_FKKOP STRUCTURE  FKKOP
*"      T_FKKOPK STRUCTURE  FKKOPK
*"      T_FIMSG STRUCTURE  FIMSG
*"      T_FKKOPL STRUCTURE  FKKOPL OPTIONAL
*"  CHANGING
*"     REFERENCE(C_FKKMAKO) LIKE  FKKMAKO STRUCTURE  FKKMAKO
*"     REFERENCE(C_FKKKO) LIKE  FKKKO STRUCTURE  FKKKO
*"----------------------------------------------------------------------

  CALL FUNCTION 'FKK_SAMPLE_0360'
    EXPORTING
      i_only_calc = i_only_calc
    TABLES
      t_fkkmaze   = t_fkkmaze
      t_fkkmakt   = t_fkkmakt
      t_fkkop     = t_fkkop
      t_fkkopk    = t_fkkopk
      t_fimsg     = t_fimsg
      t_fkkopl    = t_fkkopl
    CHANGING
      c_fkkmako   = c_fkkmako
      c_fkkko     = c_fkkko.

* Do not post anything. Drop charge document.
* (The charge will still be contained in C_FKKMAKO.)
* Optionally avoid posting only for specific dunning procedure / level
* IF c_fkkmako-mahnv = 'XY' AND c_fkkmako-mahns = '01'. " sample coding
  REFRESH t_fkkop.
  REFRESH t_fkkopk.
  REFRESH t_fkkopl.
  CLEAR c_fkkko.
* ENDIF.                                                " sample coding

ENDFUNCTION.
