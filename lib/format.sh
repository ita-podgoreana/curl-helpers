#!/usr/bin/env bash
# shellcheck shell=bash
# Formatting helpers shared by httpget and the test runner.

ch_status_class() {
  case ${1:-000} in
    2??) printf 'ok' ;;
    3??) printf 'redirect' ;;
    4??) printf 'client' ;;
    5??) printf 'server' ;;
    *) printf 'unknown' ;;
  esac
}

ch_color_for() {
  case $1 in
    ok) printf '\033[32m' ;;
    redirect) printf '\033[36m' ;;
    client) printf '\033[33m' ;;
    server) printf '\033[31m' ;;
    *) printf '\033[0m' ;;
  esac
}

ch_colorize() {
  local class=$1 text=$2 mode=${CH_OUTPUT_COLOR:-auto}
  if [ "$mode" = "never" ]; then
    printf '%s' "$text"
    return 0
  fi
  if [ "$mode" = "auto" ] && [ ! -t 1 ]; then
    printf '%s' "$text"
    return 0
  fi
  printf '%s%s\033[0m' "$(ch_color_for "$class")" "$text"
}

ch_format_seconds() {
  printf '%.3fs' "${1:-0}"
}
