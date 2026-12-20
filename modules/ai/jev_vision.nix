 {
  config,
  lib,
  pkgs,
  username,
  global_settings,
  ...
}:
let
  llamaCpp = pkgs.unstable.llama-cpp.override { vulkanSupport = true; };
  port = toString config.services.llama-cpp.settings.port;
  lanSubnet = "192.168.1.0/24";
  piJevEnv = {
    PI_JEV_BASE_URL = "http://127.0.0.1:${port}";
    PI_JEV_MODEL = "jev-vision-0.8b";
  };
  systemCredential = "${global_settings.secretsDir}/jev_api_key.system.cred";
  userCredential = "${global_settings.secretsDir}/jev_api_key.user.cred";
  installPiKey = pkgs.writeShellScript "install-pi-jev-key" ''
    set -euo pipefail
    umask 077
    keyDir="$HOME/.pi/agent/secrets"
    mkdir -p -- "$keyDir"
    temp=$(mktemp "$keyDir/.typesafe_api_key.XXXXXX")
    trap 'rm -f -- "$temp"' EXIT
    ${pkgs.systemd}/bin/systemd-creds --user --name=jev_api_key decrypt "$1" - > "$temp"
    test -s "$temp"
    mv -f -- "$temp" "$keyDir/typesafe_api_key"
  '';
  fetchGguf =
    variant: repo: revision: name: digest:
    pkgs.fetchurl {
      inherit name;
      sha256 = digest;
      urls = [
        "https://ollama.com/v2/nikspence/jev-vision-${variant}/blobs/sha256:${digest}"
        "https://hf-mirror.net/nikolaus714/${repo}/resolve/${revision}/${name}"
      ];
    };
  mkPreset =
    {
      repo,
      revision,
      variant,
      modelHash,
      projectorHash,
    }:
    {
      model = toString (fetchGguf variant repo revision "jev-vision-${variant}-Q4_K_M.gguf" modelHash);
      mmproj = toString (
        fetchGguf variant repo revision "mmproj-jev-vision-${variant}-bf16.gguf" projectorHash
      );
    };
  presets = pkgs.writeText "jev-vision-models.ini" (
    "version = 1\n\n"
    + lib.generators.toINI { } {
      "jev-vision-0.8b" = mkPreset {
        repo = "jev-vision-0.8b-GGUF";
        revision = "a59ab2ee71cb31fb59b1087fc3c3c90c2e19b016";
        variant = "0.8b";
        modelHash = "b5b4121e9975b3033dc6ce32d90c94aa5cc35d7c84b3a6b9b6139af94fbd5945";
        projectorHash = "14f6444abfe9868a33209542364cac89f6fc8ff3f64ffc2daedfffde28899dd3";
      };
      "jev-vision-2b" = mkPreset {
        repo = "Jev-Vision-2B-GGUF";
        revision = "0196ca49adac9546f0ce64e732db297af4fe8bb1";
        variant = "2b";
        modelHash = "7a16d4f0d3b0d3f91dc2fdac3f3ba463fbb725d8b1b63f219efd98187dcc0d77";
        projectorHash = "9625f6d957f88297469a3950e8a74936ad9316d2f32b9d46e855147a6c984455";
      };
    }
  );
in
{
  environment.systemPackages = [ llamaCpp ];

  envManager.extraVars = piJevEnv;

  home-manager.users.${username} =
    { lib, ... }:
    {
      home.activation.installPiJevKey = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [[ -r ${lib.escapeShellArg userCredential} ]]; then
          run ${installPiKey} ${lib.escapeShellArg userCredential}
        fi
      '';

      programs.bash.initExtra = lib.concatLines (
        lib.mapAttrsToList (name: value: "export ${name}=${lib.escapeShellArg value}") piJevEnv
      );
      programs.fish.interactiveShellInit = lib.concatLines (
        lib.mapAttrsToList (name: value: "set -gx ${name} ${lib.escapeShellArg value}") piJevEnv
      );
    };

  systemd.services.llama-cpp.serviceConfig.LoadCredentialEncrypted = [
    "jev_api_key:${systemCredential}"
  ];

  systemd.services.llama-cpp.environment = {
    HOME = "/var/cache/llama-cpp";
    XDG_CACHE_HOME = "/var/cache/llama-cpp/.cache";
  };

  networking.firewall =
    if config.networking.nftables.enable then
      {
        extraInputRules = ''
          ip saddr ${lanSubnet} tcp dport ${port} accept
        '';
      }
    else
      {
        extraCommands = ''
          iptables -w -A nixos-fw -s ${lanSubnet} -p tcp --dport ${port} -j nixos-fw-accept
        '';
      };

  services.llama-cpp = {
    enable = true;
    package = llamaCpp;
    openFirewall = false;
    settings = {
      host = "0.0.0.0";
      port = 8080;
      api-key-file = "%d/jev_api_key";
      models-preset = toString presets;
      models-max = 2;
      ctx-size = 4096;
      parallel = 1;
      threads = 4;
      n-gpu-layers = 999;
      no-mmproj-offload = false;
      no-webui = true;
      offline = true;
    };
  };
}
