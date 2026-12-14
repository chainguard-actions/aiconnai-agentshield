<!-- markdownlint-disable -->

# Hardening Report: aiconnai--agentshield/v1.2.3

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **aiconnai--agentshield/v1.2.3** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Determine version' (action.yml) builds VERSION from the workflow-controlled input `inputs.version` (passed in as env INPUT_VERSION), or from the GitHub releases API response, and writes it with `echo "version=$VERSION" >> "$GITHUB_OUTPUT"` without stripping newlines first. The `case` step only adds a 'v' prefix. A value containing a newline would add extra key=value lines to the step outputs. Fix: run `VERSION=$(printf '%s' "$VERSION" | tr -d '\n\r')` right before the write.

Locations:

- `action.yml:110`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/action.yml b/action.yml
index 16f8cea..9263efd 100644
--- a/action.yml
+++ b/action.yml
@@ -95,7 +95,7 @@ runs:
             exit 1
           fi
         else
-          VERSION="$INPUT_VERSION"
+          VERSION=$(printf '%s' "$INPUT_VERSION" | tr -d '\n\r')
           # Normalize: release archives are named with a 'v' prefix (e.g. v0.8.0).
           # Prepend it if the user omitted it.
           case "$VERSION" in
@@ -107,6 +107,7 @@ runs:
             exit 1
           fi
         fi
+        VERSION=$(printf '%s' "$VERSION" | tr -d '\n\r')
         echo "version=$VERSION" >> "$GITHUB_OUTPUT"
 
     - name: Determine platform

```

Locations:

- `action.yml`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, prior-fix

**Notes:**

Two edits to the 'Determine version' step in action.yml, which re-apply the previous harden's patch: (1) carriage returns and newlines are now removed from INPUT_VERSION when VERSION is set from it; (2) VERSION is stripped of carriage returns and newlines again just before it is written to $GITHUB_OUTPUT. The second strip also covers a version read from the GitHub releases API. A newline in the version can no longer add extra key=value lines to the step outputs. I made these edits without running anything.

