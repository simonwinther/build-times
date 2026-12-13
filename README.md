# build-times

An interactive terminal analytics TUI and CLI report generator for NixOS build and activation durations.

```text
  ▍build-times sample.csv                                    1 Timeline   2 Statistics   3 Compare   ? help
 m metric build  f tool all  p period all  x failed hidden  s sort date ↑  w trend median(5)
 20 ok · 2 failed   p50 1m 31s 1m12–2m28   p90 3m 13s   last 1m 06s −27%   trend ↘ −43%/30d   outliers 1
 ╭ Build  ● Sat 12 Dec 20:20 nh  build 1m 06s  activate 17s ─────────────────── █ build  █ activ  ━ media ╮
 │12m┤                 ▲                                                                                  │
 │   │                ▃▃▃                                                                                 │
 │10m┤                ▅▅▅                                                                                 │
 │   │                ███                                                                                 │
 │ 8m┤                ███                                     ▂▂▂                                         │
 │   │                ███                                     ▅▅▅                                         │
 │ 6m┤                ███                                     ███                                         │
 │   │                ███                                     ███                                         │
 │ 4m┤                ███                                     ███                                         │
 │p90┄┄┄┄┄┄┄▄▄▄┄┄┄┄┄┄┄███┄┄▂▂▂┄┄▁▁▁┄┄┄┄┄┄┄▃▃▃┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄███┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄│
 │ 2m┤ ▅▅▅⠒⠊███⠉⠑▆▆▆⠒⠊███⠉⠉▆▆▆⠉⠉▅▅▅⠉⠑▇▇▇⠒⠊▇▇▇⠉⠑⠒⠒⠒⠒⠒▁▁▁⠤⣀⡀    ███                                         │
 │p50┄┄███┄┄███┄┄███┄┄███┄┄███┄┄███┄┄███┄┄███┄┄▇▇▇┄┄▆▆▆┄┄▅▅▅⠉⠉███⠉⠒▅▅▅⠒⠒▄▄▄⠒⠒▇▇▇⠒⠤▄▄▄⠤⠤▅▅▅⠤⠤▅▅▅⠤⠤▃▃▃⠤⠤▄▄▄┄│
 │  0┤ ███  ███  ███  ███  ███  ███  ███  ███  ███  ███  ███  ███  ███  ███  ███  ███  ███  ███  ███  ███ │
 │   18 Oct                   30 Oct                   14 Nov                   29 Nov                    │
 ╰───────────────────────────────────────────────────────────────────────── x: rebuild · y: linear · bars ╯
  Rebuilds · build ────────────────────────────────────────────────────────────────────────── 11–20 of 20
     # started ↑        tool       build activation    total                                    vs p50
    11 Sat 14 Nov 13:15 nh        1m 19s        14s   1m 33s ████▍                                −13%    │
    12 Tue 17 Nov 22:08 nh        7m 00s        34s   7m 34s ███████████████████████▌            +362%    │
    13 Fri 20 Nov 10:51 pinned    1m 12s        18s   1m 30s ████                                 −21%    │
    14 Mon 23 Nov 16:39 pinned    1m 08s        17s   1m 25s ███▊                                 −25%    │
    15 Thu 26 Nov 19:14 nh        1m 21s        20s   1m 41s ████▌                                −11%    │
    16 Sun 29 Nov 12:27 pinned    1m 04s        16s   1m 20s ███▋                                 −30%    █
    17 Wed 02 Dec 15:05 nh        1m 14s        19s   1m 33s ████▏                                −19%    █
    18 Sat 05 Dec 17:50 nh        1m 09s        18s   1m 27s ███▉                                 −24%    █
    19 Wed 09 Dec 11:33 pinned    1m 01s        15s   1m 16s ███▍                                 −33%    █
   ▶20 Sat 12 Dec 20:20 nh        1m 06s        17s   1m 23s ███▊                                 −27%    █
 j select  h by time  / filter  + zoom  c chart  i details  ⏎ log  b baseline  o outlier  e failure
```

## Features

- **Interactive TUI (3 tabs)** built with `ratatui`:
  - **Timeline (`1`)**: zoomable, pannable chart with stacked build/activation bars, line and dot views, linear or log scale, rebuild-order or wall-clock x-axis, rolling median/mean or level-shift overlays, sortable rebuild table, and per-rebuild detail pane.
  - **Statistics (`2`)**: percentiles (`min`, `p25`, `p50` with 95% confidence interval, `p75`, `p90`, `p95`, `max`, `mean`, `σ`), duration histogram, daily/weekly/monthly spreads, per-tool breakdown, outcome breakdown, and plain-language insights.
  - **Compare (`3`)**: side-by-side box plots and rank-based tests (Hodges–Lehmann shift + Mann–Whitney test) comparing before/after a pinned baseline, detected level shift, or `flake.lock` update, recent 7d/30d windows, or different rebuild tools.
- **Live query filter (`/`)**: filter rebuilds by words (`nh`, `nov`, `failed`), exclusions (`!word`), and duration bounds (`>5m`, `<30s`).
- **Background run-log enrichment**: reads `YYYYMMDDTHHMMSSZ-PID.log` files alongside `times.csv` without blocking startup, extracting Git revision, `flake.lock` changes, derivations built, store paths fetched, download size, NixOS system version, and failure reasons, with a built-in searchable log viewer (`Enter`).
- **Auto-reload**: watches `times.csv` and updates the view as new rebuilds are recorded.
- **Scriptable CLI output**: prints a clean text report automatically when piped (or with `--report`), and structured JSON with `--json`.

### Compare view

```text
 ╭ Compare · before / after ───────────────────────────────── v next comparison  b pin baseline  m metric ╮
 │ Split at the last level shift in build time                                                            │
 │                                                                                                        │
 │ A ■ before 20 Nov 10:51     12 runs · 18 Oct – 17 Nov                                                  │
 │ B ■ since 20 Nov 10:51      8 runs · 20 Nov – 12 Dec                                                   │
 │ build        A                 ├────────────███████┃████───────────────────────────────────────┤       │
 │              B      ├─██┃██──┤                                                                         │
 │   log             1m                       2m                               5m                         │
 │ activation   A          ├─────────────────█████████┃██████████──────────────────────────────────┤      │
 │              B     ├────██┃███────┤                                                                    │
 │                  15s              20s               25s               30s               35s            │
 │ total        A         ├──────█████┃███─────────────────────────────────────────────────────────┤      │
 │              B     ├┃█┤                                                                                │
 │                1m        2m        3m        4m         5m        6m        7m        8m        9m     │
 │                box: middle half · ┃ median · whiskers: 5th–95th percentile                             │
 │               n A   n B    p50 A    p50 B  median Δ  typical Δ  P(B>A)       test                      │
 │ build          12     8   2m 25s   1m 08s      −53%       −52%    0.01  p < 0.001                      │
 │ activation     12     8      24s      17s      −29%       −27%    0.10  p = 0.003                      │
 │ total          12     8   2m 50s   1m 26s      −49%       −48%    0.02  p < 0.001                      │
 │                                                                                                        │
 │ ● Since 20 Nov 10:51, build runs are typically 52% faster than before 20 Nov 10:51 (p < 0.001,         │
 │ unlikely to be chance).                                                                                │
 │ ● Since 20 Nov 10:51, activation runs are typically 27% faster than before 20 Nov 10:51 (p = 0.003,    │
 │ unlikely to be chance).                                                                                │
 │ ● Since 20 Nov 10:51, total runs are typically 48% faster than before 20 Nov 10:51 (p < 0.001,         │
 │ unlikely to be chance).                                                                                │
 ╰────────────────────────────────────────────────────────────────────────────────────────────────────────╯
```

## Quick start

Try it with the bundled sample history:

```sh
git clone https://github.com/simonwinther/build-times
cd build-times
nix run . -- examples/sample.csv
```

Or run directly from GitHub against your own `times.csv`:

```sh
nix run github:simonwinther/build-times
```

## Install

### Nix flake

Add `build-times` to your flake inputs:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    build-times = {
      url = "github:simonwinther/build-times";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, build-times, ... }: {
    # Use build-times.packages.${system}.default in environment.systemPackages
    # or home.packages, or apply build-times.overlays.default.
  };
}
```

Or install into your profile:

```sh
nix profile install github:simonwinther/build-times
```

### Cargo (from source)

Requires Rust 1.88+:

```sh
cargo build --locked --release
install -Dm755 target/release/build-times ~/.local/bin/build-times
```

## Usage

```text
Usage: build-times [OPTIONS] [TIMES.csv]

Arguments:
  [TIMES.csv]          Duration log [default: $XDG_STATE_HOME/nixos-rebuild/times.csv]

Options:
  -r, --report         Print a text report instead of the interactive view
                       (the default when stdin or stdout is not a terminal)
  -i, --interactive    Always open the interactive view
      --json           Print the analysis as JSON
  -t, --tool NAME      Only rebuilds recorded by NAME (e.g. pinned, nh)
  -s, --since WHEN     Only rebuilds started within a span (12h, 7d, 4w, 6m, 1y)
                       or on or after a date (2026-11-01)
  -u, --until DATE     Only rebuilds started before DATE
  -q, --filter QUERY   Only rebuilds matching QUERY: words such as nh, nov or
                       failed, !word to exclude, >5m and <30s for durations
  -m, --metric NAME    Start with build, activation or total [default: build]
  -x, --failed         Include failed rebuilds in the table and report rows
  -n, --last N         List only the latest N rebuilds in the report
      --no-logs        Do not read run logs for revisions and derivations
      --color WHEN     Colour the report: auto, always or never [default: auto]
  -h, --help           Show this help
  -V, --version        Show the version
```

Examples:

```sh
# Open the interactive TUI for the default log
build-times

# Compare only the last 30 days of nh rebuilds in a plain-text report
build-times --report --since 30d --tool nh

# Emit machine-readable analytics as JSON
build-times --json --since 90d
```

### Keybindings

Press `?` inside the TUI to open the full help overlay.

| Keys | Action |
| --- | --- |
| `1` / `2` / `3`, `Tab` / `Shift-Tab` | Switch between Timeline, Statistics, and Compare |
| `j` / `k` / `↑` / `↓` | Select next / previous row |
| `h` / `l` / `←` / `→` | Step to earlier / later rebuild chronologically |
| `o` / `O`, `e` / `E` | Jump to next / previous outlier or failed rebuild |
| `c`, `a`, `t`, `y`, `w` | Cycle chart style, stack activation, x-axis, log y-axis, trend line |
| `+` / `-`, `[` / `]`, `0` | Zoom, pan, and reset zoom |
| `/` | Filter rebuilds (`nh`, `!failed`, `>5m`, `<30s`) |
| `m`, `f`, `p`, `x`, `s` / `S` | Cycle metric, tool, period, show failures, sort column |
| `i` / `Space`, `Enter` | Inspect rebuild details / open searchable run log |
| `b`, `v` | Pin selected rebuild as baseline / cycle comparison mode |
| `r`, `q` / `Esc` | Reload / close overlay or quit |

## Recording rebuild durations

By default, `build-times` reads `$XDG_STATE_HOME/nixos-rebuild/times.csv` (falling back to `~/.local/state/nixos-rebuild/times.csv`).

### CSV format

Each line records one completed action (header optional):

```csv
started,operation,seconds,exit,via
2026-11-02T16:29:46Z,build,622,0
2026-11-02T16:40:21Z,activate,122,0
2026-11-04T10:00:00Z,build,90,0,nh
2026-11-04T10:01:30Z,activate,20,0,nh
```

- `started`: RFC 3339 timestamp (`YYYY-MM-DDTHH:MM:SSZ` preferred).
- `operation`: `build`, `activate`, `boot`, or `update` (other operations such as `sync` are ignored without error).
- `seconds`: non-negative integer duration.
- `exit`: process exit code (`0` = ok, `129`/`130`/`143` = interrupted, `137` = killed, other = failed).
- `via` *(optional)*: tool label (omitted defaults to `pinned`).

A successful `build` is automatically paired with the next successful `activate` or `boot` that precedes the following build.

### Recording `nixos-rebuild` runs

```bash
timed-rebuild() {
  local state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/nixos-rebuild"
  mkdir -p "$state_dir"
  local times="$state_dir/times.csv"
  local started status=0

  started="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  SECONDS=0
  nixos-rebuild build "$@" || status=$?
  printf '%s,build,%s,%s,nixos-rebuild\n' "$started" "$SECONDS" "$status" >> "$times"
  (( status == 0 )) || return "$status"

  started="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  SECONDS=0
  sudo nixos-rebuild switch "$@" || status=$?
  printf '%s,activate,%s,%s,nixos-rebuild\n' "$started" "$SECONDS" "$status" >> "$times"
  return "$status"
}
```

### Recording `nh os` runs (split into build + activation)

Because `nh os switch` creates the `--out-link` symlink right when the build finishes and before activation starts, its mtime lets a lightweight wrapper record separate `build` and `activate`/`boot` durations:

```bash
#!/usr/bin/env bash
set -euo pipefail
real_nh="/run/current-system/sw/bin/nh" # adjust to your real nh binary
args=("$@")

# Pass through anything other than `nh os build|switch|boot|test`
i=0
while (( i < ${#args[@]} )) && [[ ${args[i]} == -* ]]; do i=$((i + 1)); done
verb="${args[i+1]:-}"
if [[ "${args[i]:-}" != os || ! "$verb" =~ ^(build|switch|boot|test)$ ]]; then
  exec "$real_nh" "$@"
fi

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/nixos-rebuild"
mkdir -p "$state_dir"
times="$state_dir/times.csv"

link=
for ((j = i + 2; j < ${#args[@]}; j++)); do
  case "${args[j]}" in
    --) break ;;
    -o | --out-link) link="${args[j + 1]:-}" ;;
    --out-link=*) link="${args[j]#--out-link=}" ;;
    -o?*) link="${args[j]#-o}" ;;
  esac
done
if [[ -z "$link" ]]; then
  link="$state_dir/nh-result"
  args=("${args[@]:0:i+2}" --out-link "$link" "${args[@]:i+2}")
fi

record() { printf '%s,%s,%s,%s,nh\n' "$(date -u -d "@$1" +%Y-%m-%dT%H:%M:%SZ)" "$2" "$3" "$4" >> "$times"; }

start=$(date +%s)
status=0
"$real_nh" "${args[@]}" || status=$?
end=$(date +%s)
built=$(stat -c %Y -- "$link" 2>/dev/null) || built=0

if (( built >= start )); then
  record "$start" build $((built - start)) 0
  case "$verb" in
    switch | test) op=activate marker=/run/current-system ;;
    boot)          op=boot     marker=/nix/var/nix/profiles/system ;;
    *)             op= ;;
  esac
  if [[ -n "$op" ]] && { (( status != 0 )) || (( $(stat -c %Y -- "$marker" 2>/dev/null || echo 0) >= built )); }; then
    record "$built" "$op" $((end - built)) "$status"
  fi
elif (( status != 0 )); then
  record "$start" build $((end - start)) "$status"
fi
exit "$status"
```

### Optional run-log enrichment

If your wrapper tees run output into `$state_dir/YYYYMMDDTHHMMSSZ-<pid>.log` matching the `started` timestamp, `build-times` automatically extracts:

- `Revision: <git-rev>`
- `Lock SHA256: <sha256>` (detects `flake.lock` updates across builds)
- `Built system: /nix/store/...-nixos-system-<host>-<version>`
- Nix build/fetch plans (`these N derivations will be built:`, `these M paths will be fetched (X download, ...):`)
- Nix/Git error lines

## Development

```sh
cargo test --locked --all-targets
cargo bench --locked
nix flake check
```

## License

MIT — see [LICENSE](LICENSE).
