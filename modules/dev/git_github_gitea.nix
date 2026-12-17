{
  lib,
  pkgs,
  username,
  hmStandalone ? false,
  ...
}:
let
  yaziKey = ";";
  lazygitHelp = pkgs.writeShellScriptBin "lazygit-help" ''
    cat <<'EOF'
    Lazygit 常用快捷键

    ${yaziKey}      打开 Yazi
    ?      查看当前面板的快捷键
    Tab    切换面板
    /      搜索当前面板
    Space  暂存或取消暂存选中的文件或代码块
    c      提交（文件面板）
    p      拉取
    P      推送
    q      退出
    EOF
  '';
  homeConfig = {
      programs.gh = {
        enable = true;
        settings = {
          git_protocol = "https";
        };
        gitCredentialHelper = {
          enable = true;
        };
      };

      programs.git = {
        enable = true;
        lfs = {
          enable = true;
        };
        settings = {
          user = {
            name = "joyanhui";
            email = "leiyanhui@gmail.com";
          };
          init = {
            defaultBranch = "main";
          };
          credential = {
            helper = "store";
          };
        };
      };
      programs.lazygit = {
        enable = true;
        settings.customCommands = [
          {
            key = yaziKey;
            context = "global";
            command = lib.getExe pkgs.yazi;
            description = "Open Yazi";
            output = "terminal";
          }
        ];
      };
      home.packages = with pkgs; [
        gh
        git-crypt
        transcrypt
        git-lfs
        act
        gitui
        lazygitHelp
        subversion
        ziggity
        /*
          export OWNER="joyanhui"
          export REPOSITORY="acme.sh"
          gh auth login

          gh api -X GET "/repos/$OWNER/$REPOSITORY/actions/runs?per_page=300" | jq '.workflow_runs[] | .id' | xargs -I{} sh -c 'echo {} && gh api --silent -X DELETE /repos/$OWNER/$REPOSITORY/actions/runs/{}'
        */
        github-runner
        gitea-actions-runner
      ];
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
