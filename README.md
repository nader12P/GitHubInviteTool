# 📌 InstaInvite

Hello InstaBug reviewers 👋  

This repository contains **InstaInvite**, a GitHub automation tool built in **Elixir** that implements all the requested features from the task description.  

---

## ✨ Features

- 🟣 Written in **Elixir**
- 🤖 Parses **unstructured issue text** using the free model **Gemini 2.5 Flash**
- 🧩 Uses **Instructor** for structured LLM output with a defined access request schema
- 🔀 Creates a **pull request** for each invite to be sent
- 📦 Built as a **standalone binary** (no Erlang runtime required)
- ⬆️ Binaries are **manually published** under the repository’s Releases
- ⚡ GitHub Action:
  - Triggered on `issue:opened`
  - Handles **only the triggering issue**
  - Downloads the binary from releases
- 👤 Supports inviting users by **username only**
- 🌐 All GitHub operations are performed via the **GitHub API**
- 👥 Supports **organization team assignments**, with the ability to add users to multiple teams
- 🔑 Uses a dedicated GitHub account with its own **PAT** for sending invites
- ✅ Reviewers were successfully invited to the org using this tool

---

## ⚠️ Important Notes

- I was unable to invite the dummy users from the task description, since I couldn’t create dummy accounts.  
  Instead, I invited two users from inactive accounts, hope you don't mind.  
- The tool is **not tested for failure cases**.  
  No automatic cleanup was implemented due to time constraints.  
  ➝ Please make sure to provide **real GitHub usernames** when testing to avoid unexpected behavior.

---

## 🔄 Workflow Overview

Here’s how the automation works:

1. 📝 **Open an issue**  
   - A GitHub Action is triggered automatically.  
   - The issue body is parsed for invite details.  

2. 🌱 **Branch Creation**  
   - A new branch is created.  
   - A **user info file** is generated in the branch.  

3. 🔀 **Pull Request Creation**  
   - A PR is opened with the branch containing the invite details.  

4. ✅ **Merge the PR**  
   - A second GitHub Action is triggered on merge.  
   - The action uses the **user info file** to send the GitHub invite.
---

## 🔧 In Case of Failure

If something goes wrong or the invite details are **not what you expected**:

1. Review the **Create Invite PR** run related to your invite.  
2. In the run logs, check the **"Parsing Issue Body"** step to confirm the extracted user data.  
3. If the data is incorrect, simply **delete the branch** (it should be named after the username in the invite).  
4. Open a **new issue** with the corrected details to restart the process.

If the invite is **not sent after merging the PR**:

1. Review the logs of the **"Invite User to Org"** workflow run for any errors.  
2. If an error occurred, delete:  
   - The file created in the `invites` directory for that user.  
   - The branch named after the username from the issue.  
3. Open a **new issue** to retry the invite.  
---
