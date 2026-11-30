# Claude Code CLI, shared memory file, and repository skills.
# install-agent-extensions.sh adds external skills and plugins outside Nix.
# settings.json stays unmanaged because Claude Code rewrites it at runtime
# (effortLevel, model, plugin toggles, hook injection), so hooks ship in a
# local plugin instead.
{
  host,
  lib,
  pkgs,
  pkgs-unstable,
  ...
}:
let
  json = pkgs.formats.json { };

  hookScript =
    name:
    lib.getExe (
      pkgs.writeShellApplication {
        name = "claude-${name}";
        runtimeInputs = [
          pkgs.git
          pkgs.jq
          pkgs-unstable.git-wt
        ];
        text = builtins.readFile ./${name}.sh;
      }
    );

  commandHook = name: [
    {
      hooks = [
        {
          type = "command";
          command = hookScript name;
        }
      ];
    }
  ];

  plugin = pkgs.runCommand "claude-code-dotfiles-plugin" { } ''
    mkdir -p $out/.claude-plugin $out/hooks
    cp ${json.generate "plugin.json" { name = "dotfiles"; }} $out/.claude-plugin/plugin.json
    cp ${
      json.generate "hooks.json" {
        hooks = {
          WorktreeCreate = commandHook "worktree-create";
          WorktreeRemove = commandHook "worktree-remove";
        };
      }
    } $out/hooks/hooks.json
  '';
in
{
  programs.claude-code = {
    enable = true;
    package = pkgs.claude-code-minimal;
    # No import for ~/.claude/rules/pstack-models.md: Claude Code loads rules itself.
    context = builtins.readFile ../agents/AGENTS.md;
    skills = import ../agents/skills.nix { inherit host lib; };
    plugins = [ plugin ];
  };
}
