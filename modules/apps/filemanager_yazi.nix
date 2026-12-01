{
  pkgs,
  username,
  ...
}:
let
  inherit (pkgs) yaziPlugins;
in
{
  home-manager = {
    users.${username} = {
      programs.yazi = {
        enable = true;

        enableFishIntegration = true;
        enableBashIntegration = true;

        extraPackages = with pkgs; [
          file
          ripgrep
          fd
          bat
          chafa
          poppler-utils
          ffmpegthumbnailer
          p7zip
          lazygit
          wl-clipboard
          xdg-utils
        ];

        plugins = {
          git = {
            package = yaziPlugins.git;
            setup = true;
          };
          lazygit = {
            package = yaziPlugins.lazygit;
            setup = false;
          };
          clipboard = {
            package = yaziPlugins.clipboard;
            setup = false;
          };
          full-border = {
            package = yaziPlugins.full-border;
            setup = true;
          };
          mount = {
            package = yaziPlugins.mount;
            setup = false;
          };
        };

        settings = {
          mgr = {
            ratio = [
              1
              4
              3
            ];
            show_hidden = true;
            sort_dir_first = true;
          };
          preview = {
            max_width = 600;
            max_height = 900;
            cache_dir = "/tmp/yazi-cache";
          };
          opener = {
            reveal = [
              {
                run = ''thunar "$(dirname "$@")"'';
                block = false;
                desc = "在 Thunar 中打开";
              }
            ];
          };
          open.prepend_rules = [
            {
              url = "*.txt";
              use = "edit";
            }
            {
              url = "*.md";
              use = "edit";
            }
            {
              url = "*.nix";
              use = "edit";
            }
            {
              url = "*.rs";
              use = "edit";
            }
            {
              url = "*.toml";
              use = "edit";
            }
          ];
          plugin.prepend_fetchers = [
            {
              url = "*";
              run = "git";
              group = "git";
            }
            {
              url = "*/";
              run = "git";
              group = "git";
            }
          ];
          plugin.prepend_previewers = [
            {
              mime = "video/*";
              run = "video";
            }
          ];
        };

        theme = {
          status.separators = "rounded";

          which.sort = "alphabetical";
        };

        keymap = {
          mgr.prepend_keymap = [
            {
              on = [
                "g"
                "l"
              ];
              run = "plugin lazygit";
              desc = "Lazygit";
            }
            {
              on = [
                "g"
                "m"
              ];
              run = "plugin mount";
              desc = "挂载管理";
            }
            {
              on = [
                "c"
                "y"
              ];
              run = [
                "yank"
                "plugin clipboard -- --action=copy"
              ];
              desc = "复制文件到系统剪贴板";
            }
            {
              on = "<C-p>";
              run = "plugin clipboard -- --action=paste";
              desc = "从系统剪贴板粘贴文件";
            }
          ];
        };
      };
    };
  };
}
