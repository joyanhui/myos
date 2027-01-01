{
  lib,
  pkgs,
  ...
}:
{
  i18n.defaultLocale = "C.UTF-8";
  i18n.supportedLocales = [ "C.UTF-8/UTF-8" ];
  time.timeZone = "Asia/Shanghai";

  boot.kernelPackages = lib.mkForce pkgs.linuxPackages_latest;
  boot.supportedFilesystems = [
    "btrfs"
    "exfat"
    "ntfs"
    "vfat"
    "xfs"
  ];
  hardware.enableAllFirmware = true;

  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.backend = "iwd";

  services.openssh.enable = true;
  services.openssh.settings.PermitRootLogin = lib.mkForce "no";
  services.getty.autologinUser = lib.mkForce "nixos";

  users.users.nixos = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    password = "nixos";
    initialHashedPassword = lib.mkForce null;
    shell = lib.mkForce pkgs.brush;
  };
  environment.shells = [ pkgs.brush ];
  security.sudo.wheelNeedsPassword = false;

  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.trusted-users = [ "nixos" ];

  programs.git.enable = true;
  programs.fish.enable = lib.mkForce false;
  programs.zsh.enable = lib.mkForce false;
  systemd.tmpfiles.rules = [
    "d /home/nixos/.config 0755 nixos users -"
    "d /home/nixos/.config/brush 0755 nixos users -"
    "C+ /home/nixos/.brushrc 0644 nixos users - ${../dotfiles/brush_minimal_brushrc}"
    "C+ /home/nixos/.config/brush/config.toml 0644 nixos users - ${../dotfiles/brush_minimal_config.toml}"
  ];
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withNodeJs = false;
    withPython3 = false;
    withRuby = false;
    configure.customRC = ''
      set number relativenumber cursorline
      set tabstop=2 shiftwidth=2 expandtab
      set ignorecase smartcase incsearch hlsearch
      set mouse=a termguicolors undofile
      set scrolloff=5 signcolumn=yes
      let mapleader = " "
    '';
  };

  environment.systemPackages = with pkgs; [
    coreutils
    bash
    brush
    systemd
    util-linux
    procps
    gnugrep
    gnused
    gawk
    findutils
    gnutar
    git
    git-crypt
    transcrypt
    gzip
    bzip2
    xz
    zstd
    which
    less
    file
    diffutils
    patch
    kmod
    networkmanager
    usbutils
    pciutils
    parted
    gptfdisk
    btrfs-progs
    e2fsprogs
    dosfstools
    exfat
    exfatprogs
    xfsprogs
    ntfs3g
    cryptsetup
    lvm2
    mdadm
    ddrescue
    smartmontools
    nvme-cli
    efibootmgr
    qemu-utils
    fastfetch
    wget
    curl
    inetutils
    iputils
    dnsutils
    iproute2
    ethtool
    tcpdump
    nmap
    socat
    iftop
    iotop
    lsof
    psmisc
    htop
    yazi
    fd
    tree
    jq
    bat
    dos2unix
    unzip
    p7zip
    tmux
    openssl
    sshfs-fuse
    rsync
  ];
}
