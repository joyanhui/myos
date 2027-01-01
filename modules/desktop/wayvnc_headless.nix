{
  config,
  username,
  global_settings,
  ...
}:
{
  users.users.${username}.linger = true;

  home-manager.users.${username}.systemd.user.services.umbriel-headless-vnc = {
    Unit.Description = "Headless Umbriel desktop with WayVNC";
    Service = {
      ExecStart = "${config.programs.umbriel.package}/bin/umbriel";
      Restart = "on-failure";
      RestartSec = 5;
      Environment = [
        "WLR_BACKENDS=headless"
        "WLR_HEADLESS_OUTPUTS=1"
        "WLR_LIBINPUT_NO_DEVICES=1"
        "LIBSEAT_BACKEND=noop"
        "REPO_DIR=${global_settings.repoDir}"
        "PATH=/etc/profiles/per-user/${username}/bin:/run/current-system/sw/bin:/usr/local/bin:/usr/bin:/bin"
      ];
    };
  };
}
