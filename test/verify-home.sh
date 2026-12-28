#!/usr/bin/env bash
# Exercise the actual home-folder check on macOS or Ubuntu 24.04.
set -eu
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
verify=$(dirname "$0")/../workshop-kit/scripts/linux/verify.sh
home="$work/student home"
mkdir "$home"

# Keep network, privileges and unrelated machine checks out of this test.
cat > "$work/checks" <<'CHECKS'
whoami() { echo appdev; }
sudo() { test "$*" = '-n true'; }
ps() { echo systemd; }
df() { printf 'disk\ndisk 30000000 1 29999999\n'; }
getent() { return 0; }
dscacheutil() { echo 'ip_address: 192.0.2.1'; }
curl() { return 0; }
CHECKS

verify_home() {
    env -i PATH=/usr/bin:/bin:/usr/sbin:/sbin SHELL=/bin/zsh HOME="$1" \
        BASH_ENV="$work/checks" /bin/bash "$verify"
}

sentinel="$home/.workshop-write-test"
printf 'attendee data\n' > "$work/expected"
cp "$work/expected" "$sentinel"
verify_home "$home" > "$work/output"
grep -Fx "[PASS] Home folder $home is writable" "$work/output"
if ! test -f "$sentinel" || ! cmp -s "$work/expected" "$sentinel"; then
    echo 'FAIL: the existing home file was removed or changed'
    exit 1
fi
test "$(ls -A "$home")" = '.workshop-write-test'
echo 'PASS: the existing file survived and the temporary file is gone'

mv "$sentinel" "$work/target"
ln -s "$work/target" "$sentinel"
verify_home "$home" > "$work/output"
test -L "$sentinel"
cmp -s "$work/expected" "$sentinel"
test "$(ls -A "$home")" = '.workshop-write-test'
echo 'PASS: a pre-existing symbolic link survived a retry'

if verify_home "$work/missing" > "$work/output" 2>&1; then
    echo 'FAIL: verification passed without a writable home'
    exit 1
fi
grep -Fx "[FAIL] Cannot write to $work/missing" "$work/output"
grep -Fxq '[CHECKED] system' "$work/output"
echo 'PASS: verification reports the failed write'
