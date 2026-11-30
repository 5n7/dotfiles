# Homebrew mas apps for the personal profile only; the work profile cannot use mas.
{ host }:
let
  masApps = {
    personal = {
      "Amazon Kindle" = 302584613;
      "RunCat Neo" = 6757801838;
      Xcode = 497799835;
    };
    work = { };
  };
in
masApps.${host.profile}
