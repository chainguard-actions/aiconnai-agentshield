<!-- markdownlint-disable -->

# Hardening Report: aiconnai--agentshield/v1.2.4

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **aiconnai--agentshield/v1.2.4** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

In the 'Determine version' step, VERSION comes from inputs.version (through the INPUT_VERSION env var) or from the GitHub API response. It is written to $GITHUB_OUTPUT with `echo "version=$VERSION" >> "$GITHUB_OUTPUT"` and is never passed through `printf '%s' ... | tr -d '\n\r'` first. If the input contains a newline, the caller can inject extra step outputs. Fix: run `VERSION=$(printf '%s' "$VERSION" | tr -d '\n\r')` just before the write.

Locations:

- `action.yml:110`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

action.yml 'Determine version' step: VERSION now has CR/LF stripped with printf '%s' "$VERSION" | tr -d '\n\r' just before it is written to $GITHUB_OUTPUT. No other changes.

