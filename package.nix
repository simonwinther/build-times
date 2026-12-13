{ lib, rustPlatform }:
rustPlatform.buildRustPackage {
  pname = "build-times";
  version = "2.1.0";
  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./Cargo.toml
      ./Cargo.lock
      ./src
      ./benches
      ./examples
    ];
  };
  cargoLock.lockFile = ./Cargo.lock;
  cargoTestFlags = [ "--all-targets" ];
  meta = {
    description = "Chart and analyse NixOS build and activation durations in the terminal";
    homepage = "https://github.com/simonwinther/build-times";
    license = lib.licenses.mit;
    mainProgram = "build-times";
    platforms = lib.platforms.unix;
  };
}
