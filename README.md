# build-times

A terminal UI for seeing how long your NixOS rebuilds take.

![Timeline tab](docs/assets/timeline.png)

Give it a CSV of rebuild timings and it charts build and activation time per
rebuild, works out percentiles and trends, and compares one set of rebuilds
with another: before and after a `flake.lock` update, the last 30 days against
the 30 before, or `nh` against plain `nixos-rebuild`. It doesn't time anything
itself; a small wrapper around your rebuild command writes the CSV.

## Try it

```sh
git clone https://github.com/simonwinther/build-times
cd build-times
nix run . -- examples/sample.csv
```

`1`, `2` and `3` switch tabs, `/` filters (`nh`, `!failed`, `>5m`), `Enter`
opens a rebuild's log and `?` lists the rest.

![Statistics tab](docs/assets/statistics.png)

![Compare tab](docs/assets/compare.png)

## Recording rebuilds

build-times reads `$XDG_STATE_HOME/nixos-rebuild/times.csv`
(`~/.local/state/nixos-rebuild/times.csv` by default) or the file you pass it.
Each line is one build or activation:

```csv
started,operation,seconds,exit,via
2026-11-02T16:29:46Z,build,622,0
2026-11-02T16:40:21Z,activate,122,0
2026-11-04T10:00:00Z,build,90,0,nh
2026-11-04T10:01:30Z,activate,20,0,nh
```

`operation` is `build`, `activate`, `boot` or `update`, and `exit` is the exit
code. `via` names the tool and defaults to `nixos-rebuild`. A build and the
activation after it count as one rebuild. The header is optional.

Two wrappers that write this file:

- [`examples/timed-rebuild.sh`](examples/timed-rebuild.sh) runs
  `nixos-rebuild build` with your arguments, then switches to the result.
- [`examples/nh-timed.sh`](examples/nh-timed.sh) wraps `nh os` and splits each
  run where the build finishes. Alias `nh` to it.

If your wrapper also saves each run's output beside the CSV as
`YYYYMMDDTHHMMSSZ-PID.log`, named after `started`, build-times picks up the
number of derivations built, the download size and error lines from Nix's
output. It also reads `Revision:`, `Lock SHA256:` and `Built system:` lines if
the wrapper prints them; comparing across `flake.lock` updates needs the lock
hash.

## Install

Add the flake as an input:

```nix
inputs.build-times = {
  url = "github:simonwinther/build-times";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Then put `build-times.packages.${pkgs.stdenv.hostPlatform.system}.default` in
`environment.systemPackages` or `home.packages`, or apply
`build-times.overlays.default`.

Without Nix, `cargo install --locked --path .` needs Rust 1.88 or newer.

## Usage

```sh
build-times                        # interactive view of the default file
build-times --since 30d --tool nh  # only nh rebuilds from the last 30 days
build-times | less                 # piped output is a plain text report
build-times --json                 # the analysis as JSON
```

`build-times --help` lists every option.

## License

MIT
