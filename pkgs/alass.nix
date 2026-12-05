{
  lib,
  rustPlatform,
  makeWrapper,
  ffmpeg,
  src,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "alass";
  version = "unstable-${src.shortRev or "unknown"}";

  inherit src;

  # Read the crate versions and checksums straight from the pinned source's
  # Cargo.lock, so no cargoHash has to be maintained by hand. Only git
  # dependencies would need extra info; allowBuiltinFetchGit covers those
  # without a hash.
  cargoLock = {
    lockFile = "${finalAttrs.src}/Cargo.lock";
    allowBuiltinFetchGit = true;
  };

  # The repo is a cargo workspace (alass-core + alass-cli); build only the CLI.
  cargoBuildFlags = [
    "-p"
    "alass-cli"
  ];

  # Tests need video files / ffmpeg, which aren't suitable for the sandbox.
  doCheck = false;

  nativeBuildInputs = [ makeWrapper ];

  # The voice-activity module is written in C; stdenv already provides a compiler.

  postInstall = ''
    # README recommends aliasing `alass` to `alass-cli`; ship it as a symlink.
    ln -s alass-cli $out/bin/alass

    # alass shells out to ffmpeg/ffprobe; point it at the Nix store copies.
    wrapProgram $out/bin/alass-cli \
      --set-default ALASS_FFMPEG_PATH  ${lib.getExe' ffmpeg "ffmpeg"} \
      --set-default ALASS_FFPROBE_PATH ${lib.getExe' ffmpeg "ffprobe"}
  '';

  meta = {
    description = "Automatic Language-Agnostic Subtitle Synchronization";
    homepage = "https://github.com/kaegi/alass";
    license = lib.licenses.gpl3Only;
    mainProgram = "alass";
    platforms = lib.platforms.unix;
  };
})
