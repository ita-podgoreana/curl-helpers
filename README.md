# curl-helpers

Small curl helpers that print the HTTP status code and the request time in a
single readable line. `bin/httpget` wraps curl, takes defaults from a YAML
file, and stays out of the way in scripts and cron jobs.

## Quick start

```sh
git clone https://github.com/ita-podgoreana/curl-helpers.git
cd curl-helpers
./bin/httpget https://httpbin.org/status/204
```

```text
204 0.184s
```

The status code is colourised when stdout is a terminal and left plain when it
is redirected, so the same command works in a pipeline.

## How it works

1. `bin/httpget` parses the flags and loads `config/curl_helpers.yml`.
2. `lib/config.sh` reads the two-level YAML file into `CH_*` variables.
3. curl writes the body to a temporary file and reports `%{http_code}` plus
   `%{time_total}` through `-w`.
4. `lib/format.sh` classifies the code and formats the timing.

## Options

| flag | default | meaning |
| --- | --- | --- |
| `-X METHOD` | `GET` | HTTP method |
| `-H HEADER` | none | extra header, repeatable |
| `-d DATA` | none | request body |
| `-t SECONDS` | `10` | per-request timeout |
| `-c FILE` | `config/curl_helpers.yml` | config file |
| `-q` | off | print only `code seconds` |
| `-j` | off | print the summary as JSON |
| `-h` | off | show help |

Exit codes: `0` for a 2xx or 3xx status, `1` for 4xx or 5xx, and `2` for a
usage error, an invalid timeout, or a transport failure.

## Output formats

The default line keeps the status and the timing together:

```text
200 0.412s
```

JSON mode is meant for log shippers:

```sh
./bin/httpget -j https://httpbin.org/status/200
# {"url":"https://httpbin.org/status/200","status":"200","seconds":"0.233s","class":"ok"}
```

## Configuration

`config/curl_helpers.yml` holds the defaults. Only two levels are supported:

```yaml
defaults:
  timeout: 10
  user_agent: curl-helpers/1.0
output:
  color: auto
```

Pass `-c` to point at another file. Unknown keys are ignored.

## Development and tests

```sh
bash tests/run_tests.sh
shellcheck -S error bin/httpget lib/*.sh tests/run_tests.sh
```

The tests build a temporary config file, exercise the parser, and check the
exit codes for `-h`, a missing URL, and an unknown flag. No network calls are
made.

## Limitations

- The YAML reader handles comments, blank lines, and one level of nesting.
  Lists, anchors, and multi-line scalars are not supported.
- curl is required at runtime; this repository does not vendor it.
- There is no retry loop. Failures are reported and the script exits `2`.
