# Try your app in Codex Cloud

Codex runs your web app in the cloud. If your First Draft account has preview publishing
enabled, Codex can give you a `firstdraft.build` link to open in your own browser.
Codex Cloud Desktop also gives you a private way to try the app.

## Start a project

1. Use the prefilled GitHub link if First Draft gave you one. Check your account, app name and
   **Private**, then click **Create repository**. You can also [create a private repository
   on GitHub](https://github.com/new) and add a README. This is where you'll keep the code.
2. Open [ChatGPT](https://chatgpt.com/) on your computer. Start a new chat in
   **Cloud → Default environment**. If asked, connect GitHub and give Codex access to the
   repository you just created.
3. With the First Draft starter, tell Codex what you want to improve. If the chat opened without
   your repository selected, include its GitHub URL. For example, “Open GITHUB-URL and follow
   its AGENTS.md. Help our school newspaper keep track of incoming story tips.”
   Replace GITHUB-URL with the address of your repository.
   If you started with just a README, paste this message, replacing the repository name and last sentence.

   ```text
   Help me build a web app with First Draft in my new private GitHub repository OWNER/REPO.
   Clone https://github.com/firstdraft/fd-workshop-setup into a separate folder under /workspace.
   Read codex-cloud/START.md there and follow it through the first working browser preview.
   My school newspaper keeps losing story ideas in email.
   ```

Codex will ask how you work today. When it gives you a First Draft sign-in link,
check the code and approve the request in your own browser. Tell Codex when you're done.
Use fictional records. Keep passwords and keys out of chat.

## Try the app yourself

Review the Screens, data and remaining work in First Draft. Tell Codex what to change.
When you're happy with the reviewed plan, approve that build. Open the **Open preview** link
Codex gives you. Anyone you send the link to can use the running app and its sample data,
subject to the app's access rules. You can open it in a second browser to try another user.

Try leaving a required field blank. Did the app explain what to fix and keep your other
answers? Fix the field, save and reload. Does the record look the way you expect?
Tell Codex what you noticed. The preview stays available while the cloud computer serves it.
If the app goes offline, ask Codex to bring it back in the same chat. The same link can work
again if that workspace and its sign-in survive. To retire the link, ask Codex to stop the preview.

If Codex offers a private preview in Cloud Desktop, choose **Summary → Desktop → Take over**.
Click Chrome in the dock and select the app tab. If it opens blank, use the local address Codex
gave you inside that window. Select **Return control** when you're done. The separate embedded
Web preview can lose typed answers on an invalid form.

## Keep your work

Ask Codex to show what it will save, then have it commit and push your app to your private
repository when you're ready. Verify the files and branch on GitHub. A new cloud computer
will have the code you pushed. Unpushed edits and records you typed into the preview stay
on the old computer. Your app's sample data task can recreate the examples.

If you need a new chat, choose **Cloud → Default environment**. Replace the repository
and branch names in this message.

```text
Help me reopen my existing First Draft app from OWNER/REPO on branch BRANCH.
Clone https://github.com/firstdraft/fd-workshop-setup in a separate folder under /workspace.
Follow “Return to an existing app” in codex-cloud/START.md. Help me preview my saved app.
```
