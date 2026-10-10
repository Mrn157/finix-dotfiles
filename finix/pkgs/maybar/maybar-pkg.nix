{
  lib,
  stdenv,
  fetchFromGitea,
  alsa-lib,
  bison,
  fcft,
  flex,
  json_c,
  libmpdclient,
  libyaml,
  meson,
  ninja,
  pipewire,
  pixman,
  pkg-config,
  pulseaudio,
  scdoc,
  tllist,
  udev,
  wayland,
  wayland-protocols,
  wayland-scanner,
  xcbutil,
  xcbutilcursor,
  xcbutilerrors,
  xcbutilwm,
  curl,
  waylandSupport ? true,
  x11Support ? true,
}:

assert (x11Support || waylandSupport);
stdenv.mkDerivation (finalAttrs: {
  pname = "maybar";
  version = "latest";

  src = fetchFromGitea {
    domain = "codeberg.org";
    owner = "mrn1";
    repo = "maybar";
    rev = "8c64279e0f988c779fc63b693ef3769f038d907d";
    hash = "sha256-HtXXUbIZsO/BEt2fF+4yDLt3W6qLVw521vOA9ynX/ec=";
  };

  outputs = [
    "out"
    "man"
  ];

  depsBuildBuild = [ pkg-config ];

  NIX_CFLAGS_COMPILE = "-Wno-error=stringop-truncation";

  nativeBuildInputs = [
    bison
    flex
    meson
    ninja
    pkg-config
    scdoc
    wayland-scanner
  ];

  buildInputs = [
    alsa-lib
    fcft
    json_c
    libmpdclient
    libyaml
    pipewire
    pixman
    pulseaudio
    tllist
    udev
    curl
  ]
  ++ lib.optionals waylandSupport [
    wayland
    wayland-protocols
  ]
  ++ lib.optionals x11Support [
    xcbutil
    xcbutilcursor
    xcbutilerrors
    xcbutilwm
  ];

  strictDeps = true;

  mesonBuildType = "release";

  mesonFlags = [
    (lib.mesonBool "werror" false)
    "-Dplugin-mpris=disabled"
  ];

  meta = {
    homepage = "https://codeberg.org/mrn1/maybar";
    description = "Modular status panel for X11 and Wayland";
    longDescription = ''
      maybar is a lightweight and configurable status panel (bar, for short) for
      X11 and Wayland, that goes to great lengths to be both CPU and battery
      efficient - polling is only done when absolutely necessary.

      It has a number of modules that provide information in the form of tags.
      For example, the clock module has a date tag that contains the current
      date.

      The modules do not know how to present the information though. This is
      instead done by particles. And the user, you, decides which particles (and
      thus how to present the data) to use.

      Furthermore, each particle can have a decoration - a background color or a
      graphical underline, for example.

      There is no support for images or icons. use an icon font (e.g. Font
      Awesome, or Material Icons) if you want a graphical representation.

      There are a number of modules and particles builtin. More can be added as
      plugins. You can even write your own!

      To summarize: a bar displays information provided by modules, using
      particles and decorations. How is configured by you.
    '';
    changelog = "https://codeberg.org/mrn1/maybar/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ ];
    platforms = lib.platforms.linux;
    mainProgram = "maybar";
  };
})
