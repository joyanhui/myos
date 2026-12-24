{
  pkgs,
  username,
  global_settings,
  inputs,
  moduleTags,
  ...
}:
{
  system.stateVersion = 6;
  system.primaryUser = username;
  nixpkgs.hostPlatform = "x86_64-darwin";

  users.users.${username} = {
    home = "/Users/${username}";
    shell = pkgs.brush;
  };
  environment.shells = [
    pkgs.brush
    pkgs.bashInteractive
    pkgs.fish
  ];

  environment.systemPackages = with pkgs; [
    coreutils-full
    fd
    htop
    jq
    tree
    unzip
    wget
    curl
    bat
    direnv
    git
    ripgrep
    sarasa-gothic
    transcrypt
  ];

  fonts.packages = [ pkgs.sarasa-gothic ];

  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "none";
    };
  };

  home-manager = {
    backupFileExtension = ".home_manager_backup";
    useUserPackages = true;
    useGlobalPkgs = true;
    extraSpecialArgs = {
      inherit inputs username moduleTags global_settings;
      hmStandalone = false;
    };
    users.${username} = {
      home.username = username;
      home.homeDirectory = "/Users/${username}";
      home.stateVersion = global_settings.stateVersion;
      programs.home-manager.enable = true;
      home.sessionVariables = {
        REPO_DIR = global_settings.repoDir;
        EDITOR = "nvim";
        VISUAL = "nvim";
      };
    };
  };
}
