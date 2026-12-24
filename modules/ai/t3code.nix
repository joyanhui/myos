{
  pkgs,
  inputs,
  username,
  hmStandalone ? false,
  ...
}:
let
  llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};

  homeConfig = {
    home.packages = [
      llmAgents.t3code
      llmAgents.t3code-desktop
    ];

    systemd.user.services.t3code = {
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
in
if hmStandalone then
  homeConfig
else
  {
    users.users.${username}.linger = true;

    home-manager = {
      users.${username} = homeConfig;
    };
  }
