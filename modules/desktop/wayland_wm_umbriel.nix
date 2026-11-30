{
  pkgs,
  username,
  global_settings,
  ...
}:
let
  inherit (pkgs.unstable) umbriel xdg-desktop-portal-umbriel;
in
{
  environment.systemPackages = [
    umbriel
    pkgs.grim
  ];

  systemd.packages = [ umbriel ];

  xdg.portal = {
    enable = true;
    extraPortals = [ xdg-desktop-portal-umbriel ];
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
