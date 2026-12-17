{
  lib,
  ...
}:
{
  imports = [ ./raw-os-runtime.nix ];

  swapDevices = [ ];

  services.getty.autologinUser = lib.mkForce null;
}
