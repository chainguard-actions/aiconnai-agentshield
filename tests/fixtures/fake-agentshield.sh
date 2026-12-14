#!/usr/bin/env bash
# Fake AgentShield binary used by the act tests via the `binary-path` input.
# Behaviour is selected by the contents of /tmp/fake-agentshield-mode:
#   pass              -> exit 0, status passed, empty SARIF
#   findings          -> exit 1, status failed_policy, SARIF with 2 results
#   no-adapter        -> exit 2, status no_adapter
#   unexpected        -> exit 3 (crash)
#   legacy-json       -> old binary (no --status-file); prints JSON with 3 findings, exit 0
#   legacy-nocoverage -> old binary help without --require-complete-coverage
MODE="$(cat /tmp/fake-agentshield-mode 2>/dev/null || echo pass)"

if [ "${1:-}" = "scan" ] && [ "${2:-}" = "--help" ]; then
  case "$MODE" in
    legacy-*)
      cat <<'EOF'
Usage: agentshield scan [OPTIONS] <PATH>
  --fail-on <SEVERITY>
  --format <FORMAT>
  --output <FILE>
  --config <FILE>
  --baseline <FILE>
  --ignore-tests
EOF
      ;;
    *)
      cat <<'EOF'
Usage: agentshield scan [OPTIONS] <PATH>
  --fail-on <SEVERITY>
  --format <FORMAT>
  --output <FILE>
  --config <FILE>
  --baseline <FILE>
  --ignore-tests
  --trust-target-config
  --require-complete-coverage
  --status-file <FILE>
EOF
      ;;
  esac
  exit 0
fi

printf '%s\n' "$@" > /tmp/fake-agentshield-args

output=""
status=""
target=""
while [ $# -gt 0 ]; do
  case "$1" in
    --output) output="$2"; shift 2 ;;
    --status-file) status="$2"; shift 2 ;;
    --) target="${2:-}"; break ;;
    *) shift ;;
  esac
done

write_status() {
  if [ -n "$status" ]; then
    printf '{"schema_version":"scan-status-v1","exit_code":%s,"outcome":"%s","finding_count":%s}\n' \
      "$1" "$2" "$3" > "$status"
  fi
}

write_sarif() {
  # $1 = results json array, $2 = effective count, $3 = pass (true/false)
  if [ -n "$output" ]; then
    printf '{"version":"2.1.0","runs":[{"tool":{"driver":{"name":"AgentShield"}},"results":%s,"properties":{"effective_findings":%s,"pass":%s}}]}\n' \
      "$1" "$2" "$3" > "$output"
  fi
}

case "$MODE" in
  pass)
    write_status 0 passed 0
    write_sarif '[]' 0 true
    echo "No findings."
    exit 0
    ;;
  findings)
    R1='{"ruleId":"SHIELD-001","level":"error","message":{"text":"Command injection"},"locations":[{"physicalLocation":{"artifactLocation":{"uri":"src/a.ts"},"region":{"startLine":10}}}]}'
    R2='{"ruleId":"SHIELD-002","level":"warning","message":{"text":"Unpinned dependency"},"locations":[{"physicalLocation":{"artifactLocation":{"uri":"src/b.ts"},"region":{"startLine":3}}}]}'
    write_status 1 failed_policy 2
    write_sarif "[$R1,$R2]" 2 false
    echo "2 findings."
    exit 1
    ;;
  no-adapter)
    write_status 2 no_adapter 0
    echo "Error: No suitable adapter found for directory: $target" >&2
    exit 2
    ;;
  unexpected)
    echo "fake crash" >&2
    exit 3
    ;;
  legacy-json)
    echo '{"findings":[{"id":1},{"id":2},{"id":3}]}'
    exit 0
    ;;
  *)
    echo "unknown fake mode $MODE" >&2
    exit 3
    ;;
esac
