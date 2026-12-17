{
  config,
  username,
  global_settings,
  hmStandalone ? false,
  ...
}:
let
  readme = ''
    # AI CLI 工具安装命令（bun 全局，供参考）
    bun add -g --ignore-scripts @earendil-works/pi-coding-agent
    # 配置文件由本模块软链：pi 在 ~/.pi/agent
    # Credential-bearing files are sourced from security/_protected/, whose committed contents are protected by repository transcrypt encryption (pi_auth.json); models.json contains no credentials and stays in dotfiles
  '';
  homeConfig = { config, ... }: {
        home.file = {
          # opencode tui
          ".config/opencode/tui.json" = {
            source = config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/opencode_tui.json";
            force = true;
          };

          # pi
          ".pi/agent/auth.json".source =
            config.lib.file.mkOutOfStoreSymlink "${global_settings.secretsDir}/pi_auth.json";
          ".pi/agent/models.json" = {
            source = config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/pi_models.json";
            force = true;
          };
          ".pi/agent/settings.json" = {
            source = config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/pi_settings.json";
            force = true;
          };
          ".config/cortexkit/magic-context.jsonc" = {
            source = config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/magic-context.jsonc";
            force = true;
          };
          ".pi/agent/pi-goal.json" = {
            source = config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/pi_goal.json";
            force = true;
          };
          ".pi/agent/SYSTEM.md" = {
            source = config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/pi_global_AGENTS.md";
            force = true;
          };
          # skills 与 mcp
          ".agents/skills".source =
            config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/modules/ai/skill";
          ".config/mcp/mcp.json" = {
            source = config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/mcp.json";
            force = true;
          };
          # readme
          ".cargo/rust.nix.readme.md".text = readme;
        };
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
