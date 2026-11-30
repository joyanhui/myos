{ pkgs, ... }:
let
  mouseButtons = {
    q = "leftmouse";
    e = "rightmouse";
  };
in
{
  services.keyd = {
    enable = true;
    package = pkgs.keyd.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ ./input_keyd_pointer.patch ];
    });
    keyboards = {
      default = {
        ids = [ "*" ];
        settings = {
          main = {
            capslock = "overload(caps_mouse, capslock)";
            rightalt = "overload(alt_r_layer, f2)";
            rightcontrol = "f5";
          };
          "alt_r_layer" = {
            "esc" = "~";
          };
          caps_mouse = mouseButtons // {
            w = "taphold(swapm(caps_pointer, middlemouse), 200, rightmouse)";
          };
          caps_pointer = mouseButtons // {
            w = "taphold(middlemouse, 200, rightmouse)";
            up = "mousemove(0, -8)";
            down = "mousemove(0, 8)";
            left = "mousemove(-8, 0)";
            right = "mousemove(8, 0)";
          };
        };
      };
    };
  };
}
