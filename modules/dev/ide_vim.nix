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
    home.packages = [ pkgs.vim ];
    home.file.".vimrc".source =
      config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/vimrc_zero_plus.vim";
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
