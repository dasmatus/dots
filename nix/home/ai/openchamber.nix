# OpenChamber — the desktop front end over an OpenCode 2 server. It has no
# plugin loader of its own: skills, subagents and MCP servers all come from
# the OpenCode config in ./opencode.nix, which this module deliberately does
# not duplicate. All this file adds is the GUI package (nix/packages/open-
# chamber.nix, also exposed as `packages.openchamber` for `nix build`).
{
  pkgs,
  lib,
  dots,
  ...
}:
{
  home.packages = lib.optionals dots.ai.openchamber [
    (pkgs.callPackage ../../packages/openchamber.nix { })
  ];
}
