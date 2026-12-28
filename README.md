# First Draft workshop

**Want a link to try your app from Claude Code on the web?** [Start in Claude Code on the web](claude-cloud/README.md).

**Want to try your web app in a browser with Codex?** [Start in Codex Cloud](codex-cloud/README.md).
You can try the app privately before deciding where to deploy it.

The laptop walkthrough below uses Claude Desktop's **Code** tab. You type a request, and Claude does the work.

**Can't install programs on this laptop, or prefer not to let Claude work on your own computer?** Follow the
[Codespace guide](https://github.com/firstdraft/drawing-board#readme) instead. Everything there runs in your
browser.

Plan on:

- **Setting up your laptop:** 20 to 60 minutes. It takes longer if your laptop needs to restart.
- **Setting up the services your app needs:** allow about 20 minutes during the workshop.
- **Building, launching and previewing your app:** about 45 minutes, or longer for a bigger idea.

## Part 1: Set up your laptop

1. Download this repo as a Zip folder.

   ![On this repo's page, click the green Code button, then Download ZIP.](images/download-zip.png)
2. Unzip the file you downloaded.

   **Windows users:** right-click the zip file and choose "Extract All...". Extract it to your Documents folder or
   someplace you can easily find.

   **Mac users:** double-click the zip file. It unzips into a folder next to it.
3. [Open Claude Desktop](https://claude.com/download), go to the Code tab, and open the extracted "workshop-kit" folder.

   ![At the top left of Claude Desktop, click the Code tab, the button marked with angle brackets.](images/open-code-tab.png)

   ![Below the message box, click No folder, then Open folder.](images/open-folder-menu.png)

   The folder picker below is from a Mac. **Windows users:** yours looks similar. Find the folder you extracted in
   step 2, select `workshop-kit` inside it, and click **Select Folder**.

   ![In the folder you extracted, select workshop-kit, then click Open.](images/choose-workshop-kit.png)
4. Start the setup. Type:
   ```text
   Set up my laptop for the workshop
   ```
   Claude installs the programs you need.

   **Windows users:** Claude first turns on WSL (Windows Subsystem for Linux) and installs Ubuntu, a Linux system
   that runs inside Windows, where your apps and their tools will live. Click **Yes** when Windows asks for
   permission. If Claude asks you to restart, do so, then reopen the same folder in Claude Desktop and type
   `continue`.

   **Mac users:** Claude opens a Terminal window to install Homebrew. When it asks for your password, type your Mac
   login password there and press Return. **Nothing appears while you type: no dots, no stars, and the cursor
   doesn't move. That's normal; type it anyway.** If it says "Sorry, try again", type it again. Press Return when it
   says "Press RETURN". Claude never asks for your password.
5. When prompted, choose a name for your project. Claude creates your project's folder with that name.

   **Windows users:** the folder is inside Linux (`home` &rarr; `appdev`), because apps there run much faster than
   on the Windows drive.

   **Mac users:** Claude first asks where to keep your projects: `appdev` in your home folder, or another folder you
   choose. Never choose Dropbox, iCloud Drive (including Desktop and Documents, if iCloud syncs them), Google Drive
   or another synced folder: syncing damages your app's files, and GitHub is your backup.

## Part 2: Open your project

6. Open a new session in Claude Desktop, in your project's folder.

   **Windows users:** choose `WSL` &rarr; `Ubuntu-24.04` instead of `Local`. Then click "Select folder..." and pick
   the folder with the name of your project (`home` &rarr; `appdev` &rarr; `YOUR_PROJECT`).

   ![Below the message box, click Local, then WSL, then Ubuntu-24.04.](images/windows-choose-wsl.png)

   ![Click Select folder..., go to Linux, Ubuntu-24.04, home, appdev, select your project's folder, then click Select Folder.](images/windows-project-folder.png)

   **Mac users:** first quit Claude Desktop (Cmd-Q) and open it again. Then keep `Local`, and open the projects
   folder from step 5 (`appdev` in your home folder, unless you picked another), then `YOUR_PROJECT`.

   ![After reopening Claude Desktop, click the folder button below the message box, then Open folder.](images/mac-change-folder.png)

   ![Click your home folder in the sidebar, then the projects folder you chose in step 5, here appdev.](images/mac-home-folder.png)

   ![Inside appdev, select your project's folder, here firstdraft-workshop, then click Open.](images/mac-project-folder.png)
7. Click **Trust** if Claude asks. Keep the session open for Part 3.

   If you want the full sign-in walkthrough ahead of time, type `/workshop-signin`. Afterward, open a new session
   in the same app folder before starting Part 3.

## Part 3: Build your app

Build your own idea. No idea yet? Step 9 has a family social network you can build instead.

8. Bring what you have. Copy any materials for your idea into your project folder: wireframes, Figma or Claude
   Design exports, photos of hand-drawn sketches, or sample data as CSV files. Use sample or anonymized data, not
   real people's information.
   - **Already built a version in Lovable?** On its GitHub repository, choose **Code** &rarr; **Download ZIP**, and
     unzip it into a folder named `lovable` inside your project folder. Don't `git clone` it into your project
     folder: Claude saves your new app with Git there, and could push it to your Lovable repository.
   - **Designed it in Claude Design?** Choose **Export** &rarr; **Hand off to Claude Code** there, and keep what it
     gives you for step 9.

   **Windows users:** File Explorer shows your project folder under **Linux** &rarr; `Ubuntu-24.04` &rarr; `home`
   &rarr; `appdev` &rarr; `YOUR_PROJECT`.

   **Mac users:** your project folder is in the projects folder from step 5.

   When Claude builds your app, it moves these materials into `.firstdraft/design` inside the project folder.
9. In your project's session, describe your workshop idea after First Draft's command. **Windows users:** the command is
   `/create-full-stack-app`:
   ```text
   /create-full-stack-app For the First Draft workshop, help my book club vote on its next book and meeting dates. Read the materials in this folder first.
   ```
   **Mac users:** the command is `/firstdraft:create-full-stack-app`:
   ```text
   /firstdraft:create-full-stack-app For the First Draft workshop, help my book club vote on its next book and meeting dates. Read the materials in this folder first.
   ```
   Leave out the last sentence if you didn't bring any materials, and paste a Claude Design handoff after your
   idea. No idea yet? Type your command, then this:
   ```text
   For the First Draft workshop, help me build a social network for just my family. It should work and look like Instagram so that it's familiar.
   ```
10. Sign in with GitHub and approve the code from your agent if First Draft asks.
    Claude looks up how similar apps work and asks a few questions, one at a time. Answer in your own words
    or say "you pick". You can also say "make the rest of the decisions for me".
11. A few minutes in, Claude tells you what First Draft will and won't build. If it can build only part of your
    idea, that's expected: continue with what it builds, or switch to the family social network from step 9. Then
    Claude shows you the reviewed Plan and opens its **Setup** tab. Go through the list with Claude and set up
    each service when your app needs it. Choose free or Hobby plans. Enter credentials in the provider's private
    fields or in your app's private environment. When the Plan looks right, tell Claude to build it.
12. Start the web app:
    ```text
    Start the web app.
    ```
    Open `http://localhost:3000` in your browser. If your app has sign-in, use the demo login Claude shows you.
    Try each thing your app lets people do.
### Publish to GitHub

13. Ask your agent to prepare GitHub and publish the app:
    ```text
    Commit the app and push it to a new private repository on my GitHub account. Give me the link.
    ```
    The agent uses the kit's GitHub steps to check your login and Git identity before its first commit and your
    SSH key before publishing. If GitHub asks you to approve a code in your browser, sign in with the account
    that should own the repository. Your first push starts the build for the iPhone and any other native client
    you chose.

### Deploy and preview

14. Put your app on the internet:
    ```text
    Walk me through First deploy in DEPLOY.md. Help me put this app on Render Free with a Neon Free database.
    ```
    Create the Neon project and choose a Render Hobby workspace. Authorize the private repository. Just before
    creating the Blueprint in Render's dashboard, ask your agent to check the latest commit on `main` as
    **First deploy** describes. If any checks are missing, running or failing, wait and ask for help.
    Once the checks pass, create the Blueprint. Enter the Neon connection as `DATABASE_URL` and any other
    settings your app needs in the Blueprint's private fields. Once it deploys, open the app and try one task.
15. Try your app on a phone, in your browser:
    ```text
    Help me preview the iPhone app in Revyl using IOS_PREVIEW.md.
    ```
    The link opens a phone in your browser. If Revyl asks you to sign in, use the account you set up for preview.
    Stop the preview after trying it. If you chose Android as well, preview it separately.
16. Make it yours. Ask for one change at a time, then try it on your laptop. Some ideas, with the examples swapped
    for your own:
    ```text
    Style it similar to Airbnb.
    ```
    ```text
    Limit how many posts each person can create to 50.
    ```
    ```text
    Only allow sign-ups from @MYCOMPANY.com email addresses.
    ```
    When you like a change, say `Commit and push.` Render updates the live app a minute or two later.

## Part 4: Try another idea

17. Ask Claude for a new project folder:
    ```text
    Make a new project folder called ANOTHER_IDEA next to this one.
    ```
    Then repeat steps 8 to 16 with that folder, starting with a new session. Your sign-ins carry over, so you can go
    straight to building.

## If something goes wrong

- **The page stopped loading:** type `Restart the web app.`
- **Claude seems stuck:** press `Esc`, then type `continue`.
- **Building seems stuck for more than five minutes:** type `Cancel the stuck compile and try again.`
- **Claude asks you to approve something:** it checks before risky steps, such as deploying. Approve it if it is
  what you asked for.
- **The same step fails twice:** raise your hand, and leave the error on screen for the instructor.

## After the workshop

- To come back to a project, open a session and choose its folder.
  - **Windows users:** choose `WSL` &rarr; `Ubuntu-24.04`.
  - **Mac users:** keep `Local`.
- First Draft updates differently on each kind of laptop.
  - **Set up this laptop with an earlier download of this kit, or not sure? (Windows or Mac)** Download this repo's
    zip again and do Part 1 once with its `workshop-kit` folder. It replaces an earlier First Draft setup, and on a
    laptop that has the current one it changes nothing.
  - **Windows users:** run the kit again: open the `workshop-kit` folder of a current download in Claude Desktop
    with `Local`, as in step 3, and type `continue`. On Windows the kit links First Draft's two skills
    (`/create-full-stack-app` and `/maintain-app`) into Ubuntu rather than installing the plugin, so running the kit
    again is how they update.
  - **Mac users:** nothing more to do. The kit installed First Draft as a Claude plugin and turned on its automatic
    updates.
- Render's free plan sleeps when nobody visits, so the first visit afterwards takes about a minute.
- To remove an app from the internet, ask Claude: `Delete this app's Render service and its Neon project.`
