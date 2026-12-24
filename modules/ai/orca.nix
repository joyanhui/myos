{
  pkgs,
  lib,
  username,
  global_settings,
  hmStandalone ? false,
  ...
}:
let
  pkgLocks = import ../pkg_locks_loader.nix { inherit pkgs lib global_settings; };

  orca = pkgs.stdenvNoCC.mkDerivation {
    pname = "orca-ide";
    inherit (pkgLocks.getEntry "orca") version;
    src = pkgLocks.fetchSource "orca" "src";

    nativeBuildInputs = with pkgs; [
      autoPatchelfHook
      makeWrapper
      copyDesktopItems
    ];

    buildInputs = with pkgs; [
      adwaita-icon-theme
      alsa-lib
      at-spi2-atk
      at-spi2-core
      atk
      cairo
      cups
      dbus
      expat
      gcc-unwrapped.lib
      glib
      gsettings-desktop-schemas
      gtk3
      libgbm
      libx11
      libxcb
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxkbcommon
      libxrandr
      nspr
      nss
      pango
      systemdLibs
      udev
    ];

    runtimeDependencies = with pkgs; [
      gtk3
      libayatana-appindicator
      libnotify
      libpulseaudio
      libsecret
      libxcursor
      pipewire
      wayland
    ];

    desktopItems = [
      (pkgs.makeDesktopItem {
        name = "orca-ide";
        desktopName = "Orca";
        genericName = "Agentic Development Environment";
        exec = "orca-ide %U";
        icon = "orca-ide";
        categories = [ "Development" ];
        startupWMClass = "orca-ide";
        mimeTypes = [ "x-scheme-handler/orca" ];
      })
    ];

    unpackPhase = ''
      ${lib.getExe' pkgs.bintools "ar"} x $src
      tar xf data.tar.*
    '';
    dontConfigure = true;
    dontBuild = true;
    dontStrip = true;
    dontAutoPatchelf = true;

    installPhase = ''
      mkdir -p $out/lib $out/bin $out/share
      cp -a opt/Orca $out/lib/Orca
      cp -a usr/share/icons $out/share/icons
      rm -f $out/lib/Orca/chrome-sandbox
      rm -rf $out/lib/Orca/resources/node_modules/@koromix/koffi-linux-*/musl_*
      chmod +x $out/lib/Orca/orca-ide $out/lib/Orca/resources/bin/orca-ide
    '';

    postFixup = ''
      autoPatchelf \
        $(find "$out/lib/Orca" -mindepth 1 -maxdepth 1 ! -name resources) \
        $(find "$out/lib/Orca/resources" -mindepth 1 -maxdepth 1 ! -name orcad-template ! -name agent-browser-linux-x64)
      makeWrapper "$out/lib/Orca/orca-ide" "$out/bin/orca-ide" \
        --set-default ORCA_DISABLE_BUN_AOT_RUNTIME 1 \
        --suffix PATH : "${
          lib.makeBinPath (
            with pkgs;
            [
              coreutils
              git
              openssh
              which
              wl-clipboard
              xclip
              xdotool
              xdg-utils
              xvfb
              xvfb-run
            ]
          )
        }" \
        --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ pkgs.libglvnd ]}"
      wrapProgram "$out/lib/Orca/resources/bin/orca-ide" \
        --set-default ORCA_DISABLE_BUN_AOT_RUNTIME 1 \
        --suffix PATH : "${
          lib.makeBinPath (
            with pkgs;
            [
              coreutils
              git
              openssh
              which
              xdg-utils
              xvfb
              xvfb-run
            ]
          )
        }"
      ln -s "$out/lib/Orca/resources/bin/orca-ide" "$out/bin/orca"
    '';

    meta = {
      description = "Orca ADE for parallel coding agents";
      homepage = "https://onorca.dev";
      license = lib.licenses.mit;
      platforms = [ "x86_64-linux" ];
      sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
      mainProgram = "orca-ide";
    };
  };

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
