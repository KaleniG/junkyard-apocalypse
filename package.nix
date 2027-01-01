{ lib
, stdenv
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libx11
, libxrandr
, libnotify
, p7zip
, util-linux
, xdotool
, xwayland
, zenity
, bash
, iproute2
  # Where the game is kept, e.g. "$HOME/Games/JunkyardApocalypse".
  # null: ~/.local/share/junkyard-apocalypse
, gameFolder ? null
}:

let
  wrapperArgs = [
    "--set" "JUNKYARDAPOCALYPSE_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool xwayland zenity bash iproute2
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export JUNKYARDAPOCALYPSE_DIR="''${JUNKYARDAPOCALYPSE_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "junkyard-apocalypse";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./junkyard-apocalypse ./icon.png ./bars.c ./frame.c ./cover.c ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 libxrandr ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -o bars bars.c -lX11
    $CC -O2 -Wall -Wextra -shared -fPIC -o frame.so frame.c -ldl
    $CC -O2 -Wall -Wextra -o cover cover.c -lX11 -lXrandr
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "junkyard-apocalypse";
      desktopName = "Junkyard Apocalypse";
      comment = "The last robot fights for the junkyard";
      exec = "junkyard-apocalypse choose";
      icon = "junkyard-apocalypse";
      categories = [ "Game" ];
      startupWMClass = "junkyard apocalypse.exe";
      actions.full = { name = "Play in Full Screen"; exec = "junkyard-apocalypse play"; };
      actions.window = { name = "Play in a Small Window"; exec = "junkyard-apocalypse window"; };
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 junkyard-apocalypse $out/bin/junkyard-apocalypse
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/junkyard-apocalypse.png
    install -Dm755 bars $out/libexec/junkyard-apocalypse/bars
    install -Dm755 frame.so $out/libexec/junkyard-apocalypse/frame.so
    install -Dm755 cover $out/libexec/junkyard-apocalypse/cover
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/junkyard-apocalypse ${lib.escapeShellArgs wrapperArgs} --set JUNKYARDAPOCALYPSE_BARS $out/libexec/junkyard-apocalypse/bars --set JUNKYARDAPOCALYPSE_FRAME $out/libexec/junkyard-apocalypse/frame.so --set JUNKYARDAPOCALYPSE_COVER $out/libexec/junkyard-apocalypse/cover
  '';

  meta = {
    description = "Setup and launcher for Junkyard Apocalypse (2004) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/junkyard-apocalypse";
    license = lib.licenses.mit;
    mainProgram = "junkyard-apocalypse";
    platforms = [ "x86_64-linux" ];
  };
}
