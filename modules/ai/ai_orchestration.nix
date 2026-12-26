{
  config,
  pkgs,
  inputs,
  username,
  global_settings,
  hmStandalone ? false,
  ...
}:
let
  llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
  orca = llmAgents.orca;
  orcaOpen = pkgs.writeShellScriptBin "orca-open" ''
    url="$(${orca}/bin/orca pair --json | ${pkgs.jq}/bin/jq -r .result.webClientUrl)"
    if [ -n "$url" ] && [ "$url" != "null" ]; then
      exec ${pkgs.xdg-utils}/bin/xdg-open "$url"
    fi
    exec ${pkgs.xdg-utils}/bin/xdg-open http://127.0.0.1:6768
  '';
  t3codeOpen = pkgs.writeShellScriptBin "t3code-open" ''
    url="$(${llmAgents.t3code}/bin/t3 pair | ${pkgs.gnused}/bin/sed -n 's/^Pairing URL: //p')"
    if [ -n "$url" ]; then
      exec ${pkgs.xdg-utils}/bin/xdg-open "$url"
    fi
    exec ${pkgs.xdg-utils}/bin/xdg-open http://127.0.0.1:3773
  '';

  homeConfig = { config, ... }: {
    home.packages = [
      orca
      orcaOpen
      llmAgents.t3code
      t3codeOpen
    ];

    xdg.desktopEntries."orca-ide" = {
      name = "Orca";
      exec = "orca-open";
      icon = "orca-ide";
      categories = [ "Development" ];
      terminal = false;
      type = "Application";
    };

    xdg.desktopEntries."t3code" = {
      name = "T3 Code";
      exec = "t3code-open";
      icon = "web-browser";
      categories = [ "Development" ];
      terminal = false;
      type = "Application";
    };

    home.file = {
      # skills 与 mcp
      ".agents/skills".source =
        config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/modules/ai/skill";
      ".config/mcp/mcp.json" = {
        source = config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/mcp.json";
        force = true;
      };
    };

    systemd.user.services = {
      orca = {
        Unit.Description = "Orca background service";
        Service = {
          Type = "simple";
          WorkingDirectory = "%h";
          Environment = [
            "LIBGL_ALWAYS_SOFTWARE=1"
            "PATH=%h/.local/bin:%h/.bun/bin:/etc/profiles/per-user/${username}/bin:/run/current-system/sw/bin:/usr/bin:/bin"
          ];
          ExecStart = "${orca}/bin/orca serve --port 6768";
          Restart = "on-failure";
          RestartSec = 10;
        };
        Install.WantedBy = [ "default.target" ];
      };

      t3code = {
        Unit.Description = "T3 Code background service";
        Service = {
          Type = "simple";
          WorkingDirectory = "%h";
          ExecStart = "${llmAgents.t3code}/bin/t3 serve --lan --port 3773";
          Restart = "on-failure";
          RestartSec = 10;
        };
        Install.WantedBy = [ "default.target" ];
      };
    };
  };
in
if hmStandalone then
  homeConfig { inherit config; }
else
  {
    users.users.${username}.linger = true;

    home-manager = {
      users.${username} = homeConfig;
    };
  }
