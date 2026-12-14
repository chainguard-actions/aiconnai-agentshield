<!-- markdownlint-disable -->

# Hardening Report: aiconnai--agentshield/v1.2.3

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **aiconnai--agentshield/v1.2.3** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The 'Determine version' step (id: version) copies the untrusted input `inputs.version` into INPUT_VERSION, then into VERSION="$INPUT_VERSION". It only adds a 'v' prefix before writing `echo "version=$VERSION" >> "$GITHUB_OUTPUT"`. The value never goes through the required `printf '%s' ... | tr -d '\n\r'` step, so a newline in the input can add extra step outputs (for example, an output that changes the download URL used by the next step). Fix: before the write, run `VERSION=$(printf '%s' "$VERSION" | tr -d '\n\r')`.

Locations:

- `action.yml:110`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In action.yml, the 'Determine version' step now removes newline and carriage-return characters from the version before it writes it to $GITHUB_OUTPUT. It does this twice: once when it copies INPUT_VERSION, and again just before the write. Both use printf '%s' piped to tr -d '\n\r'. Nothing was run to test the change.

