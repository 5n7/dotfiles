# User packages grouped by host: common packages plus the active profile's own group.
{
  host,
  inputs,
  pkgs,
  pkgs-unstable,
  ...
}:
let
  docker-client = pkgs.docker_29.override { clientOnly = true; };

  # Mole also ships `mo`, which would shadow k1low's `mo` from Homebrew, so expose `mole` only.
  mole = pkgs.runCommand "mole-${inputs.mole.packages.${pkgs.stdenv.hostPlatform.system}.mole.version}" { } ''
    mkdir -p $out/bin
    ln -s ${inputs.mole.packages.${pkgs.stdenv.hostPlatform.system}.mole}/bin/mole $out/bin/mole
  '';

  packages = with pkgs; {
    common = [
      bat
      btop
      buf
      inputs.codex-cli-nix.packages.${pkgs.stdenv.hostPlatform.system}.default
      colima
      docker-client
      docker-compose
      pkgs-unstable.dua
      eza
      fd
      ffmpeg
      gawk
      ghostscript
      pkgs-unstable.ghq
      pkgs-unstable.git-wt
      glow
      gnused
      gomi
      grpcurl
      imagemagick
      jnv
      jq
      pkgs-unstable.ko
      krew
      kubectl
      libpq
      mmv-go
      ripgrep
      pkgs-unstable.skaffold
      stylua
      pkgs-unstable.toolhive
      pkgs-unstable.tree-sitter
      wget
      xcodegen
      yazi
      yq
    ];
    personal = [
      mole
      # unstable's wrangler 4.93.0 fails to build (flaky EBADF during its DTS build),
      # so keep it on stable until nixpkgs-unstable ships a buildable revision.
      wrangler
    ];
    work = [
    ];
  };
in
{
  home.packages = packages.common ++ packages.${host.profile};
}
