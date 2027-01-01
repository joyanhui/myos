{
  description = "<项目名> —— Rust 开发编译环境";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs =
    { nixpkgs, ... }:
    let
      env = import ./flake_pkgs_let.nix { inherit nixpkgs; };
      inherit (env)
        system
        pkgs
        basePackages
        rustPackages
        ;
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = basePackages.all ++ rustPackages.packages;

        env = rustPackages.env;

        shellHook = ''
          export PATH="$HOME/.cargo/bin:/run/current-system/sw/bin:/etc/profiles/per-user/$USER/bin:$PATH"

          echo "==========================================================="
          echo "== <项目名> devShell =="
          echo "  Rust 工具链由 rustup 管理，一律用日更版，锁定 nightly-2027-01-01，不用稳定版。首次进入请执行："
          echo "    rustup default nightly-2027-01-01"
          echo "==========================================================="
        '';
      };
    };
}
