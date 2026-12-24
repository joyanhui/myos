{
  pkgs,
  inputs,
  username,
  hmStandalone ? false,
  ...
}:
let
  orca = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.orca;

  homeConfig = {
    home.packages = [ orca ];

    systemd.user.services.orca = {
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
