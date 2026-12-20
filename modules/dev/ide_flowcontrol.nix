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
    home.packages = [
      pkgs.flow-control
    ];

    xdg.configFile."flow/config".source =
      config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/flow_config";
  };
in
if hmStandalone then
  homeConfig { inherit config; }
else
  {
    home-manager = {
      users.${username} = homeConfig;
    };
  }
