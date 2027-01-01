{
  config,
  pkgs,
  username,
  global_settings,
  hmStandalone ? false,
  ...
}:
let
  readme = ''
    单文件init 
  '';
  homeConfig = { config, ... }: {
    home.packages = [
      pkgs.neovim
      pkgs.tree-sitter
      pkgs.imagemagick
      pkgs.ghostscript
    ];

    xdg.configFile."nvim/init.lua".source =
      config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/nvim_init_zero_plus.lua";

    xdg.configFile."nvim/init_zero_plus.lua".source =
      config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/nvim_init_zero_plus.lua";

    xdg.configFile."nvim/nix.readme.md".text = readme;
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
