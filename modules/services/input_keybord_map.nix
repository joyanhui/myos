{ ... }:
{
  services.kanata = {
    enable = true;
    keyboards.default = {
      extraDefCfg = ''
        process-unmapped-keys yes
      '';
      config = ''
        (defsrc caps ralt rctl esc q w e m up down left right)

        (deflayermap (base)
          caps (tap-hold-press 0 200 caps
            (multi (layer-while-held caps-mouse) (on-release tap-vkey stop-mouse)))
          ralt (tap-hold-press 0 200 f2
            (multi (layer-while-held right-alt) (on-release tap-vkey stop-mouse)))
          rctl f5)

        (deflayermap (right-alt)
          esc S-grv
          m f8
          q mlft
          e mrgt
          w (tap-hold 0 200 mmtp mrgt)
          up    (multi (on-press press-vkey mouse-up) (on-release release-vkey mouse-up))
          down  (multi (on-press press-vkey mouse-down) (on-release release-vkey mouse-down))
          left  (multi (on-press press-vkey mouse-left) (on-release release-vkey mouse-left))
          right (multi (on-press press-vkey mouse-right) (on-release release-vkey mouse-right)))

        (deflayermap (caps-mouse)
          q mlft
          e mrgt
          w (tap-hold 0 200 mmtp mrgt)
          up    (multi (on-press press-vkey mouse-up) (on-release release-vkey mouse-up))
          down  (multi (on-press press-vkey mouse-down) (on-release release-vkey mouse-down))
          left  (multi (on-press press-vkey mouse-left) (on-release release-vkey mouse-left))
          right (multi (on-press press-vkey mouse-right) (on-release release-vkey mouse-right)))

        (defvirtualkeys
          mouse-up (movemouse-up 20 8)
          mouse-down (movemouse-down 20 8)
          mouse-left (movemouse-left 20 8)
          mouse-right (movemouse-right 20 8)
          stop-mouse (multi
            (on-press release-vkey mouse-up)
            (on-press release-vkey mouse-down)
            (on-press release-vkey mouse-left)
            (on-press release-vkey mouse-right)))
      '';
    };
  };
}
