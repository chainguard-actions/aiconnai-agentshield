<!-- markdownlint-disable -->

# Hardening Report: aiconnai--agentshield/v0.9.3

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **aiconnai--agentshield/v0.9.3** was hardened automatically. 21 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (a): the 'Determine version' step puts ${{ inputs.version }} straight into the run script: `if [ "${{ inputs.version }}" = "latest" ]` and `VERSION="${{ inputs.version }}"`. A caller-supplied version string can break out of the quotes and run arbitrary commands.

Locations:

- `action.yml:70`
- `action.yml:81`

### script-injection (severity: high)

Rule (a): the 'Determine platform' step puts ${{ runner.os }} and ${{ runner.arch }} straight into the run script: `case "${{ runner.os }}-${{ runner.arch }}" in`. Use $RUNNER_OS and $RUNNER_ARCH instead.

Locations:

- `action.yml:100`
- `action.yml:106`

### script-injection (severity: high)

Rule (a): the 'Download AgentShield' step puts expressions straight into the run script: `VERSION="${{ steps.version.outputs.version }}"`, `TARGET="${{ steps.platform.outputs.target }}"`, and ${{ runner.temp }}, which is unquoted in unzip, mkdir, tar and chmod.

Locations:

- `action.yml:114`
- `action.yml:115`
- `action.yml:121`

### script-injection (severity: high)

Rule (a): the 'Use provided AgentShield' step puts ${{ runner.temp }} straight into the run script: `AGENTSHIELD_DEST="${{ runner.temp }}/agentshield/agentshield"`.

Locations:

- `action.yml:142`

### script-injection (severity: high)

Rule (a): the 'Run scan' step puts many inputs straight into the run script, e.g. `ARGS="scan ${{ inputs.path }}"`, `ARGS="$ARGS --fail-on ${{ inputs.fail-on }}"`, `ARGS="$ARGS --format ${{ inputs.format }}"`, `ARGS="$ARGS --config ${{ inputs.config }}"`, `ARGS="$ARGS --baseline ${{ inputs.baseline }}"`, `if [ "${{ inputs.ignore-tests }}" = "true" ]`, and ${{ runner.temp }}. Rule (b): `agentshield $ARGS` expands an unquoted string that holds workflow-controlled input values. This is a plain string, not an array assignment, so the exemption does not apply.

Locations:

- `action.yml:155`
- `action.yml:156`
- `action.yml:179`

### script-injection (severity: high)

Rule (a): the 'Check result' step puts expressions straight into the run script: `echo "::error::AgentShield found findings above the '${{ inputs.fail-on }}' threshold"`, `${{ steps.scan.outputs.no_adapter }}` and `${{ inputs.strict }}`.

Locations:

- `action.yml:247`

### github-env-injection (severity: high)

The 'Determine version' step writes VERSION, which comes from inputs.version, to $GITHUB_OUTPUT with `echo "version=$VERSION" >> $GITHUB_OUTPUT`. There is no `printf '%s' ... | tr -d '\n\r'` step first, so a newline in the input can inject extra outputs.

Locations:

- `action.yml:93`

### unpinned-uses (severity: high)

A composite step uses a tag instead of a full commit SHA: `uses: github/codeql-action/upload-sarif@v4`.

Locations:

- `action.yml:237`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.version }}" appears directly in run: block of step "Determine version"; move to env: map

Locations:

- `action.yml:70`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.version }}" appears directly in run: block of step "Determine version"; move to env: map

Locations:

- `action.yml:81`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.path }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:155`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.fail-on }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:156`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.format }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:159`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.format }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:163`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.config }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:166`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.config }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:167`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.baseline }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:170`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.baseline }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:171`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.ignore-tests }}" appears directly in run: block of step "Run scan"; move to env: map

Locations:

- `action.yml:174`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.fail-on }}" appears directly in run: block of step "Check result"; move to env: map

Locations:

- `action.yml:247`

### static-inline-injection (severity: high)

shell injection: expression "${{ inputs.strict }}" appears directly in run: block of step "Check result"; move to env: map

Locations:

- `action.yml:250`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, github-env-injection, unpinned-uses, static-inline-injection

**Notes:**

I moved every ${{ }} expression in the run: blocks into step env: entries and replaced runner.os/arch/temp with $RUNNER_OS, $RUNNER_ARCH and $RUNNER_TEMP, quoted wherever they're used. The Run scan step now builds its command as a bash array with each input value quoted, instead of expanding the unquoted $ARGS string. Before the version is written to GITHUB_OUTPUT, newlines are stripped from it. I pinned github/codeql-action/upload-sarif@v4 to 915412ff23e8b7659517e607487dbeae018f2934. No ${{ }} expressions remain inside any run: script. I didn't run the action after these changes.

