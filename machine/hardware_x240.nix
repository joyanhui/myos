{ pkgs, lib, ... }:

{
  networking.hostName = "X240";

  hardware.cpu.intel.updateMicrocode = true;
  hardware.enableRedistributableFirmware = true;
  hardware.graphics.extraPackages = [ pkgs.intel-vaapi-driver ];
  hardware.bluetooth.powerOnBoot = lib.mkForce false;

  powerManagement.cpuFreqGovernor = "performance";
  services.thermald.enable = true;
  services.irqbalance.enable = true;
  services.fstrim.enable = true;

  boot.kernelParams = [
    "mitigations=off"
    "i915.enable_fbc=1"
    "usbcore.autosuspend=-1"
  ];

  swapDevices = [ { device = "/swapfile"; } ];
  boot.kernelModules = [ "tcp_bbr" ];
  boot.kernel.sysctl = {
    "vm.swappiness" = 100;
    "vm.vfs_cache_pressure" = 50;
    "net.core.default_qdisc" = "fq";
    "net.ipv4.tcp_congestion_control" = "bbr";
    "net.core.rmem_max" = 16777216;
    "net.core.wmem_max" = 16777216;
    "fs.inotify.max_user_watches" = 524288;
  };

  nix.settings = {
    max-jobs = 2;
    cores = 2;
  };

  systemd.sleep.settings.Sleep = {
    AllowSuspend = true;
    AllowHibernation = false;
    AllowHybridSleep = false;
    AllowSuspendThenHibernate = false;
  };

  services.journald.settings.Journal = {
    SystemMaxUse = "200M";
    RuntimeMaxUse = "100M";
  };
}
