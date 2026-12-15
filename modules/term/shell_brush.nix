{ pkgs, username, ... }:
{
  home-manager.users.${username} = {
    home.packages = [ pkgs.brush ];

    xdg.configFile."brush/config.toml".text = ''
      [ui]
      syntax-highlighting = true
    '';
  };
}
