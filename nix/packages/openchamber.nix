# OpenChamber desktop front end over an OpenCode 2 server. There is no
# `openchamber` attribute in this flake's pinned nixpkgs (checked at adoption
# time), so the upstream x86_64 AppImage is pinned here and wrapped with
# appimageTools.wrapType2 — the same route nix/home/base/pkgs.nix takes for
# Haveno. The hash was computed from that exact release asset; bump version
# and hash together.
{
  pkgs,
  lib,
  ...
}:
let
  version = "2.8.1";
  src = pkgs.fetchurl {
    url = "https://github.com/openchamber/openchamber/releases/download/v${version}/OpenChamber-${version}-linux-x86_64.AppImage";
    hash = "sha256-TW3mNqlhHmc85u6mzJz14tzi8uIPAwTj60bei09ilV4=";
  };

  # wrapType2 installs only bin/<pname>. Lift the desktop entry and icon out
  # of the AppImage's own payload so beamenu's apps provider and the app grid
  # can see them; a store path with no .desktop file is invisible to both.
  contents = pkgs.appimageTools.extract {
    pname = "openchamber";
    inherit version src;
  };
in
pkgs.appimageTools.wrapType2 {
  pname = "openchamber";
  inherit version src;
  extraInstallCommands = ''
    install -Dm444 ${contents}/openchamber.desktop \
      "$out/share/applications/openchamber.desktop"
    # The shipped Exec is `AppRun --no-sandbox %U`: a path relative to the
    # AppImage root, which means nothing once read from the profile. The
    # wrapper on PATH is the entry point and sets up the FHS environment the
    # AppRun prelude was standing in for. `--no-sandbox` is kept from upstream
    # so Electron's own sandbox does not fight bwrap.
    sed -i 's|^Exec=.*|Exec=openchamber --no-sandbox %U|' \
      "$out/share/applications/openchamber.desktop"
    install -Dm444 ${contents}/usr/share/icons/hicolor/512x512/apps/openchamber.png \
      "$out/share/icons/hicolor/512x512/apps/openchamber.png"
  '';
  meta = {
    description = "Agentic development environment front end over OpenCode";
    homepage = "https://openchamber.dev/";
    license = lib.licenses.mit;
    mainProgram = "openchamber";
  };
}
