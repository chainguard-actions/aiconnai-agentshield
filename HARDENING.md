<!-- markdownlint-disable -->

# Hardening Report: aiconnai--agentshield/v1.2.2

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **aiconnai--agentshield/v1.2.2** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The 'Determine version' step reads inputs.version through the INPUT_VERSION env var and copies it into VERSION (VERSION="$INPUT_VERSION", plus an optional 'v' prefix). It then writes that value straight to the step outputs file with `echo "version=$VERSION" >> "$GITHUB_OUTPUT"` and never strips newlines (no `printf '%s' ... | tr -d '\n\r'`). If the version input contains a newline, the caller can inject extra step outputs, such as a forged version value that later steps use to build download URLs and PR comments. Fix: sanitize just before the write, e.g. `safe=$(printf '%s' "$VERSION" | tr -d '\n\r'); echo "version=$safe" >> "$GITHUB_OUTPUT"`.

Locations:

- `action.yml:110`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In the 'Determine version' step of action.yml, VERSION is now sanitized with printf '%s' | tr -d '\n\r' before being written to GITHUB_OUTPUT.

