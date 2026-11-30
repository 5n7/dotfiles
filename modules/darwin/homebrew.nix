# Homebrew packages, taps, and casks.
{ host, ... }:
{
  homebrew = {
    enable = true;

    onActivation = {
      upgrade = true;
      cleanup = if host.profile == "work" then "none" else "uninstall";
    };

    taps = [
      "amalucelli/tap"
      "anomalyco/tap"
      "datadog-labs/pack"
      "k1low/tap"
    ];

    brews = import ../../hosts/brews.nix { inherit host; };

    casks = import ../../hosts/casks.nix { inherit host; };

    masApps = import ../../hosts/mas.nix { inherit host; };
  };
}
