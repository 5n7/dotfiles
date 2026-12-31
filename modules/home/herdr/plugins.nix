# Plugin catalog linked into the herdr server on activation. Attribute names
# are plugin ids from each herdr-plugin.toml.
#
# mkReleasePlugin takes upstream source plus a published aarch64-darwin binary.
# `herdr plugin install` would clone into ~/.config/herdr/plugins/github and run
# the manifest's [[build]] step in place, inheriting launchd's PATH (no cargo,
# no bun). Linking a store path skips that.
{
  inputs,
  lib,
  pkgs,
}:
let
  inherit (import ./plugin-builders.nix { inherit lib pkgs; }) mkReleasePlugin;

  extensions = inputs.herdr-extensions.packages.${pkgs.stdenv.hostPlatform.system};

  plugin =
    id: package: enabled:
    assert lib.assertMsg (package.pluginId == id) ''
      catalog id ${id} does not match package manifest id ${package.pluginId}
    '';
    {
      inherit package enabled;
    };
in
{
  herdr-even-layout = plugin "herdr-even-layout" extensions.plugin-even-layout true;

  herdr-navigator = plugin "herdr-navigator" (mkReleasePlugin {
    pname = "herdr-navigator";
    version = "0.3.6";
    src = inputs.herdr-navigator;
    url = "https://github.com/thanhdat77/herdr-navigator/releases/download/v0.3.6/herdr-navigator-macos-aarch64.tar.gz";
    hash = "sha256-kcqJEj/YiupIk9u3JiNl3Rs0v0xgbhgDaB+kesppiGU=";
    tarMember = "herdr-navigator/herdr-navigator";
    binaryPath = "target/release/herdr-navigator";
  }) true;

  # The manifest's own [[build]] step (./scripts/install-binary.sh) only
  # downloads this release tarball, so it is skipped and the binary installed
  # here instead.
  "rmarganti.herdr-pluck" = plugin "rmarganti.herdr-pluck" (mkReleasePlugin {
    pname = "herdr-pluck";
    version = "0.3.2";
    src = inputs.herdr-pluck;
    url = "https://github.com/rmarganti/herdr-pluck/releases/download/v0.3.2/herdr-pluck-v0.3.2-aarch64-apple-darwin.tar.gz";
    hash = "sha256-PB8AuTCdszHv1V+sn2balB0LB/iCUicmqi0rC/J8Z/o=";
    tarMember = "herdr-pluck";
    binaryPath = "bin/herdr-pluck";
  }) true;
}
