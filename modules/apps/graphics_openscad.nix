{
  pkgs,
  username,
  hmStandalone ? false,
  ...
}:
let
  homeConfig = {
    home.packages = with pkgs; [
      openscad-unstable
      openscad-lsp
      meshlab
      prusa-slicer
      manifold
      (python3.withPackages (ps: [
        ps.trimesh
        ps.numpy-stl
        ps.meshio
        ps.manifold3d
      ]))
    ];
  };
in
if hmStandalone then
  homeConfig
else
  {
    home-manager = {
      users.${username} = homeConfig;
    };
  }
