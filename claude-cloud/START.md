# First Draft in Claude Code on the web

Run this in the learner's selected GitHub checkout on a single-user Linux cloud VM. Use the actual Git root even if
it is under `/home`. Keep this kit and its private runtime outside the app. Use fictional records. This web-only path
uses First Draft's general setup.

## Begin during the interview

For a compiled app, [resume work](#return-to-an-existing-app).

1. Ask the first product question in chat now. Ask what happened the last time the problem came up, or follow up on a
   concrete choice they already mentioned. Keep asking and answering during setup and sign-in.
2. Use the checkout Claude made for the selected repository and confirm its branch and `origin`. Expect the learner's
   README or the First Draft starter for a new project. Preserve any existing work. If the starter printed a
   runtime path and started preparation, set `run` to that path and go to step 4. Otherwise
   [get the kit](#get-the-kit) outside the learner's Git root.
3. From the app root, run `bash /absolute/path/to/claude-cloud/begin`. It prints the private runtime path. Set `run`
   to that absolute path in each shell. Start `bash "$run/prepare" >>"$run/prepare.log" 2>&1` in a separate Bash
   background task. The task installs the runtime while you and the learner work on the app together. Save the task
   ID so you can check it later.
4. Read `$run/plugin/skills/create-full-stack-app/SKILL.md`. Run `start` now from the app root with the packaged
   helper. Give the learner the device sign-in instructions when the CLI prints them. Only they approve it. Keep
   the same private CLI configuration for the entire session, including when activating the runtime later.

   ```bash
   export XDG_CONFIG_HOME="$run/config" NODE_USE_ENV_PROXY=1
   firstdraft_cli() { sh "$run/plugin/skills/create-full-stack-app/scripts/firstdraft.sh" "$@"; }
   firstdraft_cli start
   ```

   Use the cloud environment's configured proxy. If the environment blocks a host, name the exact host and ask
   the learner to allow it in the environment's Limited network settings. Preserve the environment's other controls.
   The service needs `firstdraft.com`. The preview connector needs HTTPS and WebSockets to `tunnel.firstdraft.build`.
   If the stock Node cannot use the configured proxy, look for `/opt/node24/bin/node` and put its directory first on
   `PATH` for the CLI. If it is unavailable, continue the interview until the prepared Node is available.

Follow the Skill in the learner's repository. Share the Project link and the first live Screen when available. Show
the matching published review, including the exact Revision and Analysis, and wait for the learner to approve those
inputs before Compile. Keep using the same repository through materialization and through the first working preview.

## Get the kit

Use `claude-cloud/` in a checkout of the [public kit](https://github.com/firstdraft/fd-workshop-setup) if you have one
outside the app. Otherwise resolve the public `main` branch once and fetch the three files at that commit. Keep the
learner's app as the current working directory.

```bash
kit=$(mktemp -d /tmp/fd-claude-kit.XXXXXXXX)
repository=https://github.com/firstdraft/fd-workshop-setup
if ref=$(git ls-remote "$repository" refs/heads/main) && [[ -n "$ref" ]]; then
  read -r revision _ <<<"$ref"
else
  patch=$(curl --proto '=https' --retry 2 --max-time 30 -fsS "$repository/commit/main.patch") || exit
  read -r _ revision _ <<<"$patch"
fi
[[ "$revision" =~ ^[a-f0-9]{40}$ ]] || exit 1
source_url="https://raw.githubusercontent.com/firstdraft/fd-workshop-setup/$revision/claude-cloud"
for file in begin prepare db; do
  curl --proto '=https' --retry 2 --max-time 60 -fsS "$source_url/$file" -o "$kit/$file" || exit
done
```

The path to the setup script is `$kit/begin`. Keep it with `prepare` and `db`.

## Run and verify the app

Check the background task and `$run/prepare.log`. Wait for it to succeed before app setup. If it failed, fix the
specific error and retry preparation in the same runtime after the previous task exits. From the app root, source
`activate` in each new app shell and use the generated README for the app's tool versions, setup, assets, and specs.

```bash
source "$run/activate"
ruby -v
node -v
bash "$run/db" start
bin/setup --skip-server
npm run build
npm run build:css
```

Before running specs, compare `google-chrome --version` and `chromedriver --version` if both commands are installed.
When their major versions differ, run `SE_SKIP_DRIVER_IN_PATH=true bundle exec rspec` so Selenium selects a matching
driver. Otherwise, run `bundle exec rspec`. Use the same choice for later spec runs in this VM.
[Selenium Manager settings](https://www.selenium.dev/documentation/selenium_manager/#configuration)

Complete the agreed work before sharing the preview. Follow **Temporary cloud preview** in the Skill, using a clean
development workspace with sample data. Check for a running preview with
`tmux -S "$run/preview.sock" has-session -t '=firstdraft-preview'`. Reuse it if the app is online. If the session is
still running but the link stays offline, check the log. For a restart, end that session with `kill-session` as shown
below, then start it again without retiring the link. From the app root, with `run` set to the original directory,
launch the preview as follows. A dedicated tmux session keeps it running beyond Claude's Bash background command
limit when the VM is awake.

```bash
source "$run/activate"
export XDG_CONFIG_HOME="$run/config" NODE_USE_ENV_PROXY=1 FIRSTDRAFT_PREVIEW_RUNTIME="$run"
helper="$run/plugin/skills/create-full-stack-app/scripts/firstdraft.sh"
tmux -S "$run/preview.sock" new-session -d -s firstdraft-preview -c "$PWD" \
  bash -c 'umask 077; exec sh "$1" preview >"$2" 2>&1' bash "$helper" "$run/preview.log"
```

Check `$run/preview.log` for `preview_url` or a startup error. When a receipt appears, check that the tmux session is
still running. If a quick restart printed a receipt and then exited while the old preview was stopping, repeat the
launch in the same runtime. Verify representative app flows. Report any browser check you could not run. Give the
learner a clickable **Open preview** link from the receipt. Anyone with the link can use the app while it is online,
subject to the app's access rules. The trial applies to the account publishing the link. If the trial is unavailable,
continue setup and local verification, then explain what remains. Keep the preview session running for the learner.

To stop the live link, from the original app and with the same `XDG_CONFIG_HOME` and Node environment, run
`firstdraft_cli preview stop` as defined above. Once it confirms `stopped: true`, end the original preview process with
`tmux -S "$run/preview.sock" kill-session -t '=firstdraft-preview'` if the session is still running. This closes the
preview's Rails process and keeps the database and app files. Follow the Skill's recovery instructions for errors.
Ending the session by itself can leave the link resumable.

Use the Skill's **Leave a usable repository** guidance. Retain the submitted Plan, approved Screen sources, app-owned
continuation instructions, and the original `.firstdraft/gaps.json`. The CLI uses that GapSet to match a fresh clone
to its Compilation when publishing a new preview. Keep private CLI state, credentials and unrelated files outside the
commit. Show the learner the staged changes and push only when authorized. Verify the remote branch and commit.

## Return to an existing app

Check the selected checkout, branch and pending changes. In a fresh VM, start from the saved GitHub branch the
learner named, even if the new session opens on the repository's default branch. Preserve pending work. Read the
app's `AGENTS.md` and README first. Recover unfinished first-preview work from its continuation files, code and
tests. Follow the Skill's **Resume the first preview** guidance. Local app work needs no First Draft sign-in or
new Compile.

In the original VM, reuse the saved `run` path. If it is unknown, [get the kit](#get-the-kit) and run `begin` from the
same Git checkout to recover it. If the app or VM stopped, source the original `activate`, check `bash "$run/db" status`,
and follow the preview steps above with the original configuration. Reuse an already working preview. Preserve local
records and the original login. The same link can return if the original workspace and grant survived. A link retired
with Stop cannot be reused.

In a fresh VM, follow the app's own runtime requirements. If its tool versions match the kit, `begin` and `prepare`
can install a fresh local runtime. Use the [app setup and spec commands](#run-and-verify-the-app) to load its
checked-in sample data and choose the browser driver for this VM. Explain which work was saved and which records or
unpushed edits depended on the previous VM. If the learner wants a new live preview, use the existing app and its
original Compilation, sign in as the authorized publisher, and follow the Skill to get a new link. Do not recompile
an existing app to restore the preview.

For a maintenance request on a monitored app, read `$run/plugin/skills/maintain-app/SKILL.md`.
Export `XDG_CONFIG_HOME="$run/config"` and `NODE_USE_ENV_PROXY=1` in each shell. When the
checkout has no First Draft files, the CLI can match the app by its GitHub remote. If the
remote is missing, points to a proxy or matches several Projects, follow the Skill's
`--targets` and `--project` steps. Keep the list private.

This lookup needs CLI 0.14.3 or later. Reusing a runtime keeps its original CLI. If you need
the lookup and have an older CLI, open the saved branch in a fresh cloud VM and run this
kit's `begin` there. Leave the original runtime in place.
