#!/usr/bin/env bash
# Fake AgentShield binary used by the act tests (passed via the binary-path input).
# Behaviour is controlled by FAKE_AGENTSHIELD_MODE:
#   pass        -> exit 0, 0 findings, status file + SARIF (if requested)
#   findings    -> exit 1, 2 findings (failed_policy)
#   noadapter   -> exit 2, outcome no_adapter
#   oldhelp     -> like pass, but help lacks --require-complete-coverage
#   legacy-json -> help lacks all modern flags; json stdout with 2 findings, exit 0
MODE="${FAKE_AGENTSHIELD_MODE:-pass}"
LOG="${FAKE_AGENTSHIELD_LOG:-/tmp/fake-agentshield-args.log}"

if [ "$1" = "scan" ] && [ "$2" = "--help" ]; then
  case "$MODE" in
    legacy*)
      echo "Usage: agentshield scan [OPTIONS] <PATH>"
      echo "      --fail-on <SEVERITY>"
      echo "      --format <FORMAT>"
      ;;
    oldhelp)
      echo "Usage: agentshield scan [OPTIONS] <PATH>"
      echo "      --trust-target-config"
      echo "      --status-file <FILE>"
      ;;
    *)
      echo "Usage: agentshield scan [OPTIONS] <PATH>"
      echo "      --trust-target-config"
      echo "      --require-complete-coverage"
      echo "      --status-file <FILE>"
      ;;
  esac
  exit 0
fi

printf '%s\n' "$@" > "$LOG"

FORMAT=console
OUTPUT=""
STATUS=""
TARGET=""
while [ $# -gt 0 ]; do
  case "$1" in
    --format=*) FORMAT="${1#--format=}" ;;
    --output) shift; OUTPUT="$1" ;;
    --status-file) shift; STATUS="$1" ;;
    --) shift; TARGET="$1" ;;
  esac
  shift
done

case "$MODE" in
  pass|oldhelp) CODE=0; COUNT=0; OUTCOME=passed ;;
  findings) CODE=1; COUNT=2; OUTCOME=failed_policy ;;
  noadapter) CODE=2; COUNT=0; OUTCOME=no_adapter ;;
  legacy-json) CODE=0; COUNT=2; OUTCOME=passed ;;
  *) echo "unknown fake mode $MODE" >&2; exit 3 ;;
esac

if [ -n "$STATUS" ]; then
  printf '{"schema_version":"scan-status-v1","exit_code":%d,"outcome":"%s","finding_count":%d}\n' \
    "$CODE" "$OUTCOME" "$COUNT" > "$STATUS"
fi

if [ "$CODE" = "2" ]; then
  echo "Error: No suitable adapter found for directory: $TARGET" >&2
  exit 2
fi

results=""
for i in $(seq 1 "$COUNT"); do
  [ -n "$results" ] && results="$results,"
  results="$results{\"ruleId\":\"SHIELD-00$i\",\"level\":\"error\",\"message\":{\"text\":\"Test finding $i\"},\"locations\":[{\"physicalLocation\":{\"artifactLocation\":{\"uri\":\"src/file$i.py\"},\"region\":{\"startLine\":$i}}}]}"
done

if [ "$FORMAT" = "sarif" ] && [ -n "$OUTPUT" ]; then
  if [ "$CODE" = "0" ]; then PASS=true; else PASS=false; fi
  printf '{"version":"2.1.0","runs":[{"tool":{"driver":{"name":"AgentShield"}},"results":[%s],"properties":{"effective_findings":%d,"pass":%s}}]}\n' \
    "$results" "$COUNT" "$PASS" > "$OUTPUT"
elif [ "$FORMAT" = "json" ]; then
  printf '{"findings":[%s]}\n' "$results"
else
  if [ "$COUNT" -gt 0 ]; then
    echo "  $COUNT finding(s) detected:"
  else
    echo "No findings."
  fi
fi
exit "$CODE"
