{
  pkgs,
  username,
  ...
}:
{
  homebrew.casks = [ "brave-browser" ];

  system.activationScripts.postActivation.text = ''
    sudo -u ${username} ${pkgs.duti}/bin/duti -s com.brave.Browser http || true
    sudo -u ${username} ${pkgs.duti}/bin/duti -s com.brave.Browser https || true
    sudo -u ${username} ${pkgs.duti}/bin/duti -s com.brave.Browser public.html || true
    sudo -u ${username} ${pkgs.duti}/bin/duti -s com.brave.Browser public.xhtml || true
  '';
}
