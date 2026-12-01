# dev-env 目录说明

本目录是 提供开发环境模板，可以在项目或者nixos中直接引用。

## 在项目中的引用方法

在项目中的引用方法 复制 dev-env/flake_pkgs_let.nix 和 dev-env/flake_tpl_xx.nix（选择一个） 到项目根目录。然后把flake_tpl_xx.nix 重命名为flake.nix 然后在项目根目录执行 nix devlop接口

## 在nixos/nix中引用

```nix
flakeNixDevEnv = import ../../dev-env/flake_pkgs_let.nix { nixpkgs = pkgs.path; };
```

具体参考 本仓库的 modules/dev/dev_base_and_import_all.nix
