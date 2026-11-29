# Hardware configuration via nixos-facter, replaces the retired per-CPU-vendor
# nix/hosts/{intel,amd}.nix variants (git history). The facter NixOS modules
# ship in nixpkgs (auto-imported, namespace hardware.facter.*): a real report
# drives microcode, firmware, GPU initrd modules, amd_pstate, DHCP and
# hostPlatform. The installer generates nix/data/facter.json on the target; the
# committed stub ({}) keeps evaluation green with detection off. Adoption on
# an existing machine: sudo nixos-facter -o nix/data/facter.json, then rebuild.
#
# NVIDIA is deliberately not auto-configured upstream (facter filters out
# nouveau), so it is switched via if-then-else on the parsed report.
# PCI ids are decimal in facter reports: 4318 == 0x10de (NVIDIA).
{
  config,
  lib,
  ...
}:
let
  report = config.hardware.facter.report;
  hasNvidia = builtins.any (card: (card.vendor.value or 0) == 4318) (
    report.hardware.graphics_card or [ ]
  );
in
{
  hardware.facter.reportPath = ../data/facter.json;

  # The nvidia module gates the whole driver on this list containing "nvidia",
  # also on this Wayland-only Hyprland setup where no X server ever runs.
  # mkForce discards facter's own graphics-module contribution (it appends a
  # duplicate "modesetting" on real reports) so the flake checks hold on any machine.
  services.xserver.videoDrivers = lib.mkForce (if hasNvidia then [ "nvidia" ] else [ "modesetting" ]);

  # GTX 1660 SUPER = Turing TU116 → open kernel modules (upstream suggestion).
  hardware.nvidia =
    if hasNvidia then
      {
        open = true;
        modesetting.enable = true;
        powerManagement.enable = false;
      }
    else
      { };

  # The system ollama service used to live here (with a StaticUser/StateDirectory
  # dance to keep its models under the impermanence bind-mount). Local models
  # are now Unsloth Desktop's business, so there is no system daemon, no
  # port 11434 and no /var/lib/ollama persistence to carry.
  # Facter only enables this when the report lists a monitor; keep the old
  # hosts/{intel,amd}.nix guarantee unconditionally.
  hardware.graphics.enable = true;
}
