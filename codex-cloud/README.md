# Try your app in Codex Cloud

You can plan a web app and try it in a private browser without installing developer tools
on your laptop. Codex runs the app on a computer in the cloud. **You can use that computer
yourself.** This gives you a place to try changes before you deploy. It can go to sleep,
and other people cannot open it with a link.

## Start a project

1. [Create a private repository on GitHub](https://github.com/new) for your app. Give it a
   name, select **Private** and add a README. This is where you'll keep the code.
2. Open [ChatGPT](https://chatgpt.com/) on your computer. Start a new chat in
   **Cloud → Default environment**. You need access to Codex Cloud, its Desktop and your
   new GitHub repository. If asked, connect GitHub and select that repository.
3. Paste this message, replacing the repository name and the last sentence.

   ```text
   Help me build a web app with First Draft in my new private GitHub repository OWNER/REPO.
   Clone https://github.com/firstdraft/fd-workshop-setup into a separate folder under /workspace.
   Read codex-cloud/START.md there and follow it through the first working preview in Cloud Desktop.
   My school newspaper keeps losing story ideas in email.
   ```

Codex will ask how you work today. When it gives you a First Draft sign-in link,
check the code and approve the request in your own browser. Tell Codex when you're done.
Use fictional records. Keep passwords and keys out of chat.

## Try the app yourself

Review the Screens, data and remaining work in First Draft. Tell Codex what to change.
When you're happy with the plan, ask it to build the app. After Codex opens your working
app in Chrome, open **Summary → Desktop → Take over** in the chat. If Desktop is already
open, just select **Take over**. If you see only the wallpaper, click the browser icon
at the bottom and select the tab with your app's name. If Chrome opens with a blank
tab, enter `127.0.0.1:3000` in the address bar **inside Cloud Desktop**.
**Enter full view** gives you more room.

Try leaving a required field blank. Did the app explain what to fix and keep your other
answers? Fix the field, save and reload. Does the record look the way you expect?
Select **Return control** and tell Codex what you noticed.

Use **Desktop** for this walkthrough. The separate **Web preview** can lose your typed
answers when a form has errors.

## Keep your work

Ask Codex to show what it will save, then have it commit and push your app to your private
repository when you're ready. Verify the files and branch on GitHub. A new cloud computer
will have the code you pushed. Unpushed edits and records you typed into the preview stay
on the old computer. Your app's sample data task can recreate the examples.

If the app goes away, return to the same chat and ask Codex to reopen it in Desktop.
If you need a new chat, choose **Cloud → Default environment**. Replace the repository
and branch names in this message.

```text
Help me reopen my existing First Draft app from OWNER/REPO on branch BRANCH.
Clone https://github.com/firstdraft/fd-workshop-setup in a separate folder under /workspace.
Follow “Return to an existing app” in codex-cloud/START.md. Open my app in Cloud Desktop.
```
