{
  pkgs,
  username,
  global_settings,
  ...
}:
{
  homebrew.casks = [ "squirrel-app" ];

  home-manager.users.${username} =
    { config, ... }:
    {
      home.fileOverlapResolution = "override";
      home.file = {
        "Library/Rime" = {
          source = "${pkgs.rime-ice}/share/rime-data";
          recursive = true;
          onChange = ''
            mkdir -p ~/Library/Rime
            chmod -R u+w ~/Library/Rime
            rm -f ~/Library/Rime/*.bin
            rm -f ~/Library/Rime/build/*
          '';
        };
        "Library/Rime/default.yaml".source =
          config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/modules/input-method/rime_default.yaml";
        "Library/Rime/custom_phrase.txt".source =
          config.lib.file.mkOutOfStoreSymlink "${global_settings.secretsDir}/fcitx5_rime_custom_phrase.txt";
      };
    };
}
