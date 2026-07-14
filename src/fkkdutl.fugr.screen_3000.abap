process before output.

* Fetch data from cfc and move into display fields
  module get_data_from_cfc.
* Give status to cfc control
  module set_cfc_control.
* Get texts for master data descriptions
  module get_descriptions.
* Provide button for generic object link
  module object_link.
*** Fill texts on screen
**  module fill_texts.
* Im Subscreen darf kein Status gesetzt werden!
  module switch_fields.

process after input.
*  User commands shoul be handled in some function module
*  FKKDUTL_EVENT_UCOMEXIT or so

* Delete the object link
  module del_object_link.

  module get_cursor.

  module set_data_in_cfc.

