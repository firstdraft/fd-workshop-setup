# First Draft in a Codex Cloud chat

Use a fresh Default environment and one trusted app with fictional data. Keep the setup
checkout, private runtime and app in separate directories directly under `/workspace`.
Work in the learner's repository. Never copy the setup kit or private runtime into it.

## Begin during the conversation

For an existing app skip the interview and [resume work](#return-to-an-existing-app).

1. Ask the first product question now. Start with the last time the problem came up.
   Continue the conversation during setup and sign-in.
2. Use the learner's existing checkout or clone their private repository using its GitHub
   HTTPS clone URL. If Git asks for a username, check access to that repository through
   the connected GitHub integration and retry the clone URL ending in `.git`.
   Check the branch and any existing commit. For a new app expect an empty repository or just its
   README. Preserve all work.
3. Run `bash /absolute/path/to/codex-cloud/begin` from this kit once. Use the single
   absolute directory it prints as `run` in **each** new shell. Start
   `bash "$run/prepare" >"$run/prepare.log" 2>&1` as a background task. This installs
   Ruby, Node and PostgreSQL for this app. The Skill is already available.
4. Read `$run/plugin/skills/create-full-stack-app/SKILL.md`. Follow that Skill in the
   learner's repository through review, approval of the exact Revision and Analysis,
   Compile, implementation and first preview. Use this prefix for each CLI shell,
   setting `run` again first.

   ```bash
   export XDG_CONFIG_HOME="$run/config" NODE_USE_ENV_PROXY=1
   firstdraft_cli() { sh "$run/plugin/skills/create-full-stack-app/scripts/firstdraft.sh" "$@"; }
   firstdraft_cli start
   ```

   Give the owner the device sign-in instructions immediately. Only the owner approves
   sign-in. Keep the CLI state private. The kit installs the published First Draft Skill
   with its bundled CLI. The npm package name includes `claude-code` on both providers.

## Run the app

Wait for preparation to succeed before running app setup. Check `$run/prepare.log` and
`$run/activate`. If a download fails, resolve the specific error and retry preparation
in the same directory after the task exits. Never replace a database to fix setup.

From the app root, in a fresh shell with `run` set to the saved path, check the versions
against the app's Ruby and Node files. Use the app's own lockfiles and README.

```bash
source "$run/activate"
ruby -v
node -v
bash "$run/db" start
bin/setup --skip-server
npm run build
npm run build:css
browser=$(command -v chromium || command -v google-chrome || command -v chromium-browser) &&
  SE_AVOID_STATS=true SE_CACHE_PATH="$run/selenium" SE_BROWSER_PATH="$browser" bundle exec rspec
```

For system specs first check which browser is installed. If Chromium cannot start in
the command sandbox, request normal approval for the spec command, keeping Chromium's
own sandbox enabled. Keep generated drivers and caches outside the app checkout.
Report any missing browser or failing examples. Follow the Skill's verification steps,
including actual browser checks.

## Let the learner try it

Check the port is free before starting. Reuse the right server if already running.
For this private preview start stock Rails on loopback in a background task from the
app root, with `run` set to the same directory.

```bash
source "$run/activate"
exec bin/rails server -b 127.0.0.1 -p 3000
```

Open the working page at `http://127.0.0.1:3000` in shared Cloud Desktop Chrome.
Check the exact journey in that browser, including a form error, correction, save
and reload. Check the actual Desktop. A working browser tab can be hidden behind the
wallpaper. Open Chrome from the dock if needed. If the app has no tab, enter its
loopback address in that Chrome window. Verify the app is visible. If available,
open the Desktop viewer. Tell the learner to choose
**Summary → Desktop → Take over** and give them the name of the tab.
Leave the app running. Wait for them to return control before using that browser again.

Keep Rails on loopback. Skip HTTP Preview, public tunnels and changes to Rails framing,
host, cookie and CSRF settings. The hosted card can discard a form's validation response.
Rebuild changed assets and reload after edits. Report which checks actually passed.
Show the intended Git diff and staged files before an authorized push, excluding private
planning notes, screenshots, credentials and local state. Confirm the remote commit.

## Return to an existing app

Check the app's branch and pending changes first. Reuse the existing checkout.
If you lost the runtime path, look for `/workspace/fd-cloud.*/skill-ready`.
Use the parent directory of the marker from this app's setup as `run`. Confirm which
runtime belongs to the app before sourcing anything. If only an old database remains
under `/workspace/fd-pg.*`, investigate before starting another.

If `$run/activate` is missing, check the preparation task and its `$run/prepare.log`.
Wait for a running task. If it exited early, run `bash "$run/prepare"` again in that
same runtime. Once it succeeds, source `$run/activate` in each app shell. Check
`bash "$run/db" status` and start the database if stopped. Restart only missing processes,
preserve the records and [reopen the app](#let-the-learner-try-it).

On a fresh machine clone the saved app branch. Follow its own instructions. For an app
matching the kit's tool versions, run `begin` and `prepare` as above and follow
[Run the app](#run-the-app). A new development database starts with the app's sample data.
You can develop an existing app without another interview, First Draft login or Compile.
