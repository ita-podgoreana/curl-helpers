#!/usr/bin/env bash
# shellcheck shell=bash
# Minimal reader for the flat two-level YAML config used by httpget.

CH_DEFAULTS_TIMEOUT=${CH_DEFAULTS_TIMEOUT:-10}
CH_DEFAULTS_USER_AGENT=${CH_DEFAULTS_USER_AGENT:-curl-helpers/1.0}
CH_OUTPUT_SHOW_HEADERS=${CH_OUTPUT_SHOW_HEADERS:-false}
CH_OUTPUT_COLOR=${CH_OUTPUT_COLOR:-auto}

ch_config_set() {
  local name
  name=$(printf '%s' "$1" | tr '[:lower:]-' '[:upper:]_')
  printf -v "CH_${name}" '%s' "$2"
}

ch_load_config() {
  local file=$1 raw line section='' key value indented
  [ -r "$file" ] || return 1
  while IFS= read -r raw || [ -n "$raw" ]; do
    line=${raw%%#*}
    [ -z "${line//[[:space:]]/}" ] && continue
    case $line in
      [[:space:]]*) indented=1 ;;
      *) indented=0 ;;
    esac
    line=${line#"${line%%[![:space:]]*}"}
    line=${line%"${line##*[![:space:]]}"}
    key=${line%%:*}
    value=${line#*:}
    value=${value#"${value%%[![:space:]]*}"}
    value=${value%"${value##*[![:space:]]}"}
    case $key in
      ''|*[!A-Za-z0-9_]*) continue ;;
    esac
    if [ "$indented" = "1" ] && [ -n "$section" ]; then
      ch_config_set "${section}_${key}" "$value"
    else
      section=$key
      [ -n "$value" ] && ch_config_set "$key" "$value"
    fi
  done < "$file"
  return 0
}
