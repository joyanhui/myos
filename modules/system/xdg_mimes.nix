{ lib
, username
, hmStandalone ? false
, ...
}:
with lib;
let
  defaultApps = {
    browser = [ "brave-origin.desktop" ];
    text = [ "Helix.desktop" ];
    image = [ "imv.desktop" ];
    audio = [ "mpv.desktop" ];
    video = [ "mpv.desktop" ];
    directory = [ "thunar.desktop" ];
    word = [ "ai.storyteller.wordcraft.desktop" ];
    sheet = [ "ai.storyteller.gridcraft.desktop" ];
    slides = [ "ai.storyteller.deckcraft.desktop" ];
    pdf = [ "ai.storyteller.pdfcraft.desktop" ];
    psd = [ "ai.storyteller.photocraft.desktop" ];
    terminal = [ "terminator.desktop" ];
    archive = [ "org.gnome.FileRoller.desktop" ];
  };

  mimeMap = {
    text = [ "text/plain" ];
    image = [
      "image/avif"
      "image/bmp"
      "image/gif"
      "image/heic"
      "image/heif"
      "image/jpeg"
      "image/jpg"
      "image/png"
      "image/svg+xml"
      "image/tiff"
      "image/vnd.microsoft.icon"
      "image/webp"
    ];
    audio = [
      "audio/aac"
      "audio/mpeg"
      "audio/ogg"
      "audio/opus"
      "audio/wav"
      "audio/webm"
      "audio/x-matroska"
    ];
    video = [
      "application/vnd.ms-asf"
      "application/vnd.rn-realmedia"
      "video/3gpp"
      "video/3gpp2"
      "video/matroska"
      "video/MP2T"
      "video/mp2t"
      "video/mp4"
      "video/mpeg"
      "video/ogg"
      "video/quicktime"
      "video/vnd.avi"
      "video/webm"
      "video/x-flv"
      "video/x-matroska"
      "video/x-ms-asf"
      "video/x-msvideo"
      "video/x-ms-wmv"
      "text/vnd.trolltech.linguist"
    ];
    directory = [ "inode/directory" ];
    browser = [
      "text/html"
      "x-scheme-handler/about"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
      "x-scheme-handler/unknown"
    ];
    word = [
      "application/vnd.oasis.opendocument.text"
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      "application/msword"
      "application/rtf"
    ];
    sheet = [
      "application/vnd.oasis.opendocument.spreadsheet"
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      "application/vnd.ms-excel"
      "text/csv"
      "text/tab-separated-values"
    ];
    slides = [
      "application/vnd.oasis.opendocument.presentation"
      "application/vnd.openxmlformats-officedocument.presentationml.presentation"
      "application/vnd.ms-powerpoint"
    ];
    pdf = [ "application/pdf" ];
    psd = [ "image/vnd.adobe.photoshop" ];
    terminal = [ "terminal" ];
    archive = [
      "application/zip"
      "application/rar"
      "application/7z"
      "application/*tar"
    ];
  };

  associations =
    with lists;
    listToAttrs (
      flatten (mapAttrsToList (key: map (type: attrsets.nameValuePair type defaultApps."${key}")) mimeMap)
    );
  homeConfig = {
    xdg.configFile."mimeapps.list".force = true;
    xdg.mimeApps.enable = true;
    xdg.mimeApps.associations.added = associations;
    xdg.mimeApps.defaultApplications = associations;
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
