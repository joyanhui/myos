{
  inputs,
  pkgs,
  username,
  global_settings,
  ...
}:
{
  imports = [ inputs.umbriel.nixosModules.default ];

  programs.umbriel = {
    enable = true;
    package = inputs.umbriel.packages.${pkgs.stdenv.hostPlatform.system}.default;
    portalPackage = inputs.umbriel.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-umbriel;
  };

  environment.systemPackages = with pkgs; [
    grim
    swayidle
    wayvnc
  ];

  xdg.portal = {
    config.umbriel = {
      default = [ "gtk" ];
      "org.freedesktop.impl.portal.ScreenCast" = [ "umbriel" ];
      "org.freedesktop.impl.portal.Screenshot" = [ "umbriel" ];
    };
  };

  home-manager.users.${username} =
    { config, ... }:
    {
      xdg.configFile."umbriel/config.toml".source =
        config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/umbriel_config.toml";
    };
}
