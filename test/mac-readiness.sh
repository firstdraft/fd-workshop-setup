#!/usr/bin/env bash
# Run with /bin/bash on macOS or Bash on Linux. Only a temporary kit runs.
set -eu
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export HOME="$work/home" USER=attendee PATH="$work/bin:$PATH"
mkdir -p "$HOME" "$work/bin" "$work/scripts/mac" "$work/scripts/linux"
cp "$(dirname "$0")/../workshop-kit/scripts/mac/setup.sh" "$work/scripts/mac/"
cd "$work"
printf '%s\n' '#!/bin/sh' 'echo 16.0' > bin/sw_vers
printf '%s\n' '#!/bin/sh' 'echo staff' > bin/id
printf '%s\n' '#!/bin/sh' 'echo disk; echo "disk 30000000 1 29999999"' > bin/df
chmod +x bin/*

for phase in tools configure handoff; do
    cat > "scripts/linux/$phase.sh" <<'EOF'
if [ "$2" = homebrew ] && [ "$1" = check ] && [ "$CASE" = failed-recheck ]; then
    echo '[FAIL] homebrew: interrupted'
    exit 1
fi
if [ "$1" = install ]; then
    echo "$2" >> "$HOME/installed"
    if [ "$CASE" != no-receipt ]; then echo "[PASS] $2: installed"; fi
    if [ "$CASE" = failed-receipt ]; then echo "[FAIL] $2: incomplete"; fi
    if [ "$CASE" = failed-install ]; then exit 1; fi
    exit 0
fi
echo '[PASS] ruby: installed'
if [ "$(basename "$0")" = "$PHASE.sh" ]; then
    case "$CASE" in
        interrupted) exit 2 ;;
        truncated) exit 0 ;;
        duplicate) echo '[CHECKED] ruby node' ;;
        reordered) echo '[PASS] node: installed'; echo '[CHECKED] node ruby'; exit 0 ;;
        short) echo '[CHECKED] ruby node'; exit 0 ;;
        missing|no-receipt|failed-receipt|failed-install) echo '[FAIL] node: missing'; echo '[CHECKED] ruby node'; exit 1 ;;
        inconsistent) echo '[CHECKED] ruby'; exit 1 ;;
    esac
fi
echo '[PASS] node: installed'
echo '[CHECKED] ruby node'
EOF
done
cat > scripts/linux/verify.sh <<'EOF'
echo '[PASS] Home folder'
if [ "$CASE" != system ]; then echo '[CHECKED] system'; fi
EOF

check_setup() {
    local rc=0 output
    output=$(PHASE=$1 CASE=$2 "$BASH" scripts/mac/setup.sh "$3" 2>&1) || rc=$?
    if [ "$rc" != "$4" ] || ! grep -Fq "$5" <<< "$output" ||
        { [ "$rc" -ne 0 ] && grep -Eq '^(NEXT STEP:|DONE:|RESULT: READY)' <<< "$output"; }; then
        printf 'FAIL %s %s %s (exit %s)\n%s\n' "$1" "$2" "$3" "$rc" "$output"
        exit 1
    fi
    echo "PASS $1 $2 $3"
}

check_setup tools complete status 0 'NEXT STEP: DONE'
check_setup tools complete verify 0 'RESULT: READY'
check_setup tools missing status 0 'NEXT STEP: INSTALL_TOOLS'
check_setup tools missing verify 1 'RESULT: NOT READY'
check_setup configure missing status 0 'NEXT STEP: CONFIGURE'
check_setup handoff missing status 0 'NEXT STEP: HANDOFF'
check_setup handoff missing verify 0 'RESULT: READY'
for phase in tools configure handoff; do
    check_setup "$phase" interrupted status 1 'did not finish checking'
done
check_setup tools interrupted install-tools 1 'did not finish checking'
check_setup tools short install-tools 1 'did not finish checking'
test ! -e "$HOME/installed"
check_setup tools missing install-tools 0 'DONE: all development tools'
test "$(cat "$HOME/installed")" = node
for failure in no-receipt failed-receipt failed-install; do
    check_setup tools "$failure" install-tools 1 'STOPPED: node failed'
done
check_setup tools failed-recheck install-homebrew 1 '[FAIL] homebrew: interrupted'
check_setup tools system verify 1 'RESULT: NOT READY'
check_setup tools interrupted verify 1 'RESULT: NOT READY'
check_setup configure short verify 1 'RESULT: NOT READY'
for failure in inconsistent duplicate reordered truncated; do
    check_setup tools "$failure" verify 1 'RESULT: NOT READY'
done

# Retry in the same kit. An already passing component must be skipped.
before=$(cat "$HOME/installed")
check_setup tools complete install-tools 0 'DONE: all development tools'
test "$(cat "$HOME/installed")" = "$before"
check_setup tools complete status 0 'NEXT STEP: DONE'
check_setup tools complete verify 0 'RESULT: READY'
