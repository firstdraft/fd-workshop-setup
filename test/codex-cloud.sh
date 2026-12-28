#!/usr/bin/env bash
# Run in a fresh container. Downloads the real pinned packages. No user login.
# docker run --rm -v "$PWD":/kit:ro -w /workspace node:24-bookworm bash /kit/test/codex-cloud.sh
set -euo pipefail
kit=$(cd "$(dirname "$0")/../codex-cloud" && pwd)
cd /workspace

mkdir app
cd app
git init -q
run=$(bash "$kit/begin")
[[ -d "$run/config" && $(stat -c %a "$run") == 700 ]]
[[ $(bash "$kit/begin") == "$run" && $(<"$run/app-root") == "$PWD" ]]
git init -q /workspace/other-app
if message=$(cd /workspace/other-app && bash "$kit/begin" 2>&1); then
  echo "Unexpected reuse of another app's runtime" >&2
  exit 1
fi
[[ "$message" == *"$run"* ]]
export XDG_CONFIG_HOME="$run/config" NODE_USE_ENV_PROXY=1
helper="$run/plugin/skills/create-full-stack-app/scripts/firstdraft.sh"
[[ $(sh "$helper" --version) == 0.14.3 ]]
test -s "$run/plugin/skills/maintain-app/SKILL.md"
[[ $(sh "$run/plugin/skills/maintain-app/scripts/firstdraft.sh" maintain --help) == *'--targets'* ]]
help=$(sh "$helper" preview --help)
[[ "$help" == *'firstdraft preview stop'* ]]
sh "$helper" generate uuid
(
  flock -n 9
  if bash "$run/prepare" 9>&-; then
    echo "Unexpected concurrent installation" >&2
    exit 1
  fi
) 9>"$run/prepare.lock"
bash "$run/prepare"
export DATABASE_URL=postgres://example.invalid/db DB_HOST=example.invalid
# shellcheck source=/dev/null
source "$run/activate"
[[ -z ${DATABASE_URL+x} && -z ${DB_HOST+x} && -z $(git status --porcelain) ]]
ruby -v
bundle --version
node -v
npm -v
bash "$run/db" start
trap 'bash "$run/db" stop' EXIT
[[ -S "$PGHOST/.s.PGSQL.$PGPORT" ]]
pid=$(head -1 "$PGHOST/data/postmaster.pid")
bash "$run/db" start
[[ $(head -1 "$PGHOST/data/postmaster.pid") == "$pid" ]]
if bash "$run/prepare"; then
  echo "Unexpected reinstallation" >&2
  exit 1
fi
[[ $(head -1 "$PGHOST/data/postmaster.pid") == "$pid" ]]
bash "$run/db" stop
sleep 60 &
other=$!
printf '%s\n' "$other" > "$PGHOST/data/postmaster.pid"
for command in status start stop; do
  if message=$(bash "$run/db" "$command" 2>&1) || [[ "$message" != *"PID $other does not match"* ]]; then
    echo "Failed to recognize a reused PID for $command" >&2
    exit 1
  fi
done
kill "$other"
rm "$PGHOST/data/postmaster.pid"
bash "$run/db" start
[[ -S "$PGHOST/.s.PGSQL.$PGPORT" && -z $(git status --porcelain) ]]
node --input-type=module - "$run/plugin/vendor/cli/src/preview-runtime.js" <<'JS'
const { prepareDatabase } = await import(process.argv[2]);
prepareDatabase(process.cwd());
JS
