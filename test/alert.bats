#!/usr/bin/env bats

# shellcheck source=test/network_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/network_helpers.bash"

refreshed() {
  lib_run network 'network_revamped_load; NETWORK_REVAMPED_WANT="'"${1:-online}"'"; network_revamped_refresh'
}

wired() {
  ip_says route 'default via 192.168.0.1 dev eth0 proto dhcp'
  counters_linux eth0 5204800 3051200
  clock_ns 1000002000000000
  now 1000002
}

armed() {
  wired
  without_notifiers
  notifier_says
  option online_enabled 1
  option notify 1
}

without_notifiers() {
  rm -f "${BATS_TEST_TMPDIR}/farm/osascript" "${BATS_TEST_TMPDIR}/farm/notify-send"
}

notifier_says() {
  quiet notify-send 'printf "%s\n" "$*" >>"'"${FAKE}"'/notices"'
}

notices() {
  cat "${FAKE}/notices" 2>/dev/null || :
}

episode() {
  curl_says 203.0.113.9 "$1"
  option online_ts 1
  refreshed "${2:-online}"
}

@test "alert - at 0, the default, an offline reading sends nothing and remembers nothing" {
  # Arrange
  armed
  option notify 0
  curl_says 203.0.113.9 1
  option online_ts 1

  # Act
  refreshed online

  # Assert
  holds online ""
  holds notified ""
  run notices
  [[ -z "${output}" ]]
}

@test "alert - one notification when the online check gets no answer" {
  # Arrange
  armed

  # Act
  episode 1

  # Assert
  holds notified 1
  run notices
  [[ "${output}" == "-- Network offline The online check got no answer." ]]
}

@test "alert - a probe that stays offline sends no second notification" {
  # Arrange
  armed
  episode 1

  # Act
  episode 1

  # Assert
  holds notified 1
  run notices
  [[ "${#lines[@]}" -eq 1 ]]
}

@test "alert - an up reading re-arms and sends nothing" {
  # Arrange
  armed
  episode 1

  # Act
  episode 0

  # Assert
  holds online up
  holds notified 0
  run notices
  [[ "${#lines[@]}" -eq 1 ]]
}

@test "alert - a second outage after an up reading sends again" {
  # Arrange
  armed
  episode 1
  episode 0

  # Act
  episode 1

  # Assert
  holds notified 1
  run notices
  [[ "${#lines[@]}" -eq 2 ]]
}

@test "alert - a reachable network sends nothing and remembers nothing" {
  # Arrange
  armed

  # Act
  episode 0

  # Assert
  holds online up
  holds notified ""
  run notices
  [[ -z "${output}" ]]
}

@test "alert - with the online probe off nothing is sent, however the network is" {
  # Arrange
  armed
  option online_enabled 0

  # Act
  episode 1

  # Assert
  holds online ""
  holds notified ""
  run notices
  [[ -z "${output}" ]]
}

@test "alert - a refresh that did not run the online probe changes nothing" {
  # Arrange
  armed
  episode 1
  curl_says 203.0.113.9 0

  # Act
  refreshed ping

  # Assert
  holds notified 1
  holds online ""
  run notices
  [[ "${#lines[@]}" -eq 1 ]]
}

@test "alert - a refresh whose online reading is still fresh changes nothing" {
  # Arrange
  armed
  option online up
  option online_ts 1000000
  option notified 1
  curl_says 203.0.113.9 1

  # Act
  refreshed online

  # Assert
  holds online up
  holds notified 1
  run notices
  [[ -z "${output}" ]]
}

@test "alert - without a notifier the outage is still remembered and nothing fails" {
  # Arrange
  armed
  rm -f "${BATS_TEST_TMPDIR}/stubs/notify-send"
  curl_says 203.0.113.9 1
  option online_ts 1

  # Act
  refreshed online

  # Assert
  [[ "${status}" -eq 0 ]]
  holds notified 1
}
