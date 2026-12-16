{
  pkgs,
  lib,
  username,
  global_settings,
  ...
}:
let
  pkgLocks = import ../pkg_locks_loader.nix { inherit pkgs lib global_settings; };

  helixNightly = pkgs.stdenv.mkDerivation {
    pname = "helix-nightly";
    inherit (pkgLocks.getEntry "helix-nightly") version;
    src = pkgLocks.fetchSource "helix-nightly" "src";

    sourceRoot = "helix-x86_64-unknown-linux-gnu";

    nativeBuildInputs = with pkgs; [
      autoPatchelfHook
      xz
    ];

    buildInputs = with pkgs; [
      stdenv.cc.cc.lib
    ];

    dontConfigure = true;
    dontBuild = true;
    dontStrip = true;

    installPhase = ''
      runHook preInstall
      install -Dm755 hx $out/bin/helix-nightly
      cp -r runtime $out/bin/runtime
      runHook postInstall
    '';

    meta = {
      description = "A post-modern modal text editor (nightly build)";
      homepage = "https://github.com/zydou/helix";
      license = lib.licenses.mpl20;
      platforms = [ "x86_64-linux" ];
      sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
      mainProgram = "helix-nightly";
    };
  };
in
{
  home-manager.users.${username}.home.packages = [ helixNightly ];
}
