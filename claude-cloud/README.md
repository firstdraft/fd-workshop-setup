# Try your app with Claude Code on the web

Plan a web app with Claude and try it in your browser. Claude runs the app in its cloud session and gives you a
`firstdraft.build` link. You need [access to Claude Code cloud sessions](https://code.claude.com/docs/en/claude-code-on-the-web)
and a First Draft account with the live preview trial enabled to publish a preview.

## Start a project

1. Use the prefilled GitHub link if First Draft gave you one. Check your account, app name and **Private**, then
   click **Create repository**. You can also [create a private GitHub repository](https://github.com/new)
   and add a README. This is where you'll keep your code.
2. Open [Claude Code on the web](https://claude.ai/code). Connect GitHub if asked, give Claude access to the new private
   repository, and select that repository in your cloud session. If the repository is missing, choose
   **Repositories → Refresh list** and look again.
3. With the First Draft starter, tell Claude what you want to build. For example, “Help our school newspaper keep
   track of incoming story tips.” If you started with just a README, paste the message below and replace the last sentence.

   ```text
   Help me build and try a web app with First Draft in the private GitHub repository I selected.
   Ask me the first product question while setup runs.
   Follow https://raw.githubusercontent.com/firstdraft/fd-workshop-setup/main/claude-cloud/START.md through my first working preview.
   My school newspaper keeps losing story ideas in email.
   ```

Keep talking with Claude while it prepares the tools. If the cloud environment blocks a request, allow the named host
in [the environment's Limited network settings](https://code.claude.com/docs/en/cloud-environments#allow-specific-domains).
Keep **Allow package managers** enabled for setup. First Draft uses `firstdraft.com` for sign-in and review, and
`tunnel.firstdraft.build` for the preview connection.

When Claude gives you the First Draft sign-in link, check the code and approve it in your browser. Tell Claude when
you're done. Use fictional records in this app and keep passwords and keys out of chat.

## Review and try the app

Open Claude's First Draft review link. Check the Screens, sample data, and work that Claude will do after the build.
Tell Claude what to change. When you're ready, use the exact review Claude shows you to approve building it.

When the app is ready, Claude will give you an **Open preview** link in chat. Open it in your browser. Try a task
you described to Claude. If it involves saving a form, leave a required field blank, then fix it, save, and reload.
Tell Claude what you noticed.

Anyone with the link can visit while the app and cloud session are running. Visitors need no First Draft account or
trial enrollment. The app's own access rules still apply. Use only sample data, since people with the link can see
or change what the app lets them access. The link has no preset expiry. When the session sleeps or the app stops,
return to the same chat and ask Claude to bring the preview back. If the original files and sign-in are available,
the same link can work again.

To retire the link, tell Claude **Stop the preview** and wait for confirmation. Starting a preview after a confirmed
Stop gives you a new link.

## Save and return to your project

Ask Claude to show you what it will save. When you're ready, ask it to commit and push your app and its continuation
files to your private repository. Verify the branch and commit on GitHub. A fresh cloud session can recover the code
and project instructions that you pushed. The live link, local edits, and records you typed into the preview depend on
the original workspace. Your app can recreate its checked-in sample data.

For a new chat, select your app repository in [Claude Code on the web](https://claude.ai/code). Paste this message,
replacing `YOUR-SAVED-BRANCH` with the branch name Claude verified on GitHub.

```text
Help me reopen the First Draft app in the repository I selected. My saved GitHub branch is YOUR-SAVED-BRANCH.
Follow “Return to an existing app” at https://raw.githubusercontent.com/firstdraft/fd-workshop-setup/main/claude-cloud/START.md.
Help me try the app again.
```
