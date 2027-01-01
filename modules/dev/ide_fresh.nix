{
  config,
  pkgs,
  username,
  global_settings,
  hmStandalone ? false,
  ...
}:
let
  homeConfig = { config, ... }: {
      home.packages = [ pkgs.unstable.fresh-editor ];
      xdg.configFile."fresh/config.json".source =
        config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/fresh_config.json";
    };
in
if hmStandalone then
  homeConfig { inherit config; }
else
  {
    home-manager.users.${username} = homeConfig;
  }
