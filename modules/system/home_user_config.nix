{ pkgs
, inputs
, username
, moduleTags
, global_settings
, hmStandalone ? false
, ...
}:
let
  homeConfig = {
    #imports =[];
    home.username = "${username}";
    home.homeDirectory = "/home/${username}";
    home.stateVersion = global_settings.stateVersion;
    programs.home-manager.enable = true;
  };
in
if hmStandalone then
  homeConfig
else
  {
    home-manager = {
      backupFileExtension = ".home_manager_backup";
      useUserPackages = true;
      useGlobalPkgs = true;
      extraSpecialArgs = { inherit inputs username moduleTags global_settings; };
      users.${username} = homeConfig;
    };
    users.mutableUsers = false;
    security.sudo.wheelNeedsPassword = false;
    users.users.${username} = {
      isNormalUser = true;
      description = "${username}";
      extraGroups = [
        "wheel"
        "users"
        "libvirtd"
        "vboxusers"
        "kvm"
        "video"
        "dialout"
        "docker"
        "lxc"
        "plugdev"
        "nginx"
        "input"
      ];
      shell = pkgs.brush;
    };
    nix.settings.allowed-users = [ "${username}" ];

  }
