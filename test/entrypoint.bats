#!/usr/bin/env bats

# shellcheck source=test/server_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/server_helpers.bash"

bats_require_minimum_version 1.5.0

everything() {
  local options
  options=$(tmux show-options -g)
  grep -vE '@net_revamped_(download|upload|total|down_smooth|up_smooth|sample_ms|rx_raw|tx_raw|[a-z_]+_ts|download_lock) ' <<<"${options}"
  tmux list-keys
}

@test "entrypoint - git tracks the entry point and the tool as executable" {
  # Arrange
  local modes

  # Act
  modes=$(git -C "${ROOT}" ls-files --stage -- network-revamped.tmux bin/network-revamped)

  # Assert
  run awk '$1 != "100755" { bad++ } END { print NR ":" bad + 0 }' <<<"${modes}"
  [[ "${output}" == "2:0" ]]
}

@test "entrypoint - loading binds the popup on M-e and turns the placeholder into its job, which shows the rates" {
  # Arrange
  local keys
  tmux set-option -g status-right '#{net_speed} end'
  tmux set-option -g @revamped_breakpoints off

  # Act
  load_plugin

  # Assert
  keys=$(prefix_keys)
  run grep -c -x 'M-e' <<<"${keys}"
  [[ "${output}" == "1" ]]
  run tmux show-option -gqv status-right
  [[ "${output}" == "#('${ROOT}/bin/network-revamped' status speed) end" ]]
  wait_for host_shows "100.0KB/s 25.0KB/s end"
}

host_walk() {
  while [[ "$#" -ge 2 ]]; do
    command tmux -S "${HOST}" resize-window -t host -x "$1"
    wait_for host_shows "$2" && printf '%s|' "$1"
    shift 2
  done
}

@test "entrypoint - a client draws the full, medium and compact forms as its width crosses the breakpoints" {
  # Arrange
  stand_in curl 'exit 0'
  tmux set-option -g @net_revamped_online_enabled 1
  tmux set-option -g status-right '[#{net_speed}][#{net_online}][#{net_ssid}]'
  load_plugin

  # Act
  run host_walk 250 '[100.0KB/s 25.0KB/s][on][Cafe #S]' 150 '[100.0KB/s 25.0KB/s][on][]' 90 '[100.0K 25.0K][][]'

  # Assert
  [[ "${output}" == "250|150|90|" ]]
}

@test "entrypoint - a client draws the label at full width, drops it in the shorter forms and shortens the value at compact width" {
  # Arrange
  tmux set-option -g @net_revamped_download_label D
  tmux set-option -g @net_revamped_medium 'download ip'
  tmux set-option -g @net_revamped_compact 'download ip'
  tmux set-option -g status-right '[#{net_download}][#{net_ip}]'
  load_plugin

  # Act
  run host_walk 250 '[D 100.0KB/s][10.0.0.7]' 150 '[100.0KB/s][10.0.0.7]' 90 '[100.0K][.7]'

  # Assert
  [[ "${output}" == "250|150|90|" ]]
}

@test "entrypoint - loading twice changes nothing" {
  # Arrange
  local before after
  tmux set-option -g status-right '#{net_speed} end'
  load_plugin
  before=$(everything)

  # Act
  load_plugin

  # Assert
  after=$(everything)
  [[ "${before}" == "${after}" ]]
}

@test "entrypoint - a Wi-Fi name that holds a tmux format is shown as text" {
  # Arrange
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '#{net_ssid} #{net_wifi} end'

  # Act
  load_plugin

  # Assert
  wait_for host_shows "Cafe #S -52dBm end"
}

@test "entrypoint - in the nerd set a label set to nothing on a real server means the default, so every metric keeps its glyph" {
  # Arrange
  tmux set-option -g @net_revamped_icons nerd
  tmux set-option -g @net_revamped_ssid_label ''
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '#{net_ssid} #{net_wifi} end'

  # Act
  load_plugin

  # Assert
  wait_for host_shows $'\xf3\xb0\x96\xa9 Cafe #S \xf3\xb0\x96\xa9 -52dBm end'
}

@test "entrypoint - a format given in the environment reaches the status job with its percent signs whole" {
  # Arrange
  tmux set-environment -g NETWORK_REVAMPED_SPEED_FORMAT 'down %s up %s'
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '#{net_speed} end'

  # Act
  load_plugin

  # Assert
  wait_for host_shows "down 100.0KB/s up 25.0KB/s end"
}

@test "entrypoint - a checkout whose path holds a space, a quote, a hash and a percent sign loads, shows the rates and takes its key" {
  # Arrange
  local copy="${BATS_TEST_TMPDIR}/it's #1 50% plug in"
  mkdir -p "${copy}"
  cp -R "${ROOT}/bin" "${ROOT}/lib" "${ROOT}/network-revamped.tmux" "${copy}/"
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '#{net_speed} end'
  load_plugin "${copy}"
  wait_for host_shows "100.0KB/s 25.0KB/s end"

  # Act
  press C-b M-e

  # Assert
  wait_for host_shows "Press Enter to close."
  host_shows "test0"
}

@test "entrypoint - a default key someone else holds is left alone, and one the person names is bound" {
  # Arrange
  local table
  tmux bind-key -T prefix M-e display-message taken
  load_plugin
  table=$(tmux list-keys -T prefix)
  run grep -c 'M-e  *display-message taken' <<<"${table}"
  [[ "${output}" == "1" ]]
  run grep -c 'network-revamped' <<<"${table}"
  [[ "${output}" == "0" ]]
  tmux bind-key -T prefix x display-message taken-too
  setting popup_key x

  # Act
  load_plugin

  # Assert
  table=$(tmux list-keys -T prefix)
  run grep -c 'network-revamped. popup' <<<"${table}"
  [[ "${output}" == "1" ]]
}

@test "entrypoint - a key set to off binds nothing" {
  # Arrange
  local table
  setting popup_key off

  # Act
  load_plugin

  # Assert
  table=$(tmux list-keys -T prefix)
  run grep -c 'network-revamped' <<<"${table}"
  [[ "${output}" == "0" ]]
}

@test "entrypoint - a value of several lines in every option the loader reads keeps apply working and turns the placeholder into its published option" {
  # Arrange
  local loaded loaded_names several=$'/ 8%\n/System/Volumes/VM 3%\n/x 1%'
  loaded_names=$(sh -c '. "$1/lib/state.sh" && printf "%s\n" "${NETWORK_REVAMPED_SETTINGS}" | cut -f 1 && printf "%s\n" ${NETWORK_REVAMPED_LIVE:-}' sh "${ROOT}")
  while IFS= read -r loaded; do
    case "${loaded}" in
    '' | *key* | render) continue ;;
    *) tmux set-option -g "@net_revamped_${loaded}" "${several}" ;;
    esac
  done <<<"${loaded_names}"
  tmux set-option -g @revamped_breakpoints "${several}"
  tmux set-option -g @net_revamped_render options
  tmux set-option -g status-right '#{net_download} end'

  # Act
  tmux run-shell "'${ROOT}/network-revamped.tmux' >'${BATS_TEST_TMPDIR:?}/apply.out' 2>&1; echo \$? >'${BATS_TEST_TMPDIR}/apply.code'"

  # Assert
  run cat "${BATS_TEST_TMPDIR}/apply.code" "${BATS_TEST_TMPDIR}/apply.out"
  [[ "${output}" == "0" ]]
  run tmux show-option -gqv status-right
  [[ "${output}" == '#{?#{e|>=:#{client_width},200},#{E:@net_revamped_out_download},#{?#{e|>=:#{client_width},120},,}} end' ]]
}

@test "entrypoint - a status line of several lines keeps them and has its placeholder replaced" {
  # Arrange
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g @net_revamped_render options
  tmux set-option -g status-right $'a\n#{net_download} \\n\nb'

  # Act
  tmux run-shell "'${ROOT}/network-revamped.tmux' >'${BATS_TEST_TMPDIR}/apply.out' 2>&1; echo \$? >'${BATS_TEST_TMPDIR}/apply.code'"

  # Assert
  run cat "${BATS_TEST_TMPDIR}/apply.code" "${BATS_TEST_TMPDIR}/apply.out"
  [[ "${output}" == "0" ]]
  run tmux -u show-option -gqv status-right
  [[ "${output}" == $'a\n#{E:@net_revamped_out_download} \\n\nb' ]]
}

@test "entrypoint - a plan argument of several lines prints on one line and reaches tmux whole" {
  # Arrange
  local -a shell
  read -r -a shell <<<"${REVAMPED_TEST_SHELL:-sh}"
  local value=$'one\n"two" \\n' script="REVAMPED_LIB=\$1/lib; . \"\${REVAMPED_LIB}/network.sh\"; NETWORK_REVAMPED_PLAN=; network_revamped_emit set-option -g @several \"\$2\"; network_revamped_lines; network_revamped_json; network_revamped_send; NETWORK_REVAMPED_PLAN=; network_revamped_emit set-option -g @again \"\$2\"; network_revamped_send_each"

  # Act
  TMUX="${TMUX_SOCKET},1,0" run "${shell[@]}" -c "${script}" sh "${ROOT}" "${value}"

  # Assert
  [[ "${lines[0]}" == 'set-option -g @several one\n"two" \\n' ]]
  [[ "${lines[1]}" == '{"bindings":[["set-option","-g","@several","one\n\"two\" \\n"]]}' ]]
  run tmux -u show-option -gqv @several
  [[ "${output}" == "${value}" ]]
  run tmux -u show-option -gqv @again
  [[ "${output}" == "${value}" ]]
}
