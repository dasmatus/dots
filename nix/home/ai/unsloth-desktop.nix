# Unsloth Desktop — the local-model/fine-tuning GUI from unslothai. nixpkgs in
# this flake's pinned revision already carries a hash-checked 0.1.808-beta
# package (AppImage wrapped in a bwrap FHS), so there is nothing to invent
# here: use it rather than a hand-rolled fetch of a newer upstream tag.
#
# Unsloth loads SKILL.md directories from ~/.agents/skills, ~/.claude/skills
# or the root named by UNSLOTH_STUDIO_SKILLS_HOME. Symlinks are used instead
# of the env var because the variable has to reach the GUI's backend process,
# which is not guaranteed when the launcher is a bwrap wrapper. Point at the
# repo's real skills/ tree: plugins/dots-skills/ is a Claude plugin manifest
# plus agent descriptions, with no SKILL.md bodies at all.
{
  pkgs,
  lib,
  dots,
  ...
}:
let
  repoSkills = ../../../skills;

  # Listed by hand, as in codex.nix: each name becomes a directory under
  # ~/.agents/skills with a symlinked SKILL.md inside. The root skill is the
  # router that tells the model which of these guides to read, so it gets a
  # directory of its own named `skills`.
  skillDirs = [
    "automated-device-porting"
    "brainstorming-addon"
    "c-compiler-preference"
    "dodging-cdb"
    "model-hierarchy"
    "nix-flake-preference"
    "planning-over-brainstorming"
    "skill-template"
    "subagent-driven-by-default"
    "unslopping-memory"
    "writing-good-code"
    "writing-good-cpp"
    "writing-good-installer"
    "writing-good-rs"
    "writing-good-web"
  ];
  skillFiles =
    lib.listToAttrs (
      map (
        name:
        lib.nameValuePair ".agents/skills/${name}/SKILL.md" {
          source = "${repoSkills}/${name}/SKILL.md";
        }
      ) skillDirs
    )
    // {
      ".agents/skills/skills/SKILL.md".source = "${repoSkills}/SKILL.md";
    };
in
{
  home.packages = lib.optionals dots.ai.unslothDesktop [ pkgs.unsloth-desktop ];
  home.file = lib.mkIf dots.ai.unslothDesktop skillFiles;
}
