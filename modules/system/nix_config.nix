{
  lib,
  inputs,
  global_settings,
  ...
}:
let
  projectSubstituters = [
    "https://umbriel.cachix.org"
    "https://fcitx5-vinput.cachix.org"
  ];
  nixpkgsConfig = {
    allowUnfree = true;
    allowBroken = true;
    permittedInsecurePackages = global_settings.permittedInsecurePackages;
  };
in
{
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.substituters = lib.mkForce (
    [
      "https://mirror.sjtu.edu.cn/nix-channels/store?priority=10"
      "https://mirrors.ustc.edu.cn/nix-channels/store?priority=20"
      "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store?priority=30"
      "https://cache.nixos.org?priority=40"
    ]
    ++ projectSubstituters
  );
  nix.settings.fallback = true;

  nixpkgs.config = nixpkgsConfig;
  nixpkgs.overlays = [
    (
      final: prev:
      let
        importNixpkgs =
          nixpkgsInput:
          import nixpkgsInput {
            system = prev.stdenv.hostPlatform.system;
            config = nixpkgsConfig;
          };
      in
      {
        unstable = importNixpkgs inputs.nixpkgs-unstable;
      }
    )
  ];
  nix.optimise = {
    automatic = true;
    dates = [ "weekly" ];
  };
  nix.settings.trusted-users = [
    "root" # nix flake update --option substituters https://mirrors.sjtug.sjtu.edu.cn/nix-channels/store/
    "nixos"
  ];
  nix.settings.trusted-substituters = [
    "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store?priority=10"
    "https://mirrors.ustc.edu.cn/nix-channels/store?priority=10"
    "https://mirrors.sjtug.sjtu.edu.cn/nix-channels/store?priority=35"
    "https://nix-mirror.freetls.fastly.net?priority=11"
    "https://cache.nixos.org?priority=12"
    "https://nix-community.cachix.org?priority=13"
    "https://nixpkgs-wayland.cachix.org"
    "https://cache.lix.systems"
  ]
  ++ projectSubstituters;
  nix.settings.trusted-public-keys = [
    "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
    "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    "nixpkgs-wayland.cachix.org-1:3lwxaILxMRkVhehr5StQprHdEo4IrE8sRho9R9HOLYA="
    "cache.lix.systems:aBnZUw8zA7H35Cz2RyKFVs3H4PlGTLawyY5KRbvJR8o="
    "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
    "fcitx5-vinput.cachix.org-1:XpX3AA6+dDIX4qJhb1QM7sbTwX6/qSlGvW8Z5NK6XdU="
  ];
}
