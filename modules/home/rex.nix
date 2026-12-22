# Rex terminal multiplexer, installed as the rex-app Homebrew cask. https://www.superlogical.com/rex
# The theme, TokyoNight Storm imported from ghostty, is app state that this
# module does not declare.
{ inputs, ... }:
{
  # Rex does not watch init.lua, so a switch that changes it reloads the server.
  xdg.configFile."rex/init.lua" = {
    source = ./rex/init.lua;
    onChange = ''
      /opt/homebrew/bin/rex config reload >/dev/null 2>&1 || true
    '';
  };

  xdg.dataFile."rex-luals".source = "${inputs.rex-luals}/library";
  xdg.configFile."rex/.luarc.json".source = ../../.luarc.json;

  targets.darwin.defaults."com.superlogical.rex" = {
    # The font herdr app uses.
    "Workspace.terminalFontName" = "0xProto Nerd Font";
    "Workspace.terminalFontPointSize" = 12.0;

    # Unfocused panes fade to 0.7 by default.
    "Workspace.inactivePaneContentOpacity" = 0.8;
    "Workspace.inactivePaneSurfaceOpacity" = 0.8;

    # Option sends Alt, so chords like Claude Code's alt+p reach the program.
    "Workspace.terminalOptionKeyBehavior" = "actsAsAlt";
  };
}
