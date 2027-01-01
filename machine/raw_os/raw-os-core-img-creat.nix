{
  config,
  pkgs,
  lib,
  modulesPath,
  global_settings,
  ...
}:
let
  imageRootTree = pkgs.runCommand "nixos-topdirs" { } ''
    mkdir -p $out/run $out/var $out/tmp $out/home $out/root $out/boot \
      $out/dev $out/proc $out/sys $out/usr $out/bin $out/lib $out/lib64 \
      $out/sbin $out/opt $out/srv $out/mnt $out/media $out/lost+found
    chmod 1777 $out/tmp
    mkdir -p $out/var/tmp
    chmod 1777 $out/var/tmp
    mkdir -p $out/usr/bin
    ln -s ${pkgs.coreutils}/bin/env $out/usr/bin/env
    mkdir -p $out/etc
    cp -a ${config.system.build.toplevel}/etc/. $out/etc/
    mkdir -p $out/nix/var/nix/profiles
    ln -s ${config.system.build.toplevel} $out/nix/var/nix/profiles/system-1-link
    ln -s system-1-link $out/nix/var/nix/profiles/system
    ln -s ${config.system.build.toplevel} $out/run/current-system
    ln -s ${config.system.build.toplevel}/init $out/init
    ln -s ${config.system.build.toplevel}/init $out/sbin/init
  '';
in
{
  imports = [
    ../base_image.nix
    ./raw-os-runtime.nix
    ../../modules/system/nix_config.nix
    (modulesPath + "/image/repart.nix")
  ];

  system.image.id = "nixos-img";
  system.stateVersion = global_settings.stateVersion;

  image.repart = {
    enable = true;
    name = "nixos";
    sectorSize = 512;
    partitions = {
      "esp" = {
        contents =
          let
            efiArch = pkgs.stdenv.hostPlatform.efiArch;
          in
          {
            "/EFI/BOOT/BOOT${lib.toUpper efiArch}.EFI".source = config.system.build.rawOsBootEfi;
            "/EFI/NixOS/raw-os/grub.cfg".source = config.system.build.rawOsBootConfig;
            "/EFI/NixOS/raw-os/nixos-current.efi".source =
              "${config.system.build.uki}/${config.system.boot.loader.ukiFile}";
            "/EFI/NixOS/raw-os/nixos-generation-1.efi".source =
              "${config.system.build.uki}/${config.system.boot.loader.ukiFile}";
          };
        repartConfig = {
          Type = "esp";
          Format = "vfat";
          SizeMinBytes = "1G";
          SizeMaxBytes = "1G";
          Label = "nixos-esp";
        };
      };
      "root" = {
        storePaths = [
          config.system.build.toplevel
          config.system.path
        ];
        contents = {
          "/".source = imageRootTree;
        };
        repartConfig = {
          Type = "root";
          Format = "btrfs";
          Label = "nixos-root";
          SizeMinBytes = "10G";
          SizeMaxBytes = "10G";
        };
      };
    };
  };
}
