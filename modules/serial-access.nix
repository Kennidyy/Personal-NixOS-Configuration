{ ... }:

{
  # Allow access to serial devices managed by the standard udev rules.
  users.users.tux.extraGroups = [ "dialout" ];
}
