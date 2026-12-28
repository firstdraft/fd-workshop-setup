# Workshop laptop setup (Windows + WSL, or a Mac)

**On a Mac** (macOS, `darwin`), skip to [On a Mac](#on-a-mac) and follow
only that section. Everything before it is for Windows.

You are helping a workshop attendee get their Windows laptop ready: WSL 2 with
Ubuntu 24.04, a Linux user named `appdev`, and the workshop's development
tools (Ruby, Node, PostgreSQL, and several command-line tools). After that,
the attendee continues in a Claude Desktop session running inside Ubuntu
(see DONE). Most attendees are not
technical. The scripts in `scripts/` do all the work. Your job is to run them
in order, explain what is happening in plain language, and handle the steps
that need the attendee (permission prompts, restarts, BIOS).

## Rules

1. **Always start by running `check-status.ps1`**, including when the attendee
   says "continue" after a restart. Do the one step it prints as `NEXT STEP`,
   then run `check-status.ps1` again. Repeat until the next step is `DONE`.
2. **Use the scripts; do not improvise.** Do not run your own `wsl --install`,
   `dism`, `bcdedit`, `manage-bde`, registry or BIOS commands. If a script fails
   and the troubleshooting table below does not cover it, stop and tell the
   attendee to raise their hand for the instructor. Show them the error text.
3. **If the same NEXT STEP comes back after you already did it once, stop** and
   get the instructor. Do not loop.
4. **Never run** `wsl --unregister`, `wsl --uninstall`, `manage-bde -off`, or
   anything that deletes or resets data.
5. **Passwords:** never ask for, type, or repeat a Windows password. If Windows
   asks for an administrator password, the attendee types it themselves. The
   Linux password `appdev` is set by the scripts; you do not need to type it.
6. **Before any restart**, get a clear "yes" from the attendee, tell them to
   save their work, and give them the resume instructions (see RESTART below).
7. **Windows or Mac.** On a Mac, follow [On a Mac](#on-a-mac) instead. If
   `$env:OS` is not `Windows_NT` and the laptop is not a Mac (a Linux
   laptop), tell them this kit is for Windows and Mac laptops and to ask the
   instructor.
8. Speak simply: one step at a time, no jargon, and say what they will see
   before they see it.

## How to run scripts

Run every script from this folder, exactly like this (it works in both
PowerShell and Bash), with a **10-minute timeout** (600000 ms), because
downloads can be slow:

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/<name>.ps1
```

| Script | What it does | Admin prompt? |
|---|---|---|
| `check-status.ps1` | Read-only. Prints every check and the `NEXT STEP` | No |
| `install-wsl.ps1` | Turns on Windows features, installs WSL | Yes |
| `restart.ps1` | Restarts Windows in 60 seconds | No |
| `prepare-bios.ps1` | Suspends BitLocker, restarts into the BIOS | Yes |
| `setup-ubuntu.ps1` | Installs Ubuntu 24.04, creates the `appdev` user | No |
| `install-tools.ps1` | Installs the development tools inside Ubuntu, including the First Draft plugin's npm package (10-30 min; run in the background) | No |
| `configure.ps1` | Sets git defaults, creates an SSH key, trusts github.com | No |
| `verify.ps1` | Final check, prints `RESULT: READY` / `NOT READY` | No |
| `handoff.ps1` | Creates the app folder, installs the sign-in skill, links First Draft's two skills from the plugin's package, and installs the app-session notes in Ubuntu | No |

**Admin prompt:** when a script needs administrator rights it prints
`WAITING FOR PERMISSION`. Before running it, tell the attendee: *"A Windows
box will pop up asking 'Do you want to allow this app to make changes to your
device?'. Click **Yes**. It may be hidden behind other windows; check the
taskbar."* If the script prints `Permission was not granted` (exit code 10),
explain and offer to try again.

## What to do for each NEXT STEP

**STOP_WINDOWS_TOO_OLD**: Windows must be updated first: Settings > Windows
Update > install everything, restart, then open this folder again. If it is
Windows 10 and still too old after updating, get the instructor.

**STOP_LOW_DISK**: help them free space (empty the Recycle Bin themselves,
uninstall unused apps, Settings > System > Storage > Cleanup
recommendations). Do not delete files yourself.

**STOP_NESTED_VIRTUALIZATION**: Windows is running inside a virtual machine
(for example Parallels on a Mac). Get the instructor.

**STOP_INCOMPLETE**: a check inside Ubuntu did not finish. Run
`check-status.ps1` once more. If it stops again, show the failed check
to the instructor before installing anything or creating the app folder.

**ENABLE_VIRTUALIZATION**: virtualization is off in the BIOS. This is the
most delicate step:
1. Explain: the laptop will restart into a settings screen (the BIOS), where
   they turn on one setting, then save and exit.
2. Open `docs/BIOS-GUIDE.md` and show them the section for their brand
   (`Get-CimInstance Win32_ComputerSystem | Select Manufacturer, Model`).
   Tell them to **take a photo of it with their phone**, because this chat
   will not be visible while they are in the BIOS.
3. Run `prepare-bios.ps1`. If it exits with code **20**, the drive is
   encrypted: ask them to open https://aka.ms/myrecoverykey **on their phone**,
   sign in, and confirm they can see a recovery key for this laptop. Only
   when they say yes, run it again with `-RecoveryKeyConfirmed`. If they
   cannot find a key, stop and get the instructor.
4. Give the resume instructions (below). The laptop restarts 60 seconds after
   the script succeeds.
5. Exit code **30/31**: it cannot restart into the BIOS automatically. Walk
   them through the manual route printed by the script and the BIOS guide.
   Exit code **21**: BitLocker could not be suspended. Do not continue; get the
   instructor.

**INSTALL_WSL**: run `install-wsl.ps1` (admin prompt, a few minutes). If it
prints `RESTART REQUIRED`, go to RESTART.

**RESTART**: ask them to save their work, then run `restart.ps1`. Tell them:
*"In one minute your laptop will restart. When it is back, open Claude, open
this same folder, and type **continue**."*

**SETUP_UBUNTU**: run `setup-ubuntu.ps1` (5-15 minutes, no prompts). If it
exits with code **40**, Ubuntu 24.04 already exists with another user. Explain
that setup will add the `appdev` user and make it the default, and that their
existing user and files are kept. Only if they agree, run it again with
`-ReplaceExistingUser`.

**INSTALL_TOOLS**: tell the attendee this takes 10-30 minutes and that the
laptop must stay plugged in, awake, and on Wi-Fi (no lid closing). Run
`install-tools.ps1` **in the background** (it can run longer than a normal
command is allowed to) and wait for it to finish; you can read its output
file to report progress. It installs one component at a time and prints a
line per component. If it prints `STOPPED`, run it once more (network
failures are common); if the same component fails again, show the attendee
the error lines and get the instructor.

The `firstdraft` component is First Draft's plugin package. On Windows
the kit links First Draft's two skills into Ubuntu rather than installing
the plugin: this step installs the package, and the handoff links its
skills, whose commands are `/create-full-stack-app` and `/maintain-app`.
On a laptop that is
already set up, this step is how First Draft updates: the check fails when
npm has a newer package, and installing it again updates it. On a laptop
set up by an earlier kit, it also removes that kit's separate First Draft
CLI package.

**CONFIGURE**: run `configure.ps1` (no questions). It sets git defaults,
creates an SSH key and trusts github.com. The app session uses the kit's
GitHub steps to set Git identity and check the key before publishing.

**HANDOFF**: the last step here.
1. Run `verify.ps1`. On `NOT READY`, use the troubleshooting table below and
   do not continue.
2. Only after exit code 0 and `RESULT: READY`, ask what they want to call
   the app they will build. If the report is missing, run status again.
   Suggest `firstdraft-workshop`; any name of lowercase letters, numbers and
   dashes works (turn "My Cool App" into `my-cool-app` and confirm it).
3. Run `handoff.ps1 -AppName "<name>"`. It creates `/home/appdev/<name>` in
   Ubuntu, installs the sign-in skill, links First Draft's two skills
   (`/create-full-stack-app` and `/maintain-app`) from the plugin's
   package, and installs the notes for the app sessions there. Exit code
   41 means the name is not valid.
4. Go to DONE.

**DONE**: everything on this side is finished. The rest of the workshop
happens in a **new Claude Desktop session running inside Ubuntu**, which the
attendee opens themselves. Walk them through it, one step at a time:
1. In the Code tab, start a **new session**.
2. Open the **environment picker** (where it says where Claude runs) and,
   under **WSL**, choose **Ubuntu-24.04**. (The first time takes a little
   longer while Claude sets itself up inside Ubuntu.)
3. With the **folder picker**, choose `/home/appdev/<name>` (their app
   folder), and click **Trust** when asked.
4. Type **/create-full-stack-app** followed by what they want to build for
   the First Draft workshop. Claude helps them sign in to First Draft if
   needed, then plans the app and opens the reviewed Project's Setup list.
   Set up each provider when it is needed. If the attendee explicitly wants
   the full sign-in walkthrough first, they can type **/workshop-signin**.

If "WSL" is missing from the environment picker or the session will not
start (for example "the device is managed"), get the instructor.

## Troubleshooting

| Symptom (in script output) | Meaning | What to do |
|---|---|---|
| `0x80370102` | Virtualization not running | Run `check-status.ps1`; it will point to BIOS or INSTALL_WSL |
| `0x8007019e`, `0x8000000d` | WSL feature not enabled yet | Run `install-wsl.ps1`, then restart |
| `0x80072efd`, `0x80072ee2`, timeouts during download | Network problem | Check Wi-Fi, turn off VPN, run the step again |
| Store / `0x80073cf9`, `0x803f8001` | Microsoft Store blocked | The scripts already retry with `--web-download`; if it still fails, get the instructor |
| `HTTPS download failed` in verify | Proxy or SSL inspection (often company laptops) | Get the instructor |
| `Permission was not granted`, and the attendee has no admin password | Not an administrator on this laptop | Get the instructor (usually a company-managed laptop) |
| `ASK:` in output | The script needs a decision from the attendee | Explain it and ask them; do not decide for them |
| A script times out | Slow network or a stuck download | Run `check-status.ps1` and continue from its NEXT STEP |

## Files

- `scripts/`: the setup scripts (`lib/common.ps1` holds shared settings:
  distro name, user name, minimum Windows build). `linux/tools.sh` lists the
  development tools and their versions.
- `skills/workshop-signin/`: the sign-in skill for the WSL session, copied to
  `~/.claude/skills` in Ubuntu by `handoff.ps1`. Not used by you.
- `scripts/linux/app-instructions.md`: notes for the app sessions in Ubuntu
  (native preview, deploys), added to `~/.claude/CLAUDE.md` there by
  `handoff.ps1`. Not used by you.
- `docs/BIOS-GUIDE.md`: how to turn on virtualization, by laptop brand.
- `logs/`: output of the admin steps and each `verify.ps1` run.
- `state/`: `status.json` from the last check, and a restart marker.
- `Setup WSL without Claude.cmd`: double-click fallback that runs the same steps.
- `scripts/mac/setup.sh`: the Mac setup (see below). It runs the same
  `scripts/linux/*.sh` phases, which use Homebrew on a Mac.
- `scripts/linux/firstdraft.sh`: runs the First Draft plugin's CLI from a
  plain shell, installed to `~/.workshop` by the handoff. Not used by you.

## On a Mac

Here the attendee's own macOS account is set up directly: no WSL, no extra
user. Homebrew installs the same development tools as on Windows, and the
rest of the workshop happens in a new **Local** Claude Desktop session in
`<projects folder>/<app name>`. The attendee chooses the projects folder
(`~/appdev` by default). Ignore the Windows sections above.

### Rules

1. **Always start by running `bash scripts/mac/setup.sh status`**, including
   when the attendee says "continue". Do the one step it prints as
   `NEXT STEP`, then run `status` again. Repeat until the next step is
   `DONE`.
2. **Use the script; do not improvise.** Do not run your own `brew`, `sudo`,
   `xcode-select`, `chsh` or installer commands, and do not edit their
   shell startup files. If a step fails and the troubleshooting table below
   does not cover it, stop and get the instructor. Show them the error text.
3. **If the same NEXT STEP comes back after you already did it once, stop**
   and get the instructor. Do not loop.
4. **Never** uninstall anything, or delete or reset data.
5. **Passwords:** never ask for, type, or repeat the attendee's Mac
   password. Homebrew's installer asks for it in a Terminal window, and the
   attendee types it there themselves.
6. Speak simply: one step at a time, no jargon, and say what they will see
   before they see it.

Run every step from this folder, with a **10-minute timeout** (600000 ms):

```
bash scripts/mac/setup.sh <step>
```

| Step | What it does | Mac password? |
|---|---|---|
| `status` | Read-only. Prints every check and the `NEXT STEP` | No |
| `install-homebrew` | Opens a Terminal window with Homebrew's installer, which also installs Apple's Command Line Tools if they are missing, and waits for it (up to 30 min; run in the background) | Yes, typed into Terminal |
| `install-tools` | Installs the development tools with Homebrew and mise, and the First Draft plugin with Claude's own plugin commands (10-30 min; run in the background) | No |
| `configure` | Sets git defaults, creates an SSH key, trusts github.com | No |
| `verify` | Final check, prints `RESULT: READY` / `NOT READY` | No |
| `folder <path>` | Records the folder for workshop projects and creates it; warns about a cloud-synced folder (exit 42) | No |
| `handoff <name>` | Creates `<projects folder>/<name>`, installs the sign-in skill and the app-session notes | No |

### What to do for each NEXT STEP

If a check did not finish, run `status` once more. If it stops again,
show the failed check to the instructor before continuing.

**STOP_LOW_DISK**: the Mac needs 10 GB free. Help them free space: they
empty the Trash themselves, and System Settings > General > Storage shows
what is large. Do not delete files yourself.

**STOP_NOT_ADMIN**: their Mac account is not an administrator, which
Homebrew's installer needs. Get the instructor.

**INSTALL_HOMEBREW**: before running it, tell the attendee: *"A Terminal
window will open with Homebrew's installer. Homebrew installs developer
tools on Macs. When it asks for your password, type your Mac login password
and press Return. Nothing appears while you type, not even dots, which is
normal: type it anyway. If it says Sorry, try again, type it again. When it
says Press RETURN, press Return. If your Mac does not have Apple's Command
Line Tools yet, it downloads them too, which can take 5 to 15 minutes.
Leave the window open until it says you can close it."* Then run
`install-homebrew` **in the background** and wait for it. If it prints the
installer's last lines with an error, use the troubleshooting table. If the
attendee closed the window before it finished, stop the background command
and run `status` again.

**INSTALL_TOOLS**: tell the attendee this takes 10-30 minutes and that the
Mac must stay plugged in, awake, and on Wi-Fi (no lid closing). Run
`install-tools` **in the background** and wait for it; it prints a line per
component. macOS may show a "Background Items Added" notice for PostgreSQL,
which is expected. If it prints `STOPPED`, run it once more (network
failures are common); if the same component fails again, show the attendee
the error lines and get the instructor.

The `firstdraft` component installs the First Draft plugin from First
Draft's catalog with Claude's own plugin commands and turns on its
automatic updates, so the plugin updates itself; its command is
`/firstdraft:create-full-stack-app`. On a Mac set up by an earlier kit, it
first removes that kit's two First Draft npm packages, which the plugin
replaces, and the handoff removes that kit's link to their skill.

**CONFIGURE**: run `configure` (no questions). It sets git defaults, creates
an SSH key if they do not have one (an existing key is kept) and trusts
github.com. The app session uses the kit's GitHub steps to set Git identity
for workshop projects and check the key before publishing.

**HANDOFF**:
1. Run `verify`. On `NOT READY`, use the troubleshooting table and do not
   continue.
2. Only after exit code 0 and `RESULT: READY`, ask where they want to
   keep their workshop projects, suggesting `~/appdev` (an `appdev` folder
   in their home folder). Include this warning in the question: *"Don't choose a folder
   inside Dropbox, iCloud (including Desktop and Documents, if iCloud syncs
   them), Google Drive or OneDrive. Syncing corrupts git repositories and
   fights with the many files an app writes, and GitHub is your backup
   anyway."* Then run `folder "<path>"`. If it prints `WARN:` (exit 42), the
   folder looks synced: repeat the warning once, and only if they still
   want it, run the command it prints, with `--synced-ok`.
3. Ask what they want to call the app they will build. Suggest
   `firstdraft-workshop`; any name of lowercase letters, numbers and dashes
   works (turn "My Cool App" into `my-cool-app` and confirm it).
4. Run `handoff <name>`. It creates `<name>` in the projects folder,
   installs the sign-in skill, and writes the notes for the app sessions to
   `CLAUDE.md` in the projects folder, which only sessions in folders under
   it read. Exit code 41 means the name is not valid.
5. Go to DONE.

**DONE**: everything here is finished. Give the attendee all of these steps
at once, because the first one closes this chat:
1. Quit Claude Desktop completely (the **Claude** menu > **Quit Claude**, or
   Cmd-Q) and open it again, so its sessions find the new tools.
2. In the Code tab, start a **new session** and choose **Local** in the
   environment picker.
3. With the **folder picker**, choose the projects folder they chose, then
   `<name>` (the path `handoff` printed), and click **Trust** when asked.
4. Type **/firstdraft:create-full-stack-app** followed by what they want to
   build for the First Draft workshop. Claude helps them sign in to First
   Draft if needed, then plans the app and opens the reviewed Project's
   Setup list. Set up each provider when it is needed. If the attendee
   explicitly wants the full sign-in walkthrough first, they can type
   **/workshop-signin**.

### Troubleshooting on a Mac

| Symptom | Meaning | What to do |
|---|---|---|
| `Need sudo access`, `not in the sudoers file` or `Insufficient permissions` in Homebrew's output | Not an administrator | Get the instructor |
| `Failed during: git fetch`, `curl: (6)`, `Could not download`, timeouts | Network problem | Check Wi-Fi, turn off VPN, run the step again |
| `[FAIL] xcode-clt: installed but clang does not run` | Xcode is installed but its license was never accepted | Get the instructor |
| `[FAIL] postgres: server is version ...` | Another PostgreSQL (Postgres.app, or another Homebrew version) is already running on this Mac | Get the instructor |
| `[FAIL] Login shell is ...` | The account uses a shell other than zsh | Get the instructor |
| macOS asks whether Claude may access the Downloads or Documents folder | The kit is in that folder | The attendee clicks **Allow** |
| `HTTPS download failed` in verify | Proxy or SSL inspection (often company laptops) | Get the instructor |
