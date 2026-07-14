process before output.
*
  module import_data_1260.
  module text_get_1260.
*
  module initialize_1260.
*
process after input.
*
  CHAIN.
    FIELD FKKma_DYNP_1260-LO.
    FIELD FKKma_DYNP_1260-HI.
    MODULE TABLE_mahnv_CHECK_1260.
  ENDCHAIN.
*
  MODULE OKCODE_1260.
*
  module export_data_1260.

