\# Flagsmith Flag Cleanup



Finds stale Flagsmith feature flags, asks a person to approve each one, removes the flag's code through a pull request, and archives the flag only after the code is gone.



Built on the Flagsmith CLI and GitHub CLI, with an Agent Skill that runs the workflow in coding agents such as Antigravity CLI.



\## Why



Old flags leave dead branches in the code. Removing a flag that's still in use can break production. This tool makes cleanup safe: a person approves each change, and the tool checks live state before every step.



\## How it uses Flagsmith



\- `flagsmith flag list --json` reads each flag's state, overrides, and code reference count.

\- `flagsmith feature list` shows which flags are active, so archived flags are skipped.

\- `flagsmith feature update <name> --archive --yes` archives a flag. `--unarchive` undoes it.

\- Code References, a GitHub Action, counts where each flag is used in the repo. The tool won't archive a flag that still has references.



\## Safety rules



\- \*\*Dry run by default.\*\* Nothing changes unless you pass `-Apply`.

\- \*\*Human approval.\*\* A flag is removed only after a person approves it.

\- \*\*Skips risky flags.\*\* Flags with overrides, code references, or a state that changed since approval are skipped.

\- \*\*Pull requests only.\*\* Code changes go through a PR. The tool never merges.

\- \*\*Archive, don't delete.\*\* Every archive is logged to `removal-log.txt` and can be undone.



\## Requirements



\- Windows with PowerShell (tested)

\- Flagsmith CLI and a Flagsmith account

\- GitHub CLI (`gh`), logged in

\- An agent that supports Agent Skills (tested with Antigravity CLI)



\## Setup



1\. Install the Flagsmith CLI:

&#x20;  ```powershell

&#x20;  irm https://raw.githubusercontent.com/Flagsmith/flagsmith-cli/main/install.ps1 | iex

&#x20;  ```

2\. Open PowerShell in this folder and link it to your project:

&#x20;  ```powershell

&#x20;  flagsmith init

&#x20;  ```

3\. Turn on Code References in your GitHub repo:

&#x20;  - Add a secret named `FLAGSMITH\_CODE\_REFERENCES\_API\_KEY`. Create the key in Flagsmith under Organisation Settings > API Access.

&#x20;  - Add a variable named `FLAGSMITH\_PROJECT\_ID` with your project ID.

&#x20;  - The workflow in `.github/workflows/flagsmith-code-references.yml` runs on each push to `master`.



\## Usage



\### Command line



```powershell

powershell -ExecutionPolicy Bypass -File .\\find-stale-flags.ps1     # list candidates (read-only)

powershell -ExecutionPolicy Bypass -File .\\approve-flags.ps1        # approve each candidate (y/n)

powershell -ExecutionPolicy Bypass -File .\\remove-flags.ps1         # dry run: show what would be archived

powershell -ExecutionPolicy Bypass -File .\\remove-flags.ps1 -Apply  # archive approved flags

```



\### Agent skill



The skill is at `.agents/skills/flag-cleanup/SKILL.md`. In an Agent Skills-compatible agent, open this repo and ask:



> Use the flag-cleanup skill. Run the workflow and ask me yes or no for each candidate.



The agent shows each candidate, waits for your answer, and never archives anything without it.



\## Demo app



`demo-app/index.html` shows or hides elements based on two flags. It's the code the cleanup works on.



\## Limits



\- Tested on Windows only.

\- Code removal is reviewed in a pull request. Review it before you merge.

