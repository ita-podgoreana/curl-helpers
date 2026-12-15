#!/usr/bin/env bash
# Self-contained checks for the config reader, formatters, and CLI surface.
set -u

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=../lib/config.sh
. "$ROOT_DIR/lib/config.sh"
# shellcheck source=../lib/format.sh
. "$ROOT_DIR/lib/format.sh"

passed=0
failed=0

check_equal() {
  local label=$1 expected=$2 actual=$3
  if [ "$expected" = "$actual" ]; then
    passed=$((passed + 1))
  else
    failed=$((failed + 1))
    printf 'FAIL %s: expected [%s] got [%s]\n' "$label" "$expected" "$actual"
  fi
}

check_contains() {
  local label=$1 needle=$2 haystack=$3
  case $haystack in
    *"$needle"*) passed=$((passed + 1)) ;;
    *)
      failed=$((failed + 1))
      printf 'FAIL %s: missing [%s]\n' "$label" "$needle"
      ;;
  esac
}

ch_load_config "$ROOT_DIR/config/curl_helpers.yml"
check_equal "default timeout" "10" "$CH_DEFAULTS_TIMEOUT"
check_equal "default color" "auto" "$CH_OUTPUT_COLOR"

tmp_config=$(mktemp)
printf 'defaults:\n  timeout: 25\noutput:\n  color: never\n' > "$tmp_config"
ch_load_config "$tmp_config"
check_equal "custom timeout" "25" "$CH_DEFAULTS_TIMEOUT"
check_equal "custom color" "never" "$CH_OUTPUT_COLOR"
rm -f "$tmp_config"

check_equal "status ok" "ok" "$(ch_status_class 204)"
check_equal "status client" "client" "$(ch_status_class 404)"
check_equal "status server" "server" "$(ch_status_class 503)"
check_equal "seconds" "0.250s" "$(ch_format_seconds 0.25)"

help_text=$(bash "$ROOT_DIR/bin/httpget" -h 2>&1)
check_contains "help mentions usage" "usage: httpget" "$help_text"

bash "$ROOT_DIR/bin/httpget" -Z >/dev/null 2>&1
check_equal "unknown option exit" "2" "$?"

bash "$ROOT_DIR/bin/httpget" >/dev/null 2>&1
check_equal "missing url exit" "2" "$?"

printf '%d passed, %d failed\n' "$passed" "$failed"
[ "$failed" -eq 0 ]
