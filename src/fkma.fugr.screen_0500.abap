process before output.
* module init_0500.
  module status_0500.
  loop at gt_fkkmaze with control tfkkmaze cursor tfkkmaze-current_line.
  endloop.

process after input.
  loop at gt_fkkmaze.
  endloop.
  module user_command_0500.
* module exit_0500 at exit-command.
















