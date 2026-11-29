# Rewrite of files/fish (deleted — see git history). Changes vs the original:
#   - the tty1 `exec startx` block is gone: GDM (nix/modules/desktop/desktop.nix)
#     owns session startup now, and startx is X11-only
#   - fastfetch replaces neofetch (removed from nixpkgs; fastfetch.nix owns
#     the config)
#   - starship init comes from programs.starship
#   - linuxbrew/bun/dotnet/Antigravity PATH cruft dropped (host-specific,
#     none of it exists on NixOS), along with conf.d/rustup.fish and the
#     vendored completions/bun.fish (neither tool is declared here)
#   - fish_variables dropped: its only content was BROWSER=brave-browser-stable,
#     a stale pre-migration value (Brave is back via brave.nix, but LibreWolf
#     stays the main browser); home.sessionVariables.BROWSER is the native
#     replacement if one is ever wanted
#   - the old `claude-dev` function is now `oc-dev`, riding the `oc` OpenCode
#     front; the ollama-wrapped `codex` alias is gone with the ollama service
#     (Codex is just `codex` on PATH). Both exist only when their dots.ai.*
#     toggle is on — no `echo 'not enabled'` stub aliases, same as the rest
#     of nix/home.
{
  lib,
  dots,
  ...
}:
{
  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };
  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      set -g fish_greeting
      fastfetch
    '';

    shellAliases = {
      cat = "bat --paging=never";
      ls = "eza -lhi --git --icons always";
      cd = "z";
    }
    // lib.optionalAttrs dots.ai.unslothDesktop {
      unsloth = "unsloth-desktop";
    };

    functions = lib.optionalAttrs (dots.ai.openchamber || dots.ai.opencode) {
      # OpenCode's `run --auto` is the counterpart of Claude's
      # `--dangerously-skip-permissions`: auto-approve everything except
      # explicitly denied permissions. There is no append-system-prompt flag,
      # so the standing instructions ride as the first message argument.
      oc-dev = ''
        set -l system_prompt "Always write tests, benchmarks, and documentation for any code you produce. When scripting is needed, prefer Python, TypeScript, or another scripting language over Bash — only use Bash as a last resort. When your task involves inspecting, testing, or automating a web application, use Playwright rather than curl or manual HTTP calls. Always use Bun instead of Node.js for running scripts, installing packages, and executing JavaScript or TypeScript. When writing TypeScript, use @types/bun for type definitions instead of @types/node. Escalate with run0, not sudo — run0 goes through systemd and polkit instead of a setuid binary, and is passwordless for wheel on this machine. sudo-rs still works as a fallback if run0 is unavailable. When you need to ask the user a question or present options to choose from, use the chat's choice UI — never write out options as text and ask the user to type their choice."
        oc --auto $system_prompt $argv
      '';
    };
  };
}
