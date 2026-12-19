# Homebrew casks grouped by host: common casks plus the active profile's own group.
{ host }:
let
  casks = {
    common = [
      {
        name = "amalucelli/tap/dffy";
        trusted = true;
      }
      "claude"
      "dockdoor"
      "gcloud-cli"
      "ghostty"
      "google-chrome"
      "herdr-app"
      "karabiner-elements"
      "meetingbar"
      "omniwm"
      "scroll-reverser"
      "slack"
      "spotify"
      "vicinae"
    ];
    personal = [
      "1password"
      "1password-cli"
      "adobe-creative-cloud"
      "block-buzz"
      "brave-browser"
      "claude-duet"
      "cursor-cli"
      "elecom-mouse-util"
      "grok-bot"
      "grok-build"
      "keyboardcleantool"
      "ngrok"
      "notion"
      "raspberry-pi-imager"
      "rex-app"
      "tailscale-app"
      "vlc"
      "voiceink"
    ];
    work = [
      "caffeine"
      "linear"
      "zoom"
    ];
  };
in
casks.common ++ casks.${host.profile}
