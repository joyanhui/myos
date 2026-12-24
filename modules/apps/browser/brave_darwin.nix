{
  pkgs,
  username,
  ...
}:
{
  homebrew.casks = [ "brave-browser" ];

  system.activationScripts.postActivation.text = ''
    sudo -u ${username} ${pkgs.duti}/bin/duti -s com.brave.Browser http
    sudo -u ${username} ${pkgs.duti}/bin/duti -s com.brave.Browser https
    sudo -u ${username} ${pkgs.duti}/bin/duti -s com.brave.Browser public.html
    sudo -u ${username} ${pkgs.duti}/bin/duti -s com.brave.Browser public.xhtml
  '';
}
