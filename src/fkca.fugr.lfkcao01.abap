*-------------------------------------------------------------------
***INCLUDE LFKCAO01 .
*-------------------------------------------------------------------
*&---------------------------------------------------------------------*
*&      Module  CHG_INIT  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
module chg_init_pbo output.
* decalaration
  data: t_tfk047k like tfk047k occurs 10 with header line.

* init the display fileds
  clear: v_tfk047b-chgt1,v_tfk047b-chgt2,v_tfk047b-chgt3,
         fkkhd-chtxt1, fkkhd-chtxt2, fkkhd-chtxt3.
  fkkhd-chtxt1 = text-001.


* check if Fees are to be calculated
  check v_tfk047b-chgid <> space.

* determine the fees from
  select * from tfk047k into table t_tfk047k
                        where chgid = v_tfk047b-chgid
                        order by chgty.
  read table t_tfk047k index 1.
  if sy-subrc = 0.
    v_tfk047b-chgt1 = t_tfk047k-chgty.
    select single chtxt from  tfk047ht into fkkhd-chtxt1
                        where spras = sy-langu
                        and   chgty = v_tfk047b-chgt1.
  endif.
  read table t_tfk047k index 2.
  if sy-subrc = 0.
    v_tfk047b-chgt2 = t_tfk047k-chgty.
    select single chtxt from  tfk047ht into fkkhd-chtxt2
                        where spras = sy-langu
                        and   chgty = v_tfk047b-chgt2.
  endif.
  read table t_tfk047k index 3.
  if sy-subrc = 0.
    v_tfk047b-chgt3 = t_tfk047k-chgty.
    select single chtxt from  tfk047ht into fkkhd-chtxt3
                        where spras = sy-langu
                        and   chgty = v_tfk047b-chgt3.
  endif.

endmodule.                             " CHG_INIT  OUTPUT
*&---------------------------------------------------------------------*
*&      Module  MATXT_INIT_PBO  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
module matxt_init_pbo_120 output.

  clear fkkhd-matxt.
  select single mtext from tfk047at into fkkhd-matxt
    where spras = sy-langu
      and mahnv = v_tfk047b-mahnv.

endmodule.                             " MATXT_INIT_PBO  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  MTTXT_INIT_PBO  OUTPUT
*&---------------------------------------------------------------------*
module mttxt_init_pbo_120 output.

  clear fkkhd-mttxt.
  select single mstxt from tfk047gt into fkkhd-mttxt
    where spras = sy-langu
      and mstyp = v_tfk047b-mstyp.

*-Kriterien ausblenden, die fuer Korrespondenzmahnverfahren nicht
*-relevant
  select single * from tfk047a where mahnv = v_tfk047b-mahnv.
  if sy-subrc = 0.
    if tfk047a-mvtyp = 'KP'.
      loop at screen.
        if screen-name = 'V_TFK047B-AVERT' or
           screen-name = 'V_TFK047B-ARHYT' or
           screen-name = 'V_TFK047B-XAEND' or
           screen-name = 'V_TFK047B-XEXTM' or
           screen-name = 'V_TFK047B-XMFAK' or
           screen-name = 'V_TFK047B-XNBGM' or
           screen-name = 'V_TFK047B-ICALC' or
           screen-name = 'V_TFK047B-IKEY'  or
           screen-name = 'V_TFK047B-IPOST' or
           screen-name = 'V_TFK047B-XPOST' or
           screen-name = 'V_TFK047B-MEMPF' or
           screen-name = 'V_TFK047B-FRIST' or
           screen-name = 'V_TFK047B-MINPZ'.
          screen-input = '0'.
          screen-output = '0'.
          screen-invisible = '1'.
          modify screen.
        endif.
      endloop.
    endif.
  endif.

endmodule.                             " MTTXT_INIT_PBO  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  MSTXT_INIT_PBO  OUTPUT
*&---------------------------------------------------------------------*
module mstxt_init_pbo_130 output.

  clear fkkhd-mstxt.
  select single mtext from tfk047bt into fkkhd-mstxt
    where spras = sy-langu
      and mahnv = v_tfk047c-mahnv
      and mahns = v_tfk047c-mahns.

endmodule.                             " MSTXT_INIT_PBO  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  MATXT_INIT_PBO_130  OUTPUT
*&---------------------------------------------------------------------*
module matxt_init_pbo_130 output.

  clear fkkhd-matxt.
  select single mtext from tfk047at into fkkhd-matxt
    where spras = sy-langu
      and mahnv = v_tfk047c-mahnv.

endmodule.                             " MATXT_INIT_PBO_130  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  MSTXT_INIT_PBO_135  OUTPUT
*&---------------------------------------------------------------------*
module mstxt_init_pbo_135 output.

  clear fkkhd-mstxt.
  select single mtext from tfk047bt into fkkhd-mstxt
    where spras = sy-langu
      and mahnv = v_tfk047o-mahnv
      and mahns = v_tfk047o-mahns.

endmodule.                             " MSTXT_INIT_PBO_135  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  MATXT_INIT_PBO_135  OUTPUT
*&---------------------------------------------------------------------*
module matxt_init_pbo_135 output.

  clear fkkhd-matxt.
  select single mtext from tfk047at into fkkhd-matxt
    where spras = sy-langu
      and mahnv = v_tfk047o-mahnv.

endmodule.                             " MATXT_INIT_PBO_135  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  MSTXT_INIT_PBO  OUTPUT
*&---------------------------------------------------------------------*
module mstxt_init_pbo_250 output.

  clear fkkhd-mstxt.
  select single mtext from tfk047bt into fkkhd-mstxt
    where spras = sy-langu
      and mahnv = v_tfk047m-mahnv
      and mahns = v_tfk047m-mahns.

endmodule.                             " MSTXT_INIT_PBO  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  MATXT_INIT_PBO_130  OUTPUT
*&---------------------------------------------------------------------*
module matxt_init_pbo_250 output.

  clear fkkhd-matxt.
  select single mtext from tfk047at into fkkhd-matxt
    where spras = sy-langu
      and mahnv = v_tfk047m-mahnv.

endmodule.                             " MATXT_INIT_PBO_130  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  MATXT_INIT_PBO_101  OUTPUT
*&---------------------------------------------------------------------*
module matxt_init_pbo_101 output.

  clear fkkhd-matxt.
  select single mtext from tfk047at into fkkhd-matxt
    where spras = sy-langu
      and mahnv = v_tfk047a-mahnv.

  clear fkkhd-a1txt.
  if not v_tfk047a-altmv is initial.
    select single mtext from tfk047at into fkkhd-a1txt
      where spras = sy-langu
        and mahnv = v_tfk047a-altmv.
  endif.
  clear fkkhd-a2txt.
  if not v_tfk047a-altmv2 is initial.
    select single mtext from tfk047at into fkkhd-a2txt
      where spras = sy-langu
        and mahnv = v_tfk047a-altmv2.
  endif.

endmodule.                             " MATXT_INIT_PBO_101  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  MTTXT_INIT_PBO  OUTPUT
*&---------------------------------------------------------------------*
module mvtxt_init_pbo_101 output.

  clear fkkhd-mvtxt.
  if not v_tfk047a-mvtyp is initial.
    select single mvtxt from tfk047jt into fkkhd-mvtxt
      where spras = sy-langu
        and mvtyp = v_tfk047a-mvtyp.
  endif.

endmodule.                             " MTTXT_INIT_PBO  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  MGTXT_INIT_PBO_260  OUTPUT
*&---------------------------------------------------------------------*
module mgtxt_init_pbo_260 output.

  clear fkkhd-mgtxt.
  select single mtext from tfk047ft into fkkhd-mgtxt
    where spras = sy-langu
      and mgrup = v_tfk047n-mgrup.

endmodule.                             " MGTXT_INIT_PBO_260  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  CHGTX_INIT_PBO_230  OUTPUT
*&---------------------------------------------------------------------*
module chgtx_init_pbo_230 output.

  clear fkkhd-chgtx.
  select single chgtx from tfk047et into fkkhd-chgtx
    where spras = sy-langu
      and chgid = v_tfk047k-chgid.

endmodule.                             " CHGTX_INIT_PBO_230  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  CHGTX_INIT_PBO_210  OUTPUT
*&---------------------------------------------------------------------*
module chgtx_init_pbo_210 output.

  clear fkkhd-chgtx.
  select single chgtx from tfk047et into fkkhd-chgtx
    where spras = sy-langu
      and chgid = v_tfk047i-chgid.

endmodule.                             " CHGTX_INIT_PBO_210  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  CHGTX_INIT_PBO_210  OUTPUT
*&---------------------------------------------------------------------*
module chtxt_init_pbo_210 output.

  clear fkkhd-chtxt1.
  select single chtxt from tfk047ht into fkkhd-chtxt1
    where spras = sy-langu
      and chgty = v_tfk047i-chgty.

endmodule.                             " CHGTX_INIT_PBO_210  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  MODIFY_PBO_120  OUTPUT
*&---------------------------------------------------------------------*
module screen_modify_pbo_120 output.
  loop at screen.
*    BREAK VOIGTP.
  endloop.
endmodule.                             " MODIFY_PBO_120  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  SCREEN_TVS047A_PBO  OUTPUT
*&---------------------------------------------------------------------*
module screen_tvs047a_pbo output.
     perform screen_tvs047a.
endmodule.                 " SCREEN_TVS047A_PBO  OUTPUT
