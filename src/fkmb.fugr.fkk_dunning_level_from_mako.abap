FUNCTION FKK_DUNNING_LEVEL_FROM_MAKO.
*"----------------------------------------------------------------------
*"*"Lokale Schnittstelle:
*"  IMPORTING
*"     REFERENCE(I_GPART) TYPE  GPART_KK
*"     REFERENCE(I_OPBEL) TYPE  OPBEL_KK
*"  EXPORTING
*"     REFERENCE(E_MAHNS) TYPE  FKKMAKO-MAHNS
*"     REFERENCE(E_MSTYP) TYPE  FKKMAKO-MSTYP
*"     REFERENCE(E_MAHND) TYPE  FKKMAKO-AUSDT
*"----------------------------------------------------------------------

  data l_fkkmako type fkkmako.

* Document booked as first charge document?
  select single * from fkkmako into l_fkkmako
               where gpart = i_gpart and  mg1bl = i_opbel. "#EC *
  if sy-subrc = 0.
*   Right entry found: take relevant fields
    e_mahns = l_fkkmako-mahns.
    e_mstyp = l_fkkmako-mstyp.
    e_mahnd = l_fkkmako-ausdt.
    exit.           " Exit from function module.
  endif.

* Document booked as interest document?
  select single * from fkkmako into l_fkkmako
               where gpart = i_gpart and  mibel = i_opbel. "#EC *
  if sy-subrc = 0.
*   Right entry found: take relevant fields
    e_mahns = l_fkkmako-mahns.
    e_mstyp = l_fkkmako-mstyp.
    e_mahnd = l_fkkmako-ausdt.
    exit.           " Exit from function module.
  endif.

* Document booked as second charge document?
  select single * from fkkmako into l_fkkmako
               where gpart = i_gpart and  mg2bl = i_opbel. "#EC *
  if sy-subrc = 0.
*   Right entry found: take relevant fields
    e_mahns = l_fkkmako-mahns.
    e_mstyp = l_fkkmako-mstyp.
    e_mahnd = l_fkkmako-ausdt.
    exit.           " Exit from function module.
  endif.

* Document booked as third charge document?
  select single * from fkkmako into l_fkkmako
               where gpart = i_gpart and  mg3bl = i_opbel. "#EC *
  if sy-subrc = 0.
*   Right entry found: take relevant fields
    e_mahns = l_fkkmako-mahns.
    e_mstyp = l_fkkmako-mstyp.
    e_mahnd = l_fkkmako-ausdt.
  else.
*   The document has not been posted to the business partner
*   in a dunning run. Return initial values.
    clear e_mahns.
    clear e_mstyp.
    clear e_mahnd.
  endif.

ENDFUNCTION.
