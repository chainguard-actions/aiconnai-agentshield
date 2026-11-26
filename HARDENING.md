<!-- markdownlint-disable -->

# Hardening Report: aiconnai--agentshield/v0.8.7

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **aiconnai--agentshield/v0.8.7** was hardened automatically. 20 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): step 'Determine version' puts ${{ inputs.version }} straight into the run script: `if [ "${{ inputs.version }}" = "latest" ]` and `VERSION="${{ inputs.version }}"`. Move it into an env: variable and expand it as "$VERSION_INPUT".

Locations:

- `action.yml:66`
- `action.yml:77`

### script-injection (severity: high)

Rule (a): step 'Determine platform' puts ${{ runner.os }} and ${{ runner.arch }} straight into the run script: `case "${{ runner.os }}-${{ runner.arch }}" in`. Use the quoted "$RUNNER_OS" and "$RUNNER_ARCH" env vars instead.

Locations:

- `action.yml:86`
- `action.yml:92`

### script-injection (severity: high)

Rule (a): step 'Download AgentShield' puts ${{ steps.version.outputs.version }}, ${{ steps.platform.outputs.target }} and ${{ runner.temp }} straight into the run script, for example `VERSION="${{ steps.version.outputs.version }}"` and `mkdir -p ${{ runner.temp }}/agentshield`. Pass these through env: and quote each expansion.

Locations:

- `action.yml:100`
- `action.yml:101`
- `action.yml:107`
- `action.yml:111`
- `action.yml:115`

### script-injection (severity: high)

Rule (a): step 'Use provided AgentShield' puts ${{ runner.temp }} straight into the run script: `AGENTSHIELD_DEST="${{ runner.temp }}/agentshield/agentshield"`. Use "$RUNNER_TEMP" instead.

Locations:

- `action.yml:128`

### script-injection (severity: high)

Rule (a): step 'Run scan' puts inputs.path, inputs.fail-on, inputs.format, inputs.config, inputs.baseline, inputs.ignore-tests and runner.temp straight into the run script, for example `ARGS="scan ${{ inputs.path }}"` and `ARGS="$ARGS --config ${{ inputs.config }}"`. Rule (b) also fails in this step: `agentshield $ARGS` expands the ARGS string, which holds input values, without quotes. Route each input through env: and build the command as a quoted bash array.

Locations:

- `action.yml:140`
- `action.yml:141`
- `action.yml:144`
- `action.yml:152`
- `action.yml:156`
- `action.yml:164`

### script-injection (severity: high)

Rule (a): step 'Check result' puts ${{ inputs.fail-on }} straight into the run script: `echo "::error::AgentShield found findings above the '${{ inputs.fail-on }}' threshold"`. Move it into an env: variable and quote the expansion.

Locations:

- `action.yml:195`

### github-env-injection (severity: high)

Step 'Determine version' copies the value of inputs.version into VERSION and then runs `echo "version=$VERSION" >> $GITHUB_OUTPUT` without first applying printf '%s' | tr -d '\n\r'. A version input containing a newline could add extra outputs.

Locations:

- `action.yml:79`

### unpinned-uses (severity: high)

action.yml references `uses: github/codeql-action/upload-sarif@v4`, which is a mutable tag rather than a full 40-character commit SHA.

Locations:

- `action.yml:184`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.version }}" appears directly in run: block of step "Determine version"; move to env: map

Locations:

- `action.yml:66`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.version }}" appears directly in run: block of step "Determine version"; move to env: map

Locations:

- `action.yml:77`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.path }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:140`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.fail-on }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:141`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.format }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:144`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.format }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:148`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.config }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:151`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.config }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:152`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.baseline }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:155`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.baseline }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:156`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.ignore-tests }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:159`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.fail-on }}" appears directly in run: block of step "Check result"; move to env: map

Locations:

- `action.yml:194`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, github-env-injection, unpinned-uses, static-inline-injection

**Notes:**

I edited only action.yml. Every ${{ }} expression is gone from the run: scripts. Values from inputs and step outputs now come in through each step's env: block and are quoted. runner.os, runner.arch and runner.temp now use the built-in $RUNNER_OS, $RUNNER_ARCH and $RUNNER_TEMP variables. Before the version is written to GITHUB_OUTPUT, newlines are stripped with printf '%s' | tr -d '\n\r'. I did the same for the sarif-file and finding-count outputs. In the 'Run scan' step, the command is now built as a bash array and run as agentshield "${ARGS[@]}". I treated path, fail-on, format, config and baseline as single values, since their descriptions say they are one path or one setting. An empty value is left out rather than passed as an empty argument, which is how upstream's unquoted $ARGS behaved. The SARIF file path now reaches python3 through sys.argv instead of being pasted into the Python code. I pinned github/codeql-action/upload-sarif@v4 to 915412ff23e8b7659517e607487dbeae018f2934 (# v4). Nothing was run to test these changes.

