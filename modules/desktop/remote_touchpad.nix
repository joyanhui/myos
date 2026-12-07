{
  config,
  lib,
  pkgs,
  username,
  global_settings,
  ...
}:
let
  port = "8765";
  defaultHostName = "remote-touchpad";
  avahiSettings = config.services.avahi.settings.server;
  pairingHost = "${lib.defaultTo defaultHostName avahiSettings.host-name}.${lib.defaultTo "local" avahiSettings.domain-name}";
  managedSecretDir = if global_settings.secretsUnlocked then "_protected" else "placeholder_files";
  remoteTouchpad = pkgs.remote-touchpad.overrideAttrs (old: {
    tags = [ "uinput" ];
    buildInputs = [ ];
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.makeWrapper ];
    postPatch = (old.postPatch or "") + ''
      substituteInPlace main.go \
        --replace-fail 'var bind, certFile, keyFile, secret string' \
          'var bind, certFile, keyFile, secret, secretFile string' \
        --replace-fail 'flag.Parse()' \
          'flag.StringVar(&secretFile, "secret-file", "", "file containing the shared secret")
      flag.Parse()' \
        --replace-fail 'if secret == "" {' \
          'if secretFile != "" {
        if secret != "" {
          log.Fatal("use either -secret or -secret-file")
        }
        data, err := os.ReadFile(secretFile)
        if err != nil {
          log.Fatal(err)
        }
        secret = strings.TrimSpace(string(data))
        if secret == "" {
          log.Fatal("shared secret file is empty")
        }
      }
      if secret == "" {' \
        --replace-fail 'listener, err := net.Listen("tcp", bind)' \
          'network := "tcp"
      if strings.HasPrefix(bind, "0.0.0.0:") {
        network = "tcp4"
      }
      listener, err := net.Listen(network, bind)'
    '';
    postFixup = (old.postFixup or "") + ''
      wrapProgram "$out/bin/remote-touchpad" --prefix PATH : ${lib.makeBinPath [ pkgs.kbd ]}
    '';
  });
  session = pkgs.writers.writePython3Bin "remote-touchpad-session" { } ''
    import argparse
    import json
    import os
    import re
    import secrets
    import select
    import socket
    import subprocess
    import tempfile
    from pathlib import Path

    QRENCODE = (
        "${lib.getBin pkgs.qrencode}"
        "/bin/qrencode"
    )
    REMOTE_TOUCHPAD = (
        "${lib.getBin remoteTouchpad}"
        "/bin/remote-touchpad"
    )


    def read_secret(path):
        value = path.read_bytes().strip()
        if value == b"generate-local-key":
            return None
        if not re.fullmatch(rb"[0-9a-f]{64}", value):
            raise ValueError(f"{path} must contain 64 lowercase hex characters")
        if path.stat().st_mode & 0o077:
            path.chmod(0o600)
        return value.decode("ascii")


    def pairing_secret():
        security = Path(os.environ["REPO_DIR"]) / "security"
        managed = security / "${managedSecretDir}" / "remote-touchpad.secret"
        if managed.is_file() and (secret := read_secret(managed)):
            return managed, secret

        private = security / "_protected" / "remote-touchpad-local"
        private.mkdir(mode=0o700, exist_ok=True)
        local = private / "secret"
        if not local.exists():
            with tempfile.NamedTemporaryFile(dir=private, mode="w") as tmp:
                tmp.write(secrets.token_hex(32) + "\n")
                tmp.flush()
                try:
                    os.link(tmp.name, local)
                except FileExistsError:
                    pass
        secret = read_secret(local)
        if secret is None:
            raise ValueError(f"{local} is not a valid pairing key")
        return local, secret


    def pairing_host():
        command = [
            "${lib.getExe' pkgs.systemd "busctl"}",
            "--system", "--json=short", "call", "org.freedesktop.Avahi",
            "/", "org.freedesktop.Avahi.Server", "GetHostNameFqdn",
        ]
        try:
            reply = subprocess.check_output(
                command, stderr=subprocess.DEVNULL, timeout=3,
            )
            return json.loads(reply)["data"][0]
        except (OSError, subprocess.SubprocessError):
            return ${builtins.toJSON pairingHost}


    def main():
        parser = argparse.ArgumentParser()
        output = parser.add_mutually_exclusive_group()
        output.add_argument("--url", action="store_true", help="show pairing URL")
        output.add_argument("--qr", action="store_true", help="show pairing QR")
        parser.add_argument("--host", help="override the host for --url or --qr")
        args = parser.parse_args()
        if args.host and not (args.url or args.qr):
            parser.error("--host requires --url or --qr")
        secret_file, secret = pairing_secret()
        if args.url or args.qr:
            host = args.host or pairing_host()
            url = f"http://{host}:${port}/#{secret}"
            if args.qr:
                return subprocess.run(
                    [QRENCODE, "-t", "ANSIUTF8"], input=url, text=True,
                ).returncode
            print(url)
            return 0

        runtime = Path(os.environ["XDG_RUNTIME_DIR"])
        display = runtime / os.environ["WAYLAND_DISPLAY"]
        command = [
            REMOTE_TOUCHPAD,
            "-bind", "0.0.0.0:${port}",
            "-secret-file", str(secret_file),
        ]
        with socket.socket(socket.AF_UNIX) as wayland:
            wayland.connect(str(display))
            with subprocess.Popen(command, stdout=subprocess.DEVNULL) as server:
                try:
                    while server.poll() is None:
                        ready, _, _ = select.select([wayland], [], [], 1)
                        if ready and not wayland.recv(1):
                            return 0
                    return server.returncode
                finally:
                    if server.poll() is None:
                        server.terminate()


    if __name__ == "__main__":
        try:
            raise SystemExit(main())
        except (KeyError, OSError, ValueError) as err:
            raise SystemExit(f"remote-touchpad: {err}") from None
  '';
in
{
  environment.systemPackages = [
    remoteTouchpad
    session
  ];

  hardware.uinput.enable = true;
  users.users.${username}.extraGroups = [ "uinput" ];

  services.avahi = {
    enable = true;
    settings = {
      server = {
        host-name = lib.mkIf (config.networking.hostName == "") (lib.mkDefault defaultHostName);
        use-ipv6 = false;
      };
      publish = {
        disable-publishing = false;
        publish-addresses = true;
        publish-aaaa-on-ipv4 = false;
      };
    };
  };

  home-manager.users.${username}.systemd.user.services.remote-touchpad = {
    Unit = {
      Description = "Remote Touchpad for the Wayland session";
      PartOf = [ "graphical-session.target" ];
    };
    Service.ExecStart = lib.getExe' session "remote-touchpad-session";
  };
}
