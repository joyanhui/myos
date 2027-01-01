{
  config,
  global_settings,
  lib,
  modulesPath,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/cd-dvd/installation-cd-minimal-new-kernel-no-zfs.nix")
    ../base_image.nix
  ];

  networking.hostName = "iso-installer";

  isoImage.edition = lib.mkForce "maintenance";
  isoImage.makeBiosBootable = true;
  isoImage.squashfsCompression = "zstd -Xcompression-level 3";

  system.stateVersion = global_settings.stateVersion;
  system.nixos.label = "iso-installer-${config.system.nixos.version}";

  boot.kernelParams = [ "console=ttyS0,115200n8" ];
}
