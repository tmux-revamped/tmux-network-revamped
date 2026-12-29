# Changelog

## [2.1.0](https://github.com/tmux-revamped/tmux-network-revamped/compare/v2.0.1...v2.1.0) (2026-12-29)

### Bug Fixes

* **ci:** keep node_modules out of coverage gate ([b9f9a74](https://github.com/tmux-revamped/tmux-network-revamped/commit/b9f9a748d4b71419bebc40016c69a956964d192e))
* offer no file after a fish option's value ([6d5872b](https://github.com/tmux-revamped/tmux-network-revamped/commit/6d5872b6db7d42ac68dc09b696b83775cca01126))

### Features

* draw shorter network forms on narrow clients ([fc11636](https://github.com/tmux-revamped/tmux-network-revamped/commit/fc116367318a9b85e80c45d0cb458fa0b252c51b))
* drop detail placeholders on narrow clients ([f114f26](https://github.com/tmux-revamped/tmux-network-revamped/commit/f114f26b3ccb8286c1e955fafe4f08dbd14887cf))
* notify when the network goes offline ([f17ac1b](https://github.com/tmux-revamped/tmux-network-revamped/commit/f17ac1b856f816314d8197e66c5231f9eb35bb1b))

## [2.0.1](https://github.com/tmux-revamped/tmux-network-revamped/compare/v2.0.0...v2.0.1) (2026-11-30)

### Bug Fixes

* meet the family's lint and test rules ([e24de50](https://github.com/tmux-revamped/tmux-network-revamped/commit/e24de50edf950f5b117d3a7c9e7e9e91497230e2))

## [2.0.0](https://github.com/tmux-revamped/tmux-network-revamped/compare/v1.5.0...v2.0.0) (2026-11-19)

* feat!: rewrite the plugin in POSIX sh ([eea2333](https://github.com/tmux-revamped/tmux-network-revamped/commit/eea2333ad7ab597b19d9da1af507d6181bad0456))

### Bug Fixes

* double the percent sign in a status job ([92e18e4](https://github.com/tmux-revamped/tmux-network-revamped/commit/92e18e4af9cb3735ff7da704a680ae239c855e6d))
* fold a table wider than the terminal ([3e6d669](https://github.com/tmux-revamped/tmux-network-revamped/commit/3e6d6694c1fef883024b65275acd4c88995da8f1))
* read a smoothing weight with leading zeros ([f4bdb59](https://github.com/tmux-revamped/tmux-network-revamped/commit/f4bdb59b14c8e498edd3acd09fed78b3d808fb90))
* read the environment to the end ([fc090fc](https://github.com/tmux-revamped/tmux-network-revamped/commit/fc090fc9ff32779ad0e271e91c944b781ed6bd52))
* read the grep of macOS as bsd in doctor ([6ea0fe7](https://github.com/tmux-revamped/tmux-network-revamped/commit/6ea0fe763d078b6567865cbdc5704216387fe9c8))
* stop a recording that hangs ([c7d93a6](https://github.com/tmux-revamped/tmux-network-revamped/commit/c7d93a6938b42be952a55bdf5f713bfebf4eaa4f))

### Features

* add a shared desktop notifier ([af9fa3c](https://github.com/tmux-revamped/tmux-network-revamped/commit/af9fa3c5a7e1dc49430e2d3f5f4ba31cf1fb42be))
* **family:** accept bot updates in the audit ([def37e4](https://github.com/tmux-revamped/tmux-network-revamped/commit/def37e40920e4b076a9d3db6f39e85d7943024ee))
* name unknown setting values in doctor ([41e7e1a](https://github.com/tmux-revamped/tmux-network-revamped/commit/41e7e1a57f2d1217646b012ce1bc1c87c4924b67))

### BREAKING CHANGES

* src/network.sh is gone, so a status line that calls
it by hand must call bin/network-revamped status NAME, and loading
the plugin again rewrites the placeholders. bash is no longer
needed. prefix M-e is bound to the detail popup unless something
else holds it; @net_revamped_popup_key set to off binds nothing. A
tmux option set to nothing now means its default, so a label set
to nothing keeps its nerd glyph and an online text set to nothing
prints the default text. The cached
options of a probe are filled only while its placeholder is in the
status line. With neither netstat nor ss, #{net_connections} is
empty instead of 0.

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.5.0] - 2026-10-27

### Added

* `@net_revamped_render 'options'` replaces the `#()` calls with tmux option
  reads, written by one background process per server every
  `@net_revamped_interval` seconds, 2 by default. tmux reruns a `#()` call on every redraw, so a
  shared bar ran each one about once a second and painted values one by one.
* `@net_revamped_fixed_width 'on'` pads each value to its widest form, and
  `@net_revamped_<metric>_width` sets one metric's width, so a value changing
  length no longer shifts the rest of the status line.
* `@net_revamped_precision`, the decimal places for the rates. A rate that
  rounds to 1000 or more moves up a unit, through GB/s.
* `@net_revamped_smoothing`, an exponential moving average over the rates, so
  bursty traffic reads as a trend instead of jumping every sample. Off by
  default.
* Metric labels. `@net_revamped_<metric>_label` prints an icon or word before a value
  only when the value is not empty, and `@net_revamped_icons` set to `nerd` labels
  every metric from a Nerd Font set. The default adds no labels.

### Changed

* A metric label is read through the option snapshot, and whether a label is
  set to empty is checked once per background process instead of with a tmux
  call on every tick. Padding counts characters in the shell instead of a
  three-process pipeline per value.
* The options-mode background process reads every option it needs in one tmux
  call per tick, sends its cache writes and published values in a second, and
  keeps its functions out of the environment of the commands it runs. Options
  mode ticks every `@net_revamped_interval` seconds.

### Fixed

* A plugin directory whose path holds a space or an `&` broke every status-line
  placeholder, because the path reached `/bin/sh` unquoted. The path is now
  shell-quoted.
* On bash 5.2 and later, a plugin path containing `&` was rewritten while
  placeholders were replaced, because `&` in a replacement stands for the
  matched text. The entry point now turns that behaviour off.
* `#{net_online}` showed `off` when the reachability probe was disabled, which
  read as an outage. It is now empty until `@net_revamped_online_enabled` is
  `1`.
* On macOS, an interface without a hardware address, such as a `utun` VPN
  tunnel, has one column fewer in `netstat -ib`, so packet counts were read as
  byte counts. The byte columns are now counted from the end of the row.
* When the default route disappeared, the worker stopped before the
  reachability probe, so `#{net_online}` kept showing `on` and the rates froze
  at their last value. The probes now always run, and unreadable counters
  blank the rates.
* An SSID, VPN name, or LAN address containing `#` was expanded by tmux as a
  format, so a network named `#(cmd)` ran a command. Every `#` in those values
  is now doubled before it reaches the status line.
* In options mode, running the entry point a second time, as two overlapping
  config reloads do, found no placeholders left in the status line and
  published nothing, which froze every value. A metric whose option read is
  already on the status line now counts as used.
* The Wi-Fi, SSID, LAN IP, VPN and connection probes refreshed on every
  sample, and the Wi-Fi and SSID probes run `system_profiler`, about 0.16 s of
  CPU each. They now refresh every 30 seconds, set per probe with
  `@net_revamped_<probe>_interval`.
* A comma-decimal locale printed rates as `2,0KB/s`. The formatter now runs
  under the C locale.
* The rate divided by whole seconds between samples taken two to five seconds
  apart, so a sample 2.9 seconds after the last one was divided by 2 and read
  about 45 percent high. Samples are now timed in milliseconds from bash 5's
  `EPOCHREALTIME`, falling back to whole seconds on older bash.
* Switching from options mode back to jobs mode left the background process
  running. Jobs mode now releases it, and it exits on its next tick.

## [1.4.0] - 2026-06-29

### Added

* `#{net_ssid}` shows the current Wi-Fi network name. macOS reads the
  `system_profiler SPAirPortDataType` current-network block, and Linux prefers
  `iwgetid -r` with an `iw dev link` fallback. Each probe is feature-detected
  and the token is empty when no tool reports a network.
* `#{net_online}` is now wired into the status interpolation, so the documented
  reachability token renders.

### Changed

* The heavy opt-in probes `#{net_ping}`, `#{net_public_ip}`, and `#{net_online}`
  refresh on their own intervals instead of the fast speed cadence. New options
  `@net_revamped_ping_interval`, `@net_revamped_public_ip_interval`, and
  `@net_revamped_online_interval` default to 15, 300, and 30 seconds, so speed
  stays responsive while a slow probe no longer fires on every sample.

## [1.3.0] - 2026-06-23

### Added

* `#{net_online}` reachability indicator. It probes over HTTP first, which keeps
  working on corporate networks that drop ICMP, and falls back to ping when curl
  is missing. Opt-in via `@net_revamped_online_enabled` (upstream
  tmux-online-status #16).

### Changed

* Reviewed the upstream tmux-net-speed and tmux-online-status issues. Throughput
  is measured on the single default-route interface, so bonded interfaces are
  never double-counted (#12), and the worker runs once per refresh with no
  process leak. Wi-Fi signal (#13) and macOS support are already shipped.

## [1.2.0] - 2026-06-20

### Added

* LAN IPv4 `#{net_ip}` of the active interface, from `ipconfig getifaddr` on
  macOS and `ip addr show` on Linux.
* Human VPN connection name `#{net_vpn_name}`, from `scutil --nc list` on macOS
  and `nmcli` on Linux. Both run as cheap local probes that always refresh.

## [1.1.0] - 2026-06-20

### Added

* VPN interface `#{net_vpn}` and established-connection count `#{net_connections}`,
  both from cheap local probes that always run.
* Wifi signal strength `#{net_wifi}` in dBm, from system_profiler on macOS and
  /proc/net/wireless on Linux.
* Opt-in `#{net_ping}` latency and `#{net_public_ip}`, gated behind options since
  they make network calls, and run only inside the background worker.

## [1.0.0] - 2026-06-19

### Added

* Network throughput placeholders: `#{net_download}`, `#{net_upload}`,
  `#{net_speed}`, `#{net_fg_color}`, `#{net_bg_color}`.
* Non-blocking design: counters are read in a background worker and the rate is
  read from a tmux user-option. The previous counters are stored in tmux options
  too, so the delta is computed without any temp file.
* macOS via `netstat -ib`, Linux via `/proc/net/dev`, with default-route
  interface detection.
* Configurable interface, interval, format, and color thresholds.
