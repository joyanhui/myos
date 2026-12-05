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

  vinput = pkgs.stdenv.mkDerivation {
    pname = "fcitx5-vinput";
    inherit (pkgLocks.entries.fcitx5-vinput) version;
    src = pkgLocks.fetchSource "fcitx5-vinput" "src";

    strictDeps = true;

    nativeBuildInputs = with pkgs; [
      autoPatchelfHook
      cmake
      pkg-config
      gettext
      qt6.qttools
      qt6.wrapQtAppsHook
    ];

    buildInputs = with pkgs; [
      fcitx5
      systemdLibs
      curl
      libarchive
      openssl
      pipewire
      qt6.qtbase
      qt6.qtwayland
      cli11
      nlohmann_json
      sherpa-onnx
      onnxruntime
    ];

    cmakeFlags = [
      "-DVINPUT_ENABLE_LOCAL_ASR=ON"
      "-DVINPUT_RUNTIME_MODE=system"
      "-DVINPUT_FETCH_CLI11=OFF"
      "-DVINPUT_FETCH_NLOHMANN_JSON=OFF"
    ];

    qtWrapperArgs = [
      "--prefix"
      "PATH"
      ":"
      (lib.makeBinPath [ pkgs.python3 ])
      "--prefix"
      "LD_LIBRARY_PATH"
      ":"
      (lib.makeLibraryPath [ pkgs.libopus ])
    ];

    meta = {
      description = "Voice input addon for Fcitx5 with local and cloud speech recognition";
      homepage = "https://github.com/fcitx5-vinput/fcitx5-vinput";
      license = lib.licenses.gpl3Only;
      platforms = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      mainProgram = "vinput";
    };
  };

  homeConfig = {
    systemd.user.packages = [ vinput ];
    xdg.dataFile."dbus-1/services/org.fcitx.Vinput.service".source =
      "${vinput}/share/dbus-1/services/org.fcitx.Vinput.service";
  };
in
{
  i18n.inputMethod.fcitx5.addons = [ vinput ];
}
// (if hmStandalone then homeConfig else { home-manager.users.${username} = homeConfig; })
