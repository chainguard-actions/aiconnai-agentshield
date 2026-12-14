<!-- markdownlint-disable -->

# Hardening Report: aiconnai--agentshield/v1.2.2

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **aiconnai--agentshield/v1.2.2** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

In the 'Determine version' step (id: version), VERSION comes from the untrusted `inputs.version` (passed in through the INPUT_VERSION env var). When the input is not 'latest', it is only given a 'v' prefix. It is then written with `echo "version=$VERSION" >> "$GITHUB_OUTPUT"` without first running `printf '%s' ... | tr -d '\n\r'`. If the value contains a newline, extra key=value lines can be injected into the step outputs. Later steps use steps.version.outputs.version, for example in the download URL.

Locations:

- `action.yml:110`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/action.yml b/action.yml
index 16f8cea..1f5e52f 100644
--- a/action.yml
+++ b/action.yml
@@ -107,7 +107,8 @@ runs:
             exit 1
           fi
         fi
-        echo "version=$VERSION" >> "$GITHUB_OUTPUT"
+        safe_version=$(printf '%s' "$VERSION" | tr -d '\n\r')
+        echo "version=$safe_version" >> "$GITHUB_OUTPUT"
 
     - name: Determine platform
       if: inputs.binary-path == ''

```

Locations:

- `action.yml`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, prior-fix

**Notes:**

In action.yml, the 'Determine version' step now removes CR and LF characters from VERSION before it writes the value to $GITHUB_OUTPUT (safe_version=$(printf '%s' "$VERSION" | tr -d '\n\r')). This is the same change the previous harden made. I read the other places the file writes to $GITHUB_OUTPUT and $GITHUB_PATH. The two $GITHUB_PATH writes only use paths under runner.temp, so I left them unchanged. Nothing was run or tested.

