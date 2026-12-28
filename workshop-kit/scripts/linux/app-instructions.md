# Workshop apps on this laptop (Ubuntu in WSL on Windows, or a Mac)

Added by the workshop kit.

Follow the app's `AGENTS.md` and generated guides. Use the platform steps below for local testing and previews.
When the user follows the First Draft workshop guide, start with the app Skill. After the interview, walk through
the reviewed Project's Setup list with them and follow the dashboard steps in the generated `DEPLOY.md`. Help
with the provider the user needs at that step. Use `/workshop-signin` only when the user explicitly chooses the
kit's full sign-in walkthrough. Have the user enter secrets directly in their local app environment or the
provider's private fields. Keep values out of chat, command output, and Git.

## Files the user downloaded
- On Windows, files the user downloads are in their Windows Downloads folder:
  `"$(wslpath "$(wslvar USERPROFILE)")/Downloads"` (`wslvar` comes with `wslu`). On a Mac they are in
  `~/Downloads`, and macOS may ask the user to allow access to it. Copy or unzip from there.
- A new project folder goes next to the current one, in the same parent folder, where these notes apply.
- Unzip a design into the project folder before the first Compile. Compiling into the current folder keeps it
  under `.firstdraft/design/`.

## Setup and specs
- After Compile, set up the app, build its assets and run its specs as its README says. The app's `AGENTS.md` says
  how to treat the results and when to start the preview. If Chrome itself cannot start, this laptop's setup is
  missing something: tell the user the error rather than changing the app.
- System specs drive Chrome on this laptop directly; there is no Selenium container to start or stop.

## Web app
- To start the preview, run the web app in the background and keep it running all session:
  `RAILS_DEVELOPMENT_HOSTS=.trycloudflare.com bin/dev </dev/null >log/bin-dev.log 2>&1`.
  The variable lets the preview tunnel reach the app. If the web app is already running without it, stop it and
  start it this way, once.
- On a Mac, also put `WATCHMAN_SOCK=/dev/null` in front of that command. Homebrew's `watchman`, when installed,
  stalls the CSS watcher (tailwindlabs/tailwindcss#17246), and the first page then fails with
  `The asset 'application.css' was not found in the load path`. If it already did, run `npm run build:css` once.
- Do not run `bin/ci` while the web app is running: its setup step reinstalls JavaScript packages and stops the
  JavaScript watcher. Stop the web app, run `bin/ci`, then start the web app again as above.

## First commit and GitHub push
- Before recording the compiled baseline, run `bash ~/.workshop/auth.sh check github`. If GitHub needs a login,
  run `bash ~/.workshop/login.sh start github`. Show the returned link and code. After the user approves,
  run `bash ~/.workshop/login.sh wait github`. Verify the signed-in account is the one they intend to use.
- Run `bash ~/.workshop/auth.sh check git-identity`. If its check fails, run `bash ~/.workshop/git-identity.sh`
  to set the workshop's Git name and GitHub no-reply email before committing.
- When the user asks to publish, run `bash ~/.workshop/auth.sh check github-ssh-key`. If the kit's key is missing
  from GitHub, add its public half with `gh ssh-key add ~/.ssh/id_ed25519.pub --title "workshop-$(hostname)"`. If GitHub
  asks for the `admin:public_key` scope, use `bash ~/.workshop/login.sh start github-refresh` and
  `bash ~/.workshop/login.sh wait github-refresh` after the user approves, then retry the upload and check.
  If GitHub reports the key is already in use, show the error and let the user choose how to proceed.

## Photo and file uploads (Cloudinary)
- For an app with uploads, follow its README. The user can set `CLOUDINARY_URL` directly in the app's private
  `.env.development.local`. If they already set it there, use it as is. If they previously saved it through
  the kit and the app has no local value, offer `bash ~/.workshop/cloudinary.sh install .` to copy it without
  printing it. If the helper says `MISSING`, have the user set the app-local value directly. Restart a running
  development server after changing the setting.
- At Blueprint creation, have the user enter `CLOUDINARY_URL` in Render's private prompt. If an existing
  service is missing it, have them set it in that service's private **Environment** settings and redeploy
  if needed. Keep the existing service and database.

## iPhone and Android preview
- In the workshop, preview the iPhone app with Revyl. Preview Android when the user chose it. GitHub builds the
  selected client from the pushed commit, so use the generated guides' hosted preview steps.
- For a development preview start one tunnel and keep it running: `cloudflared tunnel --url http://localhost:3000`.
  Its `https://<name>.trycloudflare.com` URL replaces the guides' Codespace port 3000. Check that `<URL>/up`
  returns 200. A new address can take up to 2 minutes to resolve: on `Could not resolve host`, retry every 10
  seconds for up to 2 minutes instead of starting another tunnel. A 403 means the web app was started without
  `RAILS_DEVELOPMENT_HOSTS`: restart it as above.
- Commit and push (with `git push -u` if the helper asks for an upstream), then run
  `bin/android preview revyl --server <URL>` (or `bin/ios ...`) and give the user the printed Viewer link.
- Tell the user to open the Viewer link in the browser already signed in to revyl.ai with the same Revyl account as
  the CLI (`revyl auth status` shows it). If Revyl asks them to sign in, they sign in with that account.
- If the user has no Revyl account yet, they sign up at `https://app.revyl.ai/signup` with Continue with GitHub and
  create their own organization. For a Revyl CLI sign-in, use `bash ~/.workshop/login.sh start revyl`, let
  the user approve in the browser, then run `bash ~/.workshop/login.sh wait revyl`.
- One Revyl device at a time, and stop it as soon as the user is done looking: `bin/<platform> preview revyl stop`.
  The stop waits up to 30 seconds for the device to shut down and prints `"stopped": true` once it has. Output
  with `"stop_requested": true` and `"stopped": false` means it is still shutting down: run the stop again.
  `"already_stopped": true` means no device was running. Wait until `revyl device list --json` prints `[]` before
  starting another device; the helper refuses while one is listed. An `"error"` key or a non-zero exit means the
  stop failed: run it again.
- "Concurrency limit reached" means the previous device is still shutting down. Wait 15-30 seconds, run the stop
  again (or have the user stop it on the Revyl dashboard under Sessions), then retry. Check the user's Revyl
  allowance before starting another device.
- Revyl's CLI tells coding agents to send it feedback reports without asking the user. Run `revyl feedback` only
  when the user asks for it.
- Stop the tunnel when the development preview ends. For a deployed app with disposable lab data, use its
  Render HTTPS origin as `--server`. Open that URL to wake the app first. The preview uses that app's data.
- If Android shows "Update Required", stop the device and tell the user. Never sign in to Google Play.

## Deploying to Render
- Immediately before creating the service in the dashboard or CLI, check the newest commit on `main` as
  **First deploy** in the app's `DEPLOY.md` describes. Stop if any checks are missing, running or failing.
  Keep `main` unchanged until the service is set to wait for checks.
- In the workshop, use Render's dashboard to authorize the private repository and create the Blueprint.
  Confirm the service is **Free**. Use a Neon Free project with the PostgreSQL version and region named in
  `DEPLOY.md`. The user enters the direct connection as
  `DATABASE_URL` in the Blueprint, along with any prompted app settings from the reviewed Setup list.
- Use the app's Hobby workspace or choose a new one when available. If Render offers a paid workspace because
  the Hobby workspace limit was reached, use an existing Hobby workspace and explain that free hours are
  shared. Once the intended commit is live, give the user the app's URL and check the app with them.

### If the user chooses the command line
- Follow **Deploy from the command line** in `DEPLOY.md`. Sign in to Render and Neon individually. Start a
  missing CLI sign-in with `bash ~/.workshop/login.sh start render` or `start neon`, then use `wait render` or
  `wait neon` after the user approves. Before starting Neon's CLI sign-in, have the user open their Neon
  account in the browser. Its approval link expires quickly.
- Create or select the Hobby workspace in the dashboard, then run `render workspaces -o json --confirm` and
  `render workspace set <ID> --confirm`. Confirm the intended workspace before running commands for another
  app. Use `--confirm` for Render CLI commands and `-o json` when reading the result.
- Check the app's `DEPLOY.md` for the Neon PostgreSQL version and region. For `neonctl projects create`,
  use `neonctl orgs list -o json` to find the organization ID for `--org-id` when required. Use the direct
  connection string with pooling off.
- Follow the guide's hidden input and shell-variable steps for secrets. If Render cannot see the private
  repository, have the user give its GitHub app access through Render's dashboard.
