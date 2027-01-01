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
          config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/nvim_lazyvim_like_CompatibleWin.lua";

        xdg.configFile."nvim/init_lazyvim_like_CompatibleWin.lua".source =
          config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/nvim_lazyvim_like_CompatibleWin.lua";
        xdg.configFile."nvim/init_zero_plus.lua".source =
          config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/nvim_init_zero_plus.lua";

        xdg.dataFile."nvim/lazy/image.nvim".source = pkgs.vimPlugins.image-nvim;
        xdg.dataFile."nvim/lazy-rocks/image.nvim/share/lua/5.1/magick".source =
          "${pkgs.luajitPackages.magick}/share/lua/5.1/magick";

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
