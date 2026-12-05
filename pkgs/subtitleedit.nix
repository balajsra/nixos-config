{
  lib,
  stdenv,
  buildFHSEnv,
  copyDesktopItems,
  makeDesktopItem,
  ffmpeg,
  mpv-unwrapped,
  fontconfig,
  freetype,
  icu,
  libGL,
  libice,
  libsm,
  libx11,
  libxcursor,
  libxext,
  libxi,
  libxrandr,
  openssl,
  tesseract,
  zlib,
  src, # SubtitleEdit-Linux-x64.tar.gz as a plain file (tack "fixed" pin, unpack = "file")
}:

let
  version = "unstable";

  # The release is a .NET single-file bundle: the app is appended to the ELF
  # and located by file offsets, so the binary must stay byte-for-byte
  # untouched (no patchelf, no strip). We install it as-is...
  unwrapped = stdenv.mkDerivation {
    pname = "subtitleedit-unwrapped";
    inherit version src;

    dontUnpack = true;
    dontBuild = true;
    dontConfigure = true;
    dontPatchELF = true;
    dontStrip = true;

    nativeBuildInputs = [ copyDesktopItems ];

    installPhase = ''
      runHook preInstall

      # The tarball may or may not have a top-level directory, so find the exe.
      mkdir unpacked
      tar -xf "$src" -C unpacked
      exe=$(find unpacked -maxdepth 2 -type f -name SubtitleEdit | head -n1)
      [ -n "$exe" ] || { echo "SubtitleEdit executable not found in tarball" >&2; ls -R unpacked >&2; exit 1; }
      root=$(dirname "$exe")

      mkdir -p $out/lib/subtitleedit
      cp -r --no-preserve=mode "$root"/. $out/lib/subtitleedit/
      chmod +x $out/lib/subtitleedit/SubtitleEdit

      icon=$(find $out/lib/subtitleedit -maxdepth 3 -iname 'SE.png' | head -n1)
      if [ -n "$icon" ]; then
        install -Dm644 "$icon" $out/share/pixmaps/subtitleedit.png
      fi

      runHook postInstall
    '';

    desktopItems = [
      (makeDesktopItem {
        name = "subtitleedit";
        desktopName = "Subtitle Edit";
        comment = "The subtitle editor";
        exec = "subtitleedit %f";
        icon = "subtitleedit";
        categories = [
          "AudioVideo"
          "Video"
          "AudioVideoEditing"
        ];
      })
    ];
  };
in
# ...and run it in an FHS environment, where the stock loader path and
# /usr/lib exist, so the unpatched binary and anything it extracts at runtime work.
buildFHSEnv {
  pname = "subtitleedit";
  inherit version;

  targetPkgs = _: [
    stdenv.cc.cc.lib
    ffmpeg
    fontconfig
    freetype
    icu
    libGL
    libice
    libsm
    libx11
    libxcursor
    libxext
    libxi
    libxrandr
    mpv-unwrapped
    openssl
    tesseract
    zlib
  ];

  runScript = "${unwrapped}/lib/subtitleedit/SubtitleEdit";

  # Link individual files, not whole directories: a directory symlink collides
  # with other packages' share/ dirs when buildEnv merges them, and the icon
  # only exists if the tarball ships one.
  extraInstallCommands = ''
    mkdir -p $out/share/applications
    ln -s ${unwrapped}/share/applications/*.desktop $out/share/applications/
    if [ -e ${unwrapped}/share/pixmaps/subtitleedit.png ]; then
      mkdir -p $out/share/pixmaps
      ln -s ${unwrapped}/share/pixmaps/subtitleedit.png $out/share/pixmaps/
    fi
  '';

  meta = {
    description = "Subtitle editor";
    homepage = "https://github.com/SubtitleEdit/subtitleedit";
    license = lib.licenses.mit;
    mainProgram = "subtitleedit";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
