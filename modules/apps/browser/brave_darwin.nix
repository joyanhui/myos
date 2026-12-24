{
  pkgs,
  username,
  ...
}:
let
  extensions = import ./brave_extensions.nix;
in
{
  homebrew.casks = [ "brave-browser" ];

  home-manager.users.${username}.home.file = builtins.listToAttrs (
    map (extension: {
      name = "Library/Application Support/BraveSoftware/Brave-Browser/External Extensions/${extension.id}.json";
      value.text = builtins.toJSON {
        external_update_url = "https://clients2.google.com/service/update2/crx";
      };
    }) extensions
  );

  system.activationScripts.postActivation.text = ''
    sudo -u ${username} ${pkgs.duti}/bin/duti -s com.brave.Browser http || true
    sudo -u ${username} ${pkgs.duti}/bin/duti -s com.brave.Browser https || true
    sudo -u ${username} ${pkgs.duti}/bin/duti -s com.brave.Browser public.html || true
    sudo -u ${username} ${pkgs.duti}/bin/duti -s com.brave.Browser public.xhtml || true
  '';
}
