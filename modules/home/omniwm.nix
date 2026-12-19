# OmniWM: Niri-inspired tiling window manager for macOS. https://omniwm.app
{
  config,
  lib,
  pkgs,
  ...
}:
let
  settings = import ./omniwm/settings.nix;
  settingsDirectory = "${config.xdg.configHome}/omniwm";

  # Renders a value the way OmniWM writes settings.luau, so a file it saves back
  # unchanged still compares equal.
  toLuau =
    indent: value:
    let
      inner = indent + "    ";
      block =
        lines:
        if lines == [ ] then
          "{}"
        else
          "{\n${lib.concatMapStrings (line: "${inner}${line},\n") lines}${indent}}";
      key =
        name: if builtins.match "[A-Za-z_][A-Za-z0-9_]*" name != null then name else "[${toLuau "" name}]";
    in
    if builtins.isAttrs value then
      block (lib.mapAttrsToList (name: v: "${key name} = ${toLuau inner v}") value)
    else if builtins.isList value then
      block (map (toLuau inner) value)
    else if builtins.isString value then
      "\"${lib.escape [ "\\" "\"" ] value}\""
    else if builtins.isFloat value then
      lib.removeSuffix ".0" (builtins.toJSON value)
    else
      builtins.toJSON value;

  settingsFile = pkgs.writeText "omniwm-settings.luau" ''
    --!strict
    local settings: OmniWMSettings = ${toLuau "" settings}
    return settings
  '';
  settingsPath = "${settingsDirectory}/settings.luau";
  shellFile = pkgs.writeText "omniwm-shell.luau" ''
    return ${toLuau "" (import ./omniwm/shell.nix settings)}
  '';
  shellPath = "${settingsDirectory}/shell/shell.luau";
in
{
  launchd.agents.omniwm = {
    enable = true;
    config = {
      Program = "/Applications/OmniWM.app/Contents/MacOS/OmniWM";
      RunAtLoad = true;

      # Allow quitting OmniWM without launchd immediately reopening it.
      KeepAlive = false;
    };
  };

  # Install before launchd starts OmniWM so the app never observes a partial file.
  home.activation.omniWMSettings =
    lib.hm.dag.entryBetween [ "setupLaunchAgents" ] [ "writeBoundary" ]
      ''
        # Copy rather than link: OmniWM saves Settings edits back into these files.
        install_omniwm_file() {
          if ! /usr/bin/cmp -s "$1" "$2"; then
            run mkdir -p "$(dirname "$2")"
            run cp -f "$1" "$2.home-manager-new"
            run chmod u+w "$2.home-manager-new"
            run mv -f "$2.home-manager-new" "$2"
          fi
        }

        install_omniwm_file ${settingsFile} ${lib.escapeShellArg settingsPath}
        install_omniwm_file ${shellFile} ${lib.escapeShellArg shellPath}
      '';
}
