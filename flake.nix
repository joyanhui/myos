{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-wsl/787a4c128292010ad182eed66f879fa688592e4c";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    fcitx5-vinput = {
      url = "github:fcitx5-vinput/fcitx5-vinput";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wechat-devtools = {
      url = "github:MaikoTan/wechat-devtools";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    umbriel.url = "github:noctalia-dev/umbriel";
  };

  outputs =
    inputs@{
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      self,
      ...
    }:
    let
      system = "x86_64-linux";
      global_settings = import ./global_setting_vars.nix;
      rawosAmdTags = "common|rawos_amd|amd|desktop|gui|dev|editor|input-method|dailyPC|services|ai";
      rawosIntelTags = "common|intel|desktop|gui|dev|editor|input-method|dailyPC|services|ai";
      rawosWorkModules = [ ./machine/raw_os/raw-os-work.nix ];
      mkHost =
        tags: machineModules:
        let
          moduleTags = nixpkgs.lib.splitString "|" tags;
          dispatch = import ./app_and_modules_list.nix {
            inherit moduleTags;
            inherit (nixpkgs) lib;
          };
          specialArgs = {
            inherit
              moduleTags
              self
              inputs
              nixpkgs-unstable
              global_settings
              ;
            hmStandalone = dispatch.StandaloneLinux;
            username = global_settings.username;
            smallFonts = false;
          };
          modules = machineModules ++ [ dispatch.module ];
          hmPkgs = import inputs.nixpkgs {
            inherit system;
            config = {
              allowUnfree = true;
              allowBroken = true;
              permittedInsecurePackages = global_settings.permittedInsecurePackages;
            };
            overlays = [
              (
                final: prev:
                let
                  importNixpkgs =
                    nixpkgsInput:
                    import nixpkgsInput {
                      system = prev.stdenv.hostPlatform.system;
                      config = {
                        allowUnfree = true;
                        allowBroken = true;
                        permittedInsecurePackages = global_settings.permittedInsecurePackages;
                      };
                    };
                in
                {
                  unstable = importNixpkgs inputs.nixpkgs-unstable;
                }
              )
            ];
          };
        in
        if dispatch.StandaloneLinux then
          home-manager.lib.homeManagerConfiguration {
            pkgs = hmPkgs;
            inherit modules;
            extraSpecialArgs = specialArgs;
          }
        else
          nixpkgs.lib.nixosSystem {
            inherit system specialArgs;
            modules = [
              {
                home-manager.useGlobalPkgs = true;
                home-manager.useUserPackages = true;
              }
              home-manager.nixosModules.home-manager
            ]
            ++ modules;
          };
    in
    {
      nixosConfigurations = {
        iso_installer = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [ ./machine/iso/installer.nix ];
          specialArgs = { inherit global_settings; };
        };
        raw_os_core_img_creat = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [ ./machine/raw_os/raw-os-core-img-creat.nix ];
          specialArgs = { inherit inputs global_settings; };
        };
        wsl = mkHost "common|wsl|dev|editor|services|ai|input-method|gui" [ ./machine/wsl.nix ];
        rawos_amd = mkHost rawosAmdTags rawosWorkModules;
        rawos_amd_tb14p = mkHost "${rawosAmdTags}|rawos_amd_tb14p" rawosWorkModules;
        rawos_intel = mkHost rawosIntelTags rawosWorkModules;
        X240 = mkHost "${rawosIntelTags}|X240" rawosWorkModules;
      };

      homeConfigurations = {
        linux = mkHost "standaloneLinux" [ ];
      };
    };
}
