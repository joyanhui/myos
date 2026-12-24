{
  pkgs,
  username,
  hmStandalone ? false,
  ...
}:
let
  inherit (pkgs) yaziPlugins;
  homeConfig = {
      programs.yazi = {
        enable = true;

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
          wl-clipboard
          xdg-utils
        ];

        plugins = {
          git = {
            package = yaziPlugins.git;
            setup = true;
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
              mime = "text/vnd.trolltech.linguist";
              use = "play";
            }
            {
              url = "*.ts";
              mime = "application/octet-stream";
              use = "play";
            }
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
              run = "shell --block -- lazygit";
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
in
if hmStandalone then
  homeConfig
else
  {
    home-manager = {
      users.${username} = homeConfig;
    };
  }
