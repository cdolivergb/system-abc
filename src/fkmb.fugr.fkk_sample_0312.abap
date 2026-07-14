FUNCTION fkk_sample_0312.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_AUSDT) TYPE  AUSDT_KK
*"     REFERENCE(I_FKKMAVS) TYPE  FKKMAVS
*"     REFERENCE(I_FKKVKP) TYPE  FKKVKP OPTIONAL
*"     REFERENCE(I_PARA_0300) TYPE  FKKMA_0300 OPTIONAL
*"  EXPORTING
*"     REFERENCE(E_GRPFIELD) TYPE  GRPFIELD_CM_KK
*"     VALUE(E_ITEM_DELETE) TYPE  XFELD
*"     REFERENCE(E_ITEMGRP) TYPE  ITEMGRP_CM_KK
*"----------------------------------------------------------------------

* Group by company code
* MOVE i_fkkmavs-bukrs TO e_grpfield.

* Inbound correspondenc request in own dunning notice
  IF i_fkkmavs-stakz EQ 'K'.
    CONCATENATE e_grpfield i_fkkmavs-stakz INTO e_grpfield.
  ENDIF.

* Only due items
  IF i_ausdt < i_fkkmavs-faedn OR ( i_fkkmavs-faedn <= i_ausdt AND i_ausdt < i_fkkmavs-studt ).
    MOVE 'X' TO e_item_delete.
  ENDIF.

* It is possible to change the field "close item group" here - Note 2024380
* By default is the field E_ITEMGRP set (if tfk047u-closegroup = X) as follows:
* - The field is set to TIMESTAMP if i_fkkmavs-itemgrp_last IS INITIAL.
* - Otherwise is the field taken over from i_fkkmavs-itemgrp_last

ENDFUNCTION.
