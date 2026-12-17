{
  pkgs,
  username,
  global_settings,
  ...
}:
{
  home-manager.users.${username} =
    { config, ... }:
    {
      home.packages = [ pkgs.fresh-editor ];
      xdg.configFile."fresh/config.json".source =
        config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/fresh_config.json";
    };
}
