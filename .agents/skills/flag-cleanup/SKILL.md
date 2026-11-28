\---

name: flag-cleanup

description: Safely find, approve, and remove stale Flagsmith flags, with the user approving each change. Run only when the user types /flag-cleanup.

disable-model-invocation: true

\---



\# Flagsmith flag cleanup



Remove stale Flagsmith flags safely. The user approves every change. Nothing is deleted: flags are archived, and an archive can be undone.



\## Scripts in the repo root



\- `find-stale-flags.ps1`: read-only. Lists flags with no overrides and saves them to `stale-candidates.json`.

\- `remove-flags.ps1`: dry run by default. Re-checks each approved flag against live state. With `-Apply`, it archives eligible flags and logs them to `removal-log.txt`.



Run a script in PowerShell with:

`powershell -ExecutionPolicy Bypass -File .\\<script-name>.ps1`



\## Safety rules



1\. Never delete a flag. Archive only, with `remove-flags.ps1 -Apply`.

2\. Always run `remove-flags.ps1` without `-Apply` first, and show its output.

3\. Archive a flag only after the user has said yes to that specific flag in this conversation. Silence is not approval.

4\. Never archive a flag that has overrides, code references, or a state that no longer matches the approval.

5\. Never merge a pull request. Never push to `master`. Make code changes on a new branch and open a PR with `gh pr create`.

6\. Archive a flag only after its code-removal PR is merged and the flag shows 0 code references.

7\. Never print, write, or commit API keys or tokens. If one appears in a file, stop and warn the user.

8\. If a command fails, stop, show the error, and wait for instructions.

9\. Only act on flags the user approved. Leave all other flags alone.

10\. Do not put flag names in documentation files. The Code References scanner counts them as code references.

11\. Never answer an approval question for the user, even if the request already includes an answer. Ask the question, then stop and wait for the reply in the conversation.


\## Workflow



\### 1. Find candidates
Run `find-stale-flags.ps1` itself with PowerShell. Don't reproduce its logic with other commands. Show its output exactly as printed. If there are no candidates, say so and stop.


\### 2. Ask for approval, one flag at a time

For each candidate, ask:

"Approve removal of <flag-name> (<state>, <n> code references)? Reply yes or no."

Wait for the answer before asking about the next flag.



Save the approved flags to `approved-flags.json`, using this format:

`\[{"feature": "<flag-name>", "state": "<fully on or fully off>", "code\_references": <n>}]`

Use `\[]` if none were approved. Show the file and ask the user to confirm it.



\### 3. Dry run

Run `remove-flags.ps1` without `-Apply`. Show the table. For any SKIP, explain the reason.



\### 4. Remove code, for approved flags with code references

For each approved flag with code references:

1\. Find every reference with a search.

2\. Keep the winning path. For a fully on flag, keep the enabled branch. For a fully off flag, keep the disabled branch. Remove the flag check.

3\. Show the diff and wait for approval before committing.

4\. Create branch `cleanup/<flag-name>`, commit, push, and open a PR with `gh pr create`. The PR description must list the flag name, its state, and the approval.

5\. Stop. Tell the user to review and merge the PR.



\### 5. Archive after the merge

After the user says the PR is merged:

1\. Pull `master`.

2\. Wait for the Code References run to finish (`gh run list --limit 1`).

3\. Check that the flag shows 0 code references.

4\. Run `remove-flags.ps1` without `-Apply`. Show the output.

5\. Ask for an explicit yes, then run `remove-flags.ps1 -Apply`.

6\. Report what was archived, and how to undo it: `flagsmith feature update <flag-name> --unarchive --yes`.



If any flag shows SKIP, don't work around it. Report it and ask the user.

