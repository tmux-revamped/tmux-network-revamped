# shellcheck shell=bash

_network_revamped_reply() {
  local words
  words=$(compgen "$@") || :
  IFS=$'\n' read -r -d '' -a COMPREPLY <<<"${words}" || :
}

_network_revamped() {
  local cur prev
  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD - 1]}"

  case "${prev}" in
  --theme)
    _network_revamped_reply -W "kodougu catppuccin-mocha catppuccin-latte dracula nord gruvbox tokyo-night mono" -- "${cur}" || :
    return
    ;;
  status)
    _network_revamped_reply -W "download upload speed fg_color bg_color vpn vpn_name ip wifi ssid connections ping public_ip online" -- "${cur}" || :
    return
    ;;
  --precision)
    _network_revamped_reply -W "0 1 2 3 4 5 6 7 8 9" -- "${cur}" || :
    return
    ;;
  --render)
    _network_revamped_reply -W "jobs options" -- "${cur}" || :
    return
    ;;
  --ping-enabled | --public-ip-enabled | --online-enabled)
    _network_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --notify)
    _network_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --icons)
    _network_revamped_reply -W "ascii nerd" -- "${cur}" || :
    return
    ;;
  --fixed-width)
    _network_revamped_reply -W "on off" -- "${cur}" || :
    return
    ;;
  --popup-key | --interface | --medium | --compact | --interval | --smoothing | --vpn-interval | --vpn-name-interval | --ip-interval | --connections-interval | --wifi-interval | --ssid-interval | --online-interval | --ping-interval | --public-ip-interval | --speed-format | --ping-format | --wifi-format | --online-up-text | --online-down-text | --download-label | --upload-label | --speed-label | --vpn-label | --vpn-name-label | --ip-label | --wifi-label | --ssid-label | --connections-label | --ping-label | --public-ip-label | --online-label | --download-width | --upload-width | --speed-width | --vpn-width | --vpn-name-width | --ip-width | --wifi-width | --ssid-width | --connections-width | --ping-width | --public-ip-width | --online-width | --medium-thresh | --high-thresh | --low-fg-color | --medium-fg-color | --high-fg-color | --low-bg-color | --medium-bg-color | --high-bg-color)
    return
    ;;
  *) ;;
  esac

  _network_revamped_reply -W "apply list status refresh card popup daemon doctor version help --json --theme --popup-key --interface --interval --precision --smoothing --render --medium --compact --ping-enabled --public-ip-enabled --online-enabled --notify --vpn-interval --vpn-name-interval --ip-interval --connections-interval --wifi-interval --ssid-interval --online-interval --ping-interval --public-ip-interval --speed-format --ping-format --wifi-format --online-up-text --online-down-text --icons --fixed-width --download-label --upload-label --speed-label --vpn-label --vpn-name-label --ip-label --wifi-label --ssid-label --connections-label --ping-label --public-ip-label --online-label --download-width --upload-width --speed-width --vpn-width --vpn-name-width --ip-width --wifi-width --ssid-width --connections-width --ping-width --public-ip-width --online-width --medium-thresh --high-thresh --low-fg-color --medium-fg-color --high-fg-color --low-bg-color --medium-bg-color --high-bg-color" -- "${cur}" || :
}

complete -F _network_revamped network-revamped
