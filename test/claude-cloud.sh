#!/usr/bin/env bash
# Run in a fresh single-user Linux container as the session user.
# Pass --published or an absolute path to the pinned release archive to check package installation too.
set -euo pipefail
[[ $(uname -s) == Linux ]] || { echo 'Run the Claude Cloud setup test in a fresh Linux container.' >&2; exit 1; }
umask 077
kit=$(cd "$(dirname "$0")/../claude-cloud" && pwd -P)
app=$(mktemp -d "$HOME/firstdraft-app.XXXXXXXX")
cd "$app"
git init -q
printf '%s\n' '# My web app' >README.md
git add README.md
git -c user.name=Learner -c user.email=learner@example.invalid commit -qm 'Start the app'

bad_package=$(mktemp)
printf 'corrupt archive\n' >"$bad_package"
if message=$(bash "$kit/begin" "$bad_package" 2>&1); then
  echo 'Unexpected success with a corrupt archive.' >&2
  exit 1
fi
[[ "$message" == *'plugin.tgz: FAILED'* ]]
rm -- "$bad_package"

case ${1:-} in
  '')
    # Exercise runtime setup independently of npm release timing.
    run=$(mktemp -d /tmp/fdstarter.XXXXXXXX)
    cp "$kit/prepare" "$kit/db" "$run/"
    touch "$run/skill-ready"
    ;;
  *)
    package=("$1")
    if [[ "$1" == --published ]]; then package=(); fi
    run=$(bash "$kit/begin" "${package[@]}")
    [[ $(bash "$kit/begin") == "$run" && $(<"$run/app-root") == "$app" ]]
    export XDG_CONFIG_HOME="$run/config" NODE_USE_ENV_PROXY=1
    helper="$run/plugin/skills/create-full-stack-app/scripts/firstdraft.sh"
    [[ $(sh "$helper" --version) == 0.14.3 ]]
    test -s "$run/plugin/skills/maintain-app/SKILL.md"
    [[ $(sh "$run/plugin/skills/maintain-app/scripts/firstdraft.sh" maintain --help) == *'--targets'* ]]
    sh "$helper" generate uuid
    ;;
esac
[[ $(stat -c %a "$run") == 700 && "$run" =~ ^/tmp/fdstarter\.[A-Za-z0-9]{8}$ ]]
(
  flock -n 9
  if bash "$run/prepare" 9>&-; then
    echo 'Unexpected concurrent installation.' >&2
    exit 1
  fi
) 9>"$run/prepare.lock"
bash "$run/prepare"
export DATABASE_URL=postgres://example.invalid/db DB_HOST=example.invalid
# shellcheck source=/dev/null
source "$run/activate"
[[ -z ${DATABASE_URL+x} && -z ${DB_HOST+x} && "$PGHOST" == "$(<"$run/cluster")" ]]
[[ "$PGHOST" =~ ^/tmp/fdstarter-pg\.[A-Za-z0-9]{8}$ ]]
[[ $(ruby -e 'puts RUBY_VERSION') == 4.0.10 && $(node -v) == v24.22.3 ]]
bash "$run/db" start
trap 'bash "$run/db" stop' EXIT
[[ -S "$PGHOST/.s.PGSQL.$PGPORT" ]]
pid=$(head -1 "$PGHOST/data/postmaster.pid")
bash "$run/db" start
[[ $(head -1 "$PGHOST/data/postmaster.pid") == "$pid" ]]
if bash "$run/prepare"; then
  echo 'Unexpected reinstallation.' >&2
  exit 1
fi
[[ $(head -1 "$PGHOST/data/postmaster.pid") == "$pid" ]]
bash "$run/db" stop
if [[ -n ${1:-} ]]; then
  FIRSTDRAFT_PREVIEW_RUNTIME="$run" node --input-type=module - \
    "$run/plugin/vendor/cli/src/preview-runtime.js" <<'JS'
const { prepareDatabase } = await import(process.argv[2]);
prepareDatabase(process.cwd());
JS
else
  bash "$run/db" start
fi
[[ -S "$PGHOST/.s.PGSQL.$PGPORT" && -z $(git status --porcelain) ]]
