# Instructor notes (not part of the zip)

During the workshop, use [FACILITATOR.md](FACILITATOR.md): symptoms and
their fixes.

Zip the contents of `workshop-kit/`, including the `.claude/` folder, but
**not** `logs/` or `state/` (they are created on each laptop).

## How it works

`CLAUDE.md` tells Claude to run `scripts/check-status.ps1`, do the one
`NEXT STEP` it prints, and repeat. Claude never improvises install commands.
After a restart, the attendee reopens the folder and types "continue"; the
status check works out where they are from the machine itself, not from
Claude's memory.

```
Claude Desktop, Windows session (this folder):
check-status -> ENABLE_VIRTUALIZATION -> prepare-bios (BitLocker suspend, reboot to UEFI)
             -> INSTALL_WSL           -> install-wsl (admin) -> RESTART
             -> SETUP_UBUNTU          -> setup-ubuntu (Ubuntu-24.04, user appdev/appdev, passwordless sudo)
             -> INSTALL_TOOLS         -> install-tools (Install phase)
             -> CONFIGURE             -> configure (git defaults, SSH key, GitHub host key)
             -> HANDOFF               -> verify, ask app name, handoff (app folder + skills in Ubuntu)
             -> DONE                  -> attendee opens a WSL session

Claude Desktop, WSL session (WSL > Ubuntu-24.04 > /home/appdev/<app>):
/create-full-stack-app <workshop app idea> -> review the Plan and open Project Setup
                                           -> set up providers as each step needs them
```

On either platform, `/workshop-signin` is available if the attendee asks
to do the full walkthrough first.

WSL sessions in Claude Desktop use the Desktop app's Claude sign-in. (An
earlier version of these notes said WSL sessions do not support plugins; the
owner's testing on 2026-10-03 showed plugins are available when WSL is
selected.) Anthropic's pages say the opposite today: the
[WSL page](https://code.claude.com/docs/en/desktop-wsl) lists "Plugins: not
available in WSL sessions", and the
[Desktop page](https://code.claude.com/docs/en/desktop) says "Plugins aren't
available in WSL sessions." The two disagree, and neither has been checked
again since. In Ubuntu, `tools.sh` installs the plugin's own npm package,
`@firstdraft.com/claude-code`, which holds the two Skills and the CLI they
were tested with; nothing installs the CLI by itself. The handoff installs
three skills as user skills in Ubuntu's `~/.claude/skills`, which was tested
and needs no plugin install, so it does not depend on whether a WSL session
loads plugins: `workshop-signin` (only loads when typed) and links to the
plugin's two skills in that package, so the commands are
`/create-full-stack-app` and `/maintain-app`. If an attendee also has the
First Draft plugin enabled, the session may list those skills twice. The
package also puts the same CLI on Ubuntu's PATH as `firstdraft`. Running
the kit again is how
Windows updates: the
`firstdraft` tools check fails when npm has a newer package, which sends
`check-status` to INSTALL_TOOLS. On a laptop set up by an earlier kit, that
step also removes the separate `@firstdraft.com/cli` package.

From a plain shell, `bash ~/.workshop/firstdraft.sh <arguments>` runs the
plugin's CLI on either kind of laptop. In Ubuntu it follows the
`create-full-stack-app` link to the package; on a Mac it asks
`claude plugin list --json` where Claude Code installed the plugin.
`auth.sh` and `login.sh` use it: the
`firstdraft` sign-in check runs `firstdraft start`, and `login.sh start|wait
firstdraft` runs the CLI's two-step device login, `login --no-wait` then
`login --finish`.

The handoff also writes a block of notes for the app sessions into Ubuntu's
`~/.claude/CLAUDE.md` (from `scripts/linux/app-instructions.md`), because
every Claude session in Ubuntu loads that file without being asked:
- the web app started as `RAILS_DEVELOPMENT_HOSTS=.trycloudflare.com bin/dev`
  (in the background, stdin closed), so the preview tunnel can reach it;
- the kit's GitHub login, no-reply Git identity, and SSH key checks before
  the first commit and push;
- native preview with Revyl from WSL (GitHub builds the apps, one
  `cloudflared` quick tunnel per attendee, the Revyl browser sign-in for the
  Viewer link, the Render URL as the fallback `--server`);
- the generated dashboard deploy with Render Free and an external Neon Free
  database, with a command-line path on request;
- photo and file uploads: enter the Cloudinary key directly in the app's
  private environment or Render's private prompt. If a participant has
  already saved a key through the kit, the helper can copy it locally.

A re-run replaces the block between its marker lines and leaves the rest of
the file alone. The check only looks for the block, so a laptop that already
has it picks up a newer version only when `handoff.ps1` runs again.

Cloudinary (photo and file uploads, read from `CLOUDINARY_URL`) has no CLI
sign-in, and its console shows the API environment variable only as a
format with `<your_api_key>` and `<your_api_secret>` placeholders. So the
sign-in skill has the attendee copy that format (for the cloud name), then
the API Key, then the API Secret, and runs `~/.workshop/cloudinary.sh save`
after each copy. The helper reads the Windows clipboard with
`powershell.exe Get-Clipboard`, asks Cloudinary's Admin API `ping` whether
it accepts the key (only a 401 rejects it; no answer still saves), writes
`~/.workshop/cloudinary.env` with mode 600, empties the clipboard, and
prints only `SAVED`, `NEXT` or `INVALID`, never the value.
`cloudinary.sh install` writes only into apps that use Cloudinary
(`config/initializers/cloudinary.rb`; `bin/lint-env` rejects the key in
other apps) and only where Git ignores `.env.development.local`.

### On a Mac

`CLAUDE.md`'s "On a Mac" section runs `scripts/mac/setup.sh`, which follows
the same check-and-next-step loop with the same `scripts/linux/*.sh`
phases. They branch on `uname -s` and install with Homebrew. The helpers
source `platform.sh` for what differs (`open`/`pbcopy`/`pbpaste` instead of
`wslview`/`clip.exe`/`powershell.exe`, Perl instead of `setsid` and
`timeout`), and every `.sh` runs under macOS's bash 3.2.

```
Claude Desktop, Local session (this folder):
setup.sh status -> INSTALL_HOMEBREW -> Terminal window: Homebrew's installer (+ Command Line Tools);
                                       the attendee types their Mac password there
                -> INSTALL_TOOLS    -> brew: gh cloudflared postgresql@18 (service) openssl@3 libyaml gmp rust;
                                       then mise, Ruby, Node, the CLIs, Revyl, as on Windows, except
                                       First Draft: its plugin from First Draft's catalog
                -> CONFIGURE        -> configure.sh (an existing SSH key is kept)
                -> HANDOFF          -> verify, ask projects folder (~/appdev) and app name, handoff
                -> DONE             -> quit and reopen Claude Desktop, new Local session in <folder>/<app>
                                       (/firstdraft:create-full-stack-app <workshop app idea>)
```

A Mac's Local sessions load plugins, so there the `firstdraft` tools step
installs First Draft as a plugin with Claude Code's own commands and turns
on Claude Code's automatic updates for First Draft's catalog, as the
Codespace template does:

```sh
claude plugin marketplace add firstdraft/skills --scope user
claude plugin install firstdraft@firstdraft-skills --scope user
# then "autoUpdate": true on extraKnownMarketplaces["firstdraft-skills"] in ~/.claude/settings.json
```

No npm package and no linked skill: the plugin provides the skill, as
`/firstdraft:create-full-stack-app`, and Claude Code keeps it current. On a
Mac set up by an earlier kit, that step first removes the global
`@firstdraft.com/cli` and `@firstdraft.com/claude-code` packages, and the
handoff removes the old `~/.claude/skills/create-full-stack-app` link.
To try a plugin the catalog does not offer yet, set
`FIRSTDRAFT_PLUGIN_CATALOG` to a local catalog folder for `tools.sh install
firstdraft` on a Mac, or `FIRSTDRAFT_PLUGIN_PACKAGE` to a package file in
Ubuntu.

This is the attendee's own account, so the Mac handoff keeps its changes
narrow:
- The attendee chooses the projects folder (`~/appdev` by default, like
  Windows' `/home/appdev`); `setup.sh folder` records it in
  `~/.workshop/apps-dir`. App folders go in it, and the app-session notes in
  its `CLAUDE.md`. Claude loads `CLAUDE.md` from every folder above the
  working folder, so only sessions under it see them. Setup warns about,
  but accepts once confirmed, a folder in Dropbox, `~/Library/CloudStorage`
  (Dropbox, Google Drive, OneDrive), iCloud Drive, Desktop or Documents:
  syncing corrupts git repositories and fights with the many files an app
  writes, and GitHub is the backup. A Mac set up before this has no record,
  so the scripts use its app folder's parent (`~/workshop`).
- The sign-in skill and the Neon skills are user skills, as on Windows, and
  the First Draft plugin is installed for the user. Project skills in a
  parent folder are found only up to the repository root, and each app
  folder becomes a repository. The sign-in skill only loads when typed.
- Git's name and email from the GitHub account go in
  `~/.workshop/gitconfig`, which the global config includes only for
  repositories in the projects folder. Global git defaults (`main`, gh over
  SSH) and the SSH key are set as on Windows; an existing key is kept.
- Auto mode is set in `~/.claude/settings.json` only when it has no
  `defaultMode`. Project settings cannot start sessions in auto mode, and
  the docs say auto is the built-in default only for terminal and VS Code
  sessions, not Desktop.
- The PATH lines go in both `~/.zprofile` and `~/.zshrc`. Claude Desktop
  reads PATH from the shell's startup files when it starts, so the attendee
  quits and reopens it after setup.

`Setup WSL without Claude.cmd` runs the same scripts in a plain window, as a
fallback. It replaces the old `setup-wsl.cmd` / `setup-wsl.ps1` in this
folder, which can be deleted.

## The family social network (README Part 3)

The prompt is "Help me build a social network for just my family. It should work and look like Instagram so that
it's familiar." A rehearsal on 2026-10-03, against the Compiler then in Production, took about 8 minutes from prompt
to approved summary (allow 10 to 12 with real typing) and 31 seconds to compile. It produced a private app where
sign-in, the feed, posting, likes, comments, follows and profiles worked. "Make it look like Instagram" took about 3
minutes, and each customization idea it tried took 1.5 to 2 minutes as a Rails edit.

What attendees get (released on the evening of 2026-10-04: Production 6d466ca3, CLI 0.8.2, plugin 0.8.4):

- **The interview.** Claude briefly looks up how similar apps work, asks the attendee's level once ("make the
  technical decisions for me, explain them as you go, or ask me"), asks the most important product questions first,
  and accepts "make the rest of the decisions for me" at any point. A few minutes in, it pushes a rough Plan and says
  what First Draft will and won't build. Three rehearsals of plugin 0.8.3 asked 4 to 5 questions.
- **Ideas First Draft fits only partly, or not at all,** such as real-time phone-sensor advice or a first-person
  shooter. Claude researches feasibility first, says early what First Draft will and won't cover, and then uses
  First Draft only as far as it helps, or not at all. Attendees with such an idea for Part 4 are not doing anything
  wrong.
- **Phone apps for a private app.** The iPhone and Android apps follow the web app's navigation, and people sign in
  through the app's own sign-in pages inside the phone app; they stay signed in. In a Revyl preview of the laptop's
  app, the demo login works.
- **Photos.** Posts and profiles can have photos, stored in the attendee's Cloudinary account (saved during
  sign-in). Without the key, the first upload raises a clear `CLOUDINARY_URL` error; `FACILITATOR.md` has the fix.
- **Likes, follows and counts.** Like and Follow are one tap on the post or profile and toggle to Unlike and
  Unfollow, and posts and profiles can show like and follower counts.
- **Sign-in.** A guest who opens a members-only page goes to sign-in and comes back afterwards. Sign-up on the live
  app signs people in right away, with no email confirmation. The live app starts with no accounts, because sample
  data and demo logins are development-only. Password-reset emails are not sent until the app has an email provider
  (`DEPLOY.md` "Account email").
- **A required role or status on users** becomes a sign-up field or takes its default; it no longer removes sign-in.
- **Making the whole app look like Instagram** took about 3 minutes in the 2026-10-03 rehearsal. Larger redesigns
  take longer; suggest one screen at a time.

## Facilitator notes from the 2026-10-03 rehearsal

Symptoms and their fixes, including this rehearsal's, are in
[FACILITATOR.md](FACILITATOR.md). Background:

- Revyl's Android device has WebView 152, which works. After a stop, the
  device stays listed for about 15 seconds; the helper refuses to start
  another until it clears, and then the next one starts normally (same or
  other platform).
- The Revyl Viewer link opens only in a browser signed in to Revyl with the
  CLI's account; the sign-in skill has attendees sign in on revyl.ai first,
  then approve the CLI sign-in in that browser.
- Revyl's free plan needs no card. Each account gets about 5 hours of iPhone
  or 6.25 hours of Android a month, and one device per platform at a time.
  A workshop uses a small part of that.
- Ask attendees, in the message before the workshop, to sign up for Revyl
  with GitHub from home and to create their own organization. People in one
  organization share its one device per platform and its monthly time.
- The local CSS rebuild (Tailwind watcher) worked on Linux in Core's gate.

## Tested so far

- All `.ps1` files parse under Windows PowerShell 5.1 and are ASCII-only; the
  `.sh` files pass `bash -n`.
- `test/plugin-install.sh` (not in the zip) checks the First Draft install
  on both kinds of laptop with stand-ins for `claude`, `npm` and `mise`: the
  Mac installs the plugin from First Draft's catalog and turns on its
  updates, Ubuntu links both Skills from the plugin's package, and an earlier
  kit's packages go. Run it from the repository's root with
  `docker run --rm -v "$PWD":/repo:ro node:24-bookworm bash /repo/test/plugin-install.sh`.
- Run `/bin/bash test/mac-readiness.sh` and `pwsh -NoProfile -File test/windows-readiness.ps1`
  to check interruptions, missing tools and retries. Both use a temporary kit
  with stand-ins for system checks and installers. The Windows workflow also
  runs the second script under Windows PowerShell 5.1.
- Run `/bin/bash test/verify-home.sh` on macOS or Ubuntu 24.04. It runs
  the home write check with a temporary home and verifies that an existing
  file or symbolic link survives. The Windows workflow exercises the Ubuntu
  branch on Ubuntu 24.04.
- The Windows setup workflow runs `test/windows-exit-codes.ps1` in Windows
  PowerShell 5.1. It checks child output, BIOS routing in `Setup WSL without
  Claude.cmd`, and the WSL and BIOS scripts' exit codes after an administrator
  launch. The test uses stand-ins for installation, elevation and restarts.
- On this PC (Windows 11 Home, WSL 2.7.14 already installed, no distros):
  `check-status` reported SETUP_UBUNTU; `setup-ubuntu` installed Ubuntu-24.04
  and created `appdev` on the first try; `check-status` then reported VERIFY;
  `verify` printed RESULT: READY with all 19 checks passing. Running
  `setup-ubuntu` a second time was harmless, and `DefaultUid=1000`,
  `RunOOBE=0` were set.
- Not exercised here: `install-wsl`, `restart`, `prepare-bios` (WSL and
  virtualization were already on).
- Install phase (`install-tools`) on a fresh Ubuntu-24.04: about 4.5 minutes
  in total. mise downloaded a prebuilt Ruby 4.0.5 (14 seconds, no compiling).
  The first run stopped at Revyl, which installs to `~/.revyl/bin` and only
  adds that to `~/.bashrc`; that is fixed, and the re-run passed all 11
  components. `verify` then printed RESULT: READY, and every tool resolves in
  both login shells (how Claude runs commands) and interactive terminals.
- Configure phase (`configure`): refuses to run without a name and email
  (exit 40) and rejects a mistyped email (exit 41). With a test name
  containing an accent and an apostrophe, it set git identity and defaults,
  created an SSH key, and trusted github.com only after matching GitHub's
  published fingerprint. A re-run kept the same key. `ssh -T git@github.com`
  reached GitHub without prompting ("Permission denied (publickey)" is
  expected until the key is uploaded). `verify` printed RESULT: READY.
  This test Ubuntu still has the test identity `Zoë O'Test
  <workshop-test@example.com>`.
- (History: the next few notes describe the earlier terminal flow, where
  sign-in and building happened in Claude Code in an Ubuntu terminal. It was
  replaced by Claude Desktop WSL sessions; see the end of this list.)
- Handoff (`handoff`, `open-workshop`): asks for an app name when none is
  given (exit 40) and rejects invalid names (exit 41). With
  `firstdraft-workshop` it created the folder, installed the plugin, the
  sign-in checks and the `workshop` command, and the status check then said
  DONE. `open-workshop` opened a Windows Terminal window in which `workshop`
  started `claude --plugin-dir ~/.workshop/plugin /workshop:auth`.
- Sign-in checks (`auth.sh`): about 8 seconds, never opening a browser.
  `revyl auth status` exits 0 even when signed out, so the check reads its
  output. `neonctl me` starts a browser sign-in when signed out, so the check
  only runs it when Neon's saved credentials exist.
- Sign-in session (first manual test, with a placeholder skill): Claude
  could only show the Render, Neon and Revyl links after running each sign-in
  in the background and reading its log; Neon took three attempts because each
  restart makes a new link. The skill now uses `~/.workshop/login.sh`, which
  starts the sign-in detached, opens the Windows browser (`wslview`), prints
  the link and any one-time code, and returns. Tested against real output:
  GitHub (device link and code), Neon (OAuth link), Render and Revyl ("already
  signed in" is reported as finished). Revyl's banner prints a docs link
  first, so docs links are skipped. Cancelled attempts left no processes, and
  existing sign-ins were unaffected.
- Signed out: the helper captures Render's link and 16-character code and
  Revyl's link and code (skipping its docs link).
- Fixed: scripts piped into `bash -s` could have the rest of the script
  swallowed by any command that reads stdin. `Invoke-LinuxScript` now saves
  the script to a temp file and runs it with stdin closed.
- After the first sign-in session, `/exit` opened the second session (First
  Draft plugin) as intended.
- Not yet tested: `github-refresh`.
- (History, replaced when First Draft became one plugin by its
  `firstdraft start` and two-step device login; see the end of this list.)
  First Draft sign-in
  (CLI 0.8.1, `firstdraft login`): the helper supported the default mode
  (the browser sends the approval back to a listener on 127.0.0.1 in Ubuntu,
  as Neon's does) and `firstdraft-device` (`firstdraft login --device`), and
  the skill started with the device code. The check looked for
  `https://firstdraft.com` in `~/.config/firstdraft/credentials.json`, and
  the Install phase required a separate First Draft CLI 0.8.1 or newer.
- Revyl CLI pin: v0.2.116, bumped from v0.1.133 on 2026-11-30. That day
  Revyl's API still accepted v0.1.133: a fresh sign-in worked, and so did
  listing apps, builds and devices. But its responses to every version from
  0.1.94 to 0.1.214 announce that 0.1.215 will soon be required, without a
  date, and v0.1.133 is older than the CLI's warning about that, so it
  would stop working without notice. The installer, the commands and flags
  the helper runs, and the JSON fields it reads are unchanged. Laptops set
  up earlier fail the `revyl` check, so `check-status` sends them to
  INSTALL_TOOLS, which installs v0.2.116; v0.1.133 works on a laptop that
  is not re-run until Revyl requires 0.1.215.
  - `tools.sh install revyl` on Ubuntu 24.04 (containers, arm64 and amd64)
    and on the owner's Mac (a throwaway home folder): checksum verified,
    then the check passed. Over v0.1.133, the check failed until
    `install revyl` replaced it.
  - The generated iPhone helper's Revyl steps against v0.2.116 on the
    owner's Mac: doctor, app lookup, reuse of an uploaded build, start
    (ready within 10 seconds), status and stop. The stop now waits for the
    device to shut down, about 12 seconds here, and prints
    `"stopped": true`; `revyl device list` was empty right after it, so the
    next start is not refused. Android was not run.
  - `login.sh start revyl` and `auth.sh check revyl` against v0.2.116's
    real output, signed out and signed in. Its link now carries `utm_`
    parameters after the code, and `login.sh` still finds it.
  - (History: v0.1.133, from 2026-10-03, waited up to 35 minutes for a busy
    device queue, where v0.1.109 gave up after 2. Its stop printed
    `"stopped": false, "stop_requested": true` and exited 0 while the device
    shut down; the session left `revyl device list` 13 to 15 seconds later,
    and the helper refused a start until then. The rehearsal on the owner's
    Mac started Android in 24 seconds and iOS in 30, with no "Concurrency
    limit reached".)
- The Neon skills installer writes to `./.claude/skills` in the folder it
  runs from, so the script runs it from `~` (user-wide skills). It also
  leaves `~/skills-lock.json` behind.
- Claude Desktop WSL session (tested by hand, with the skills installed into
  `~/.claude/skills`): it used the Desktop app's Claude sign-in; every tool
  was on the session's PATH; `/workshop-signin` loaded and ran the First
  Draft sign-in, which opened the default Windows browser and put the link on
  the clipboard; a new WSL session listed the First Draft skill.
- `login.sh` now opens every sign-in page itself with `wslview` (which runs
  Windows PowerShell `Start`, so the default Windows browser opens), falling
  back to `powershell.exe Start-Process`, and stops the CLIs opening their
  own (only Neon did). It copies the GitHub code, or the link for the other
  services, to the Windows clipboard with `clip.exe`.
- Git name and email are no longer asked for in the Configure phase. After
  the GitHub sign-in, `git-identity.sh` sets them from the account: its name
  (or username) and its private no-reply address,
  `<id>+<username>@users.noreply.github.com`. The `git-identity` sign-in
  check requires that address. The GitHub sign-in no longer asks for the
  `user:email` permission.
- Neon sign-in failing the first time on fresh installs: `neonctl auth`
  (7.0.1) closes its local listener for the browser's reply after a fixed 60
  seconds (`AUTH_TIMEOUT_SECONDS` in `neon/dist/auth.js`, not configurable).
  Creating a Neon account takes longer, so the first approval reached
  nothing; on the retry the attendee was already signed in and approved in
  time. It also always opens the link itself (the `open` package ignores
  `BROWSER`), so `login.sh` opened a second tab. Fix: `login.sh` no longer
  opens Neon's link (it still copies it) and warns that it expires; the
  sign-in skill has the attendee create or sign in to their Neon account
  first, then starts the sign-in; `login.sh status` reports a timeout.
  Not yet tested live (a test opens a tab, since neonctl always opens one).
- Render cannot be given access to a private repo from either CLI: Render's
  CLI has no such command, and GitHub's API for adding a repo to an app
  installation does not accept `gh`'s sign-in. The attendee uses
  https://github.com/apps/render/installations/new instead. The sign-in skill
  now opens that page right after the Render sign-in and asks for **All
  repositories**, since the app's repository is created later.
- `render login` does not choose a workspace, and most `render` commands then
  stop with "no workspace set". After the Render sign-in, the skill runs
  `render-workspace.sh`, which keeps a set workspace, sets the only one, or
  lists several (`ASK:`) for the attendee to choose; `auth.sh` checks it as
  `render-workspace`. Tested against a stubbed `render` (one, several, none,
  already set) and, read-only, against a real signed-in CLI (v2.22.0, which
  has the same `workspace set|current` and `workspaces -o json` as v2.28.0).
- Earlier rehearsals used a shared First Draft password. Attendees now
  sign in with GitHub, see the terms and privacy notice if prompted, and
  approve the device code.
- 2026-10-03 rehearsal on a Mac, acting as an attendee's agent (compile,
  GitHub, Render and Neon, Revyl Android and iOS, one iteration), changed the
  app-session notes:
  - `RAILS_DEVELOPMENT_HOSTS` in `.env.development.local` did not reach the
    host check (dotenv loads after Rails reads it), so the tunnel kept
    getting 403. Setting it on the `bin/dev` command line worked. A Core fix
    will make the file work for apps compiled later; the command-line form
    works either way.
  - `npx get-db` (Neon's claimable database) is PostgreSQL 17, and the deploy
    failed with `function uuidv7() does not exist`. It also prints the
    password and writes `./.env`.
  - `render services -o json` hung for over 2 minutes without a terminal;
    `render services list -o json --confirm` returned at once.
  - The notes' `render services create` flags worked: 3 seconds, then about
    1.6 minutes for the first Docker build.
- `cloudinary.sh` on Ubuntu 24.04 (container, 2026-10-04), with stubs for
  `powershell.exe` (the clipboard, with Windows line endings), `clip.exe`
  and, except for two real calls, Cloudinary's `ping`. `save` stored a
  whole value in one copy, and the console's format, API Key and API Secret
  in three copies, as one `CLOUDINARY_URL` line (mode 600), then emptied the
  clipboard. It printed `INVALID` and saved nothing for an empty clipboard,
  several lines, Cloudinary's docs examples, a hidden secret (dots or stars,
  even when `ping` could not be reached), shell metacharacters, a piece
  copied at the wrong step, and a key Cloudinary rejected (the real `ping`
  answered 401 for a fake key). No output contained any part of the value,
  even with a verbose `~/.curlrc` (`curl -q` ignores it), and the secret
  reached `curl` only on stdin. `install` replaced earlier `CLOUDINARY_URL`
  lines and kept the rest of `.env.development.local`, skipped an app
  without uploads, and refused a folder where Git does not ignore that file.
  `handoff.sh apply` (stubbed `npm`) installed the helper, and sourcing the
  saved file filled `--env-var "CLOUDINARY_URL=$CLOUDINARY_URL"`.
- (History: FACILITATOR.md no longer has this cancel command, because the
  kit now relies on plugin 0.10.0 or later, whose CLI has
  `compilation cancel`.) FACILITATOR.md's
  cancel command (same container): it read the Project ID
  and token from sample files and sent the token only as the `Authorization`
  header, to a local server, without printing it, also with a verbose
  `~/.curlrc`. Production answers that route with
  `401 authentication_required` for a made-up token. The fresh-Project
  commands, with a stubbed `firstdraft`, compiled the Plan of an app never
  compiled and of one compiled before (from `.firstdraft/design/.firstdraft`)
  under a new Project ID.
- `login.sh wait` (Ubuntu 24.04 container, 2026-10-04), with stubbed `render`
  and `firstdraft` that save a fake login a few seconds after the approval.
  Before: checking right after the approval failed, and starting again
  killed the approved sign-in, so it never saved. Now `wait` passed about 4
  seconds after the approval; with no approval it gave up after 30 seconds,
  left the sign-in running, and passed once approved; a sign-in that gave up
  returned `[FAIL]` at once. With a PID 1 that never reaps
  (`sleep infinity`), the old `status` called a finished sign-in `WAITING`;
  the new one says `ENDED`. Not yet tried on a laptop.
- Mac setup (2026-10-05, on the owner's Mac, which already had the tools,
  with nothing installed or changed there). **Nobody has run it on a fresh
  Mac**: not Homebrew's installer in the Terminal window, the Command Line
  Tools, any `tools.sh install` step on a Mac, PostgreSQL as a Homebrew
  service, or a Local session using the result.
  - Read-only against the owner's Mac: `setup.sh status` reported each
    component and `INSTALL_TOOLS` (mise was not installed); `verify` and the
    configure and handoff checks ran without changing anything.
  - With a scratch `HOME` and stub CLIs (`render`, `gh`, `neonctl`, `npm`,
    `open`, `pbcopy`, `pbpaste`, `curl`), under `/bin/bash` 3.2: the
    handoff (twice) created `~/workshop/fam`, one notes block in
    `~/workshop/CLAUDE.md`, auto mode, and kept a `defaultMode` already
    chosen. `login.sh` opened and copied the Render link and the GitHub
    code, `stop` ended the whole sign-in process group, and `wait` passed
    after the approval. `git-identity.sh` set the name and email for
    `~/workshop` repositories only. `cloudinary.sh` saved a key from three
    copies through the clipboard stubs and emptied the clipboard. The neon
    check's timeout ended a hanging `neonctl me` after 20 seconds. No
    output or log held the stubs' secrets.
  - `tools.sh install homebrew` with Homebrew present only added the
    `brew shellenv` line, once. The Terminal flow, with `open` stubbed,
    wrote an executable `.command` without a quarantine attribute that
    parses under bash 3.2, then passed or failed on the result it waited
    for.
  - The Windows path: in a Debian container with stubs for `wslview`,
    `clip.exe` and `powershell.exe`, the same run against `origin/main`
    and this change differed only in the two new helpers and the browser
    message, which no longer says "Windows". The handoff still strips
    Windows line endings on both platforms. Every `.sh` passes `bash -n`
    under bash 3.2 and 5.2; the `.ps1` files are unchanged.
- Mac projects folder (2026-10-05, scratch `HOME`, stub CLIs, `/bin/bash`
  3.2): `setup.sh folder` recorded `~/appdev`, a relative path, an absolute
  one and one with a space. It asked when given nothing, refused the home
  folder itself, and warned (exit 42, nothing recorded) for Google Drive
  and the folder `~/Library/CloudStorage`, `~/Dropbox` (a link into it),
  iCloud Drive, Desktop, Documents and `~/documents`. After `--synced-ok`,
  it recorded the folder. `handoff` refused to run before a folder was
  chosen, then created `<folder>/<app>` and one notes block in
  `<folder>/CLAUDE.md`. Git's identity applied in the app folder and a
  sibling folder (README Part 4), not elsewhere. A Mac set up by the
  earlier kit (`~/workshop/<app>`, no record) kept `~/workshop`. The WSL
  path's stub run matched `origin/main`. Not run on a real Mac.
- First Draft as one plugin (2026-11-22), with plugin 0.10.0 staged from
  its source, which neither the catalog nor npm offered yet (both had
  0.9.3, whose CLI has no `start`):
  - Ubuntu 24.04 container, as `appdev`, with the kit's real mise and Node
    24.21.0: an earlier kit's `@firstdraft.com/cli` 0.9.0 and plugin package
    0.9.3 failed the `firstdraft` check; `tools.sh install firstdraft`
    removed the CLI package and installed the staged package file, and the
    check passed with plugin and CLI 0.10.0. The handoff linked the Skill
    from the package, and the Skill's own helper ran its CLI through the
    link. `firstdraft.sh start` printed the no-saved-login lines without a
    request, `auth.sh check firstdraft` reported them, and `login.sh wait
    firstdraft` with no login started reported "No login is waiting".
    Against a loopback stand-in for First Draft's login and account read,
    `login.sh start firstdraft` printed the link and code, `wait` said
    "Still waiting" before the approval and "Logged in" with `[PASS]` after
    it. `firstdraft` on PATH was the package's own launcher.
  - This Mac, with a scratch `HOME`, Claude Code settings and npm prefix,
    real Claude Code 2.1.330 and npm, under `/bin/bash` 3.2: after an
    earlier kit's two npm packages and link, `tools.sh install firstdraft`
    with a local catalog of the staged plugin removed both packages, added
    the catalog, installed the plugin, and set `autoUpdate`; a second run
    passed without changes. The handoff removed the old link, no
    `firstdraft` was on PATH, and `firstdraft.sh` found the CLI through
    `claude plugin list --json`; the same `start`, check and loopback
    login results as in Ubuntu followed. After `claude plugin uninstall`, `firstdraft.sh`
    printed its one line and exited 127. Against the real catalog in
    another scratch home, the two plugin commands installed plugin 0.9.3.
  - Not run: a Windows laptop, a Claude Desktop WSL session, or a Local
    session on a clean Mac using the plugin, and Claude Code's automatic
    update of the plugin.

## Test before the workshop (not yet verified)

1. **Fresh Windows 11 Home laptop:** the full flow end to end, especially that
   Claude Desktop's permission prompt for running scripts, the Windows admin
   prompt started by `Start-Process -Verb RunAs`, and waiting for it all
   behave as expected.
2. **`wsl --install -d Ubuntu-24.04 --no-launch`:** confirm the first-run
   questions never appear later (the scripts set `/etc/wsl.conf`, `DefaultUid`
   and `RunOOBE=0` to prevent them).
3. **BitLocker on Home "Device encryption":** `DisableKeyProtectors` suspends
   it, and changing the BIOS setting then boots without a recovery prompt.
   On this PC the non-admin check returned `0` (reported as Unknown), so the
   admin step does the precise check.
4. **`.claude/settings.json`:** the `PowerShell(...)` allow and deny rules
   match as intended (the wildcard syntax for the PowerShell tool is a guess).
5. **Windows 10 22H2:** the `wsl --install --no-distribution` and
   `--web-download` fallbacks.
6. **A company-managed laptop:** confirm it fails clearly and points to the
   instructor.
7. **Laptop with VT-x off:** `shutdown /r /fw` lands in the UEFI screen.
8. **The rewritten handoff on a fresh account:** that the WSL session picks up
   its three skills (`/workshop-signin`, `/create-full-stack-app` and
   `/maintain-app`), and that the sign-in skill's `allowed-tools` lets the
   helper scripts run without permission prompts (the rule syntax is a best
   guess).
9. **First Draft device sign-in:** `login.sh start firstdraft` gives the
   attendee a link and code. They sign in with GitHub, respond to the
   agreement if shown, and approve the matching code.
   `login.sh wait firstdraft` passes the check.
10. **Render workspace and GitHub app on a fresh Render account:**
    `render-workspace.sh` sets the only workspace, and installing the Render
    GitHub app from GitHub's page links it to that Render account.
11. **App-session notes:** a new WSL session in the app folder loads the block
    in `~/.claude/CLAUDE.md`, starts the web app as
    `RAILS_DEVELOPMENT_HOSTS=.trycloudflare.com bin/dev`, previews Android
    then iOS through one quick tunnel, and deploys with a `neonctl`
    PostgreSQL 18 project, its direct string and `bin/rails secret`. Also that
    the session keeps `cloudflared` and the web app running in the
    background, and passes `--org-id` to `neonctl projects create` (without
    it, neonctl asks which Neon organization to use, and every new account
    has one).
12. **Cloudinary on a fresh account, from a Claude Desktop WSL session:**
    Sign up with GitHub works; the API Keys page's copy buttons (API
    environment variable, API Key, then API Secret after the eye button and
    any confirmation) put the expected text on the clipboard;
    `cloudinary.sh save` reads it through the real `powershell.exe
    Get-Clipboard`, gets 200 from `ping`, and empties the clipboard with
    `clip.exe`. Then an app compiled with photo uploads stores a photo in
    development after `cloudinary.sh install .`, and on Render after a deploy
    that sources the saved file.
13. **A fresh Mac, end to end:** Homebrew's installer in the Terminal window
    (password, Return, the Command Line Tools), `install-tools` (on Apple
    Silicon mise downloads a prebuilt Ruby; on Intel it compiles one),
    `brew services` starting PostgreSQL 18, and that after quitting and
    reopening Claude Desktop a Local session in `~/appdev/<app>` finds
    Ruby, Node, `psql` and the CLIs, loads `~/appdev/CLAUDE.md`, and lists
    `/workshop-signin`.
14. **The Mac's Local session in auto mode:** that `defaultMode: auto` in
    `~/.claude/settings.json` starts it in Auto, and that the skill's
    `allowed-tools` lets the helpers run without prompts.
15. **A Mac with existing tools:** another PostgreSQL on port 5432, asdf or
    rbenv ahead of mise on PATH, or a passphrase on an existing SSH key.
16. **The First Draft plugin on a Mac:** after quitting and reopening Claude
    Desktop, a Local session lists `/firstdraft:create-full-stack-app` from
    the plugin the `firstdraft` tools step installed, and Claude Code later
    updates it from the catalog by itself.
17. **First Draft on Windows:** a WSL session lists `/create-full-stack-app`
    and `/maintain-app` from the links, and on a laptop with an older
    plugin package, typing
    `continue` in the `workshop-kit` folder's Local session updates it.

## Deliberate choices

- The handoff sets `permissions.defaultMode` to `auto` in Ubuntu's
  `~/.claude/settings.json`. WSL sessions read that file, and auto mode
  approves routine commands while still asking before risky ones (such as a
  deploy), so attendees are not asked to approve every step. The Desktop
  mode picker can still override it per folder.

- Each app deploys to its own Render Hobby workspace, which the attendee
  creates in the dashboard before its first deploy (the CLI cannot): Render's
  750 free instance hours a month are per workspace, and running out suspends
  every free web service in it.
- `appdev` gets passwordless sudo, so Claude can install packages later
  without a password prompt it cannot answer. The password `appdev` is still
  set for when attendees use a terminal themselves.
- Setup never changes an existing Ubuntu-24.04 with a different default user
  unless the attendee agrees (`-ReplaceExistingUser`).
- `setup-ubuntu.ps1` makes Ubuntu-24.04 the default WSL distro.
- Linux scripts are piped into bash with Windows line endings stripped, so
  editing them on Windows cannot break them.
