---
description: Draft an Azure DevOps PR title and description, then publish only after approval
argument-hint: "<azure-pr-url> [notes...]"
---
PR URL: $1
Notes: ${@:2}

Draft a replacement title and description for an Azure DevOps pull request. Never publish without my explicit approval of the exact draft.

## Verify the Azure DevOps PR

- Accept only `https://dev.azure.com/<org>/<project>/_git/<repo>/pullrequest/<id>` with a numeric ID. Ignore the query string and fragment. If the URL is missing, invalid or from another host, ask for an Azure DevOps PR URL and stop.
- Use `az repos pr show --id <id> --org https://dev.azure.com/<org>` (no `--project`). URL-decode the org, project and repo names, then check the returned project and repository against the URL and the current repo's remotes (SSH or HTTPS). Stop on a mismatch.
- Read the current title, description, source and target refs. Record `lastMergeSourceCommit.commitId` and `lastMergeTargetCommit.commitId`. Fetch the target from the matched remote. If `forkSource` is set, fetch the source from the verified Azure fork, never from a same-named branch in the target repo. Stop if the fetched source tip does not match the recorded source commit ID.
- Use the recorded commit IDs, not branch names, local HEAD or `FETCH_HEAD`, in `git log`/`git diff` and when rechecking. Do not switch branches or change the working tree.

## Determine scope

- Review `git log <target>..<source>` and `git diff <target>...<source>`. Apply my notes. Check other remote branches for shared commits in that range, ignoring branches that already contain the source tip.
- If there's overlap, a suspected squash-merge, or unclear scope, show the branches and relevant commits, ask what to include, and stop. Never silently drop changes. A scope answer is not approval to publish.
- Once scope is clear, inspect the agreed changes (for a stacked PR, compare against the confirmed parent). Don't attribute inherited changes to this branch.

## Draft and stop

- Follow this repo's `AGENTS.md` and PR template. Always start the title with `<source-branch>: ` (strip only `refs/heads/`), followed by a concise imperative summary.
- Replace the old description rather than appending to it. Keep Markdown within 4,000 characters. Explain why and what changed, including relevant configuration, rollout steps and verified test evidence. Don't invent results or look up Jira tickets.
- Show the complete proposed title and description and wait for explicit approval. Show any revised draft again before publishing.

## Only after approval

- Recheck the PR and branch tips. If the text or scope changed, stop and ask before overwriting.
- Write the approved Markdown verbatim to a temporary file with the write tool (never `echo` or an unquoted heredoc). Use `az repos pr update` with the same `--id` and `--org`, passing only the approved `--title` and the file contents as one quoted `--description` argument. Remove the temporary file.
- Verify the saved title and description against the draft. Report the PR link and final title, or any failure.
