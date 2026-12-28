---
name: git-housekeeping
description: Git housekeeping for old branches and stale remote-tracking refs. Review what to keep, pick back up, or delete.
---

# Git Housekeeping

Help me clean up the Git refs I've accumulated.


## Overview

I'm starting with the local branches I've let pile up. Show me the diff one branch at a time so I can decide
whether to keep it, pick it back up, or delete it.

This is a work in progress. I'm building it with an agent by reviewing branches in `my-software` and adding the checks
that help. I want to be able to pick it up again in this repo or another one.


## Instructions

Follow these instructions to review the repository's local branches.

1. Take a read-only inventory.
   - Identify the default or integration branch, relevant remotes, and any linked worktrees.
   - List local branches oldest tip first. Use Git's own commands before adding helpers.
   - ```shell
     git branch -vv --sort=committerdate
     git worktree list
     ```
2. Review the branches in order.
   - For each local branch, follow [Instructions: Review One Branch](#instructions-review-one-branch).


### Instructions: Review One Branch

Follow these instructions to review one branch and decide what to do with it.

1. Set up the branch review.
   - Record the tip date. Find the merge base with the integration branch, usually `main`, and get the commit list
     and changed files from Git.
   - Check whether the tip is in the integration branch's history. If the histories differ, report any independently
     verified match for the branch's final changes there. See [Verify Content Already on Main](#worked-example-verify-content-already-on-main).
   - ```shell
     git merge-base --is-ancestor BRANCH BASE
     git merge-base BASE BRANCH
     git log --oneline MERGE_BASE..BRANCH
     git diff --name-status BASE...BRANCH
     ```
   - (Only if using ChatGPT Desktop with Computer Use) Open the review in IntelliJ if there are commits to review.
     - In **Git Log**, clear any branch filter with **Forward Delete** in the **Branch** menu. Paste the merge-base
       and tip hashes into **Text or hash**, separated by a space, and press **Return**.
     - Click a result and select both commits (**⌘A**). With focus in Git Log, open **Find Action** (**⌘⇧A**) and run
       **Compare Versions**.
     - Clear the hash search and press **Return**. Set **Branch → Select…** to `MERGE_BASE..BRANCH` with **⌘Return**.
     - Match the **Git Log** commits and **Changes Between** files against Git. Open a visible file diff from
       **Changes Between** and leave both views open.
   - In other sessions, show me the same commit range and diff using Git.
2. Check the upstream.
   - If there's a remote upstream, get its URL and compare the local tip with the live upstream. Use the tracking ref
     for the comparison if it matches the live tip. `rev-list` reports behind first, then ahead.
   - ```shell
     git remote get-url REMOTE
     git ls-remote --exit-code --heads REMOTE refs/heads/REMOTE_BRANCH
     git show-ref --verify TRACKING_REF
     git rev-list --left-right --count UPSTREAM_TIP...BRANCH
     ```
   - Exit status `2` from `git ls-remote` means the remote branch is gone. Other failures leave its status unknown.
     Label any comparison based on a stale or unverified tracking ref.
3. Check pull request history.
   - Search all PR states on GitHub, even when the upstream still exists. Use the current or former upstream branch
     name and repository when known. Otherwise use the local branch name in the integration repository.
   - ```shell
     gh pr list --repo OWNER/REPO --state all --head HEAD_BRANCH --json title,number,state,isDraft,headRefOid,url
     git rev-parse --verify refs/heads/BRANCH
     ```
   - Compare each PR's `headRefOid` with the full local commit ID. If a closed, unmerged PR matches exactly,
     verify that GitHub still serves that commit through the PR's read-only ref and show me the PR link.
   - ```shell
     git ls-remote --refs REMOTE refs/pull/NUMBER/head
     ```
4. Show the branch facts, give a recommendation, and ask what to do.
   - Use [one written block](#worked-example-verify-content-already-on-main) with exact Git names. Label the
     upstream live, gone, or unknown.
   - Once I've seen the full diff, ask whether to keep the branch, pick it back up, or delete it.
   - If the tracking ref is stale, ask whether to remove just that ref or delete my local branch too.
   - Get my approval for each ref you delete.
5. Archive the experiment and delete its branches.
   - My request to archive the experiment includes deleting its GitHub and local branches.
   - After I've reviewed the diff, check the commits for secrets, private content, and accidentally committed files
     like generated output or `node_modules`. Flag questionable paths before pushing.
   - Push the reviewed tip and open a draft PR with the intended base and head. Say what I'm saving and include this note.

     > I'm opening this draft PR to preserve the work for posterity. I'll close it without merging and delete the
     > branch as soon as I've verified the archived diff.

   - Close the draft without merging and verify that the PR preserves the reviewed tip and diff.
   - Delete the GitHub branch with a lease on the reviewed tip, then delete the local branch. Give me the PR link.
6. Verify the cleanup.
   - Check that each ref I approved deleting is gone.
   - If we deleted the remote branch, check for a leftover tracking ref and ask before removing it.
   - When removing a stale tracking ref, remove just that ref.


## Worked Example: Archive an Experiment

This is how we archived the Claude Code Docker experiment in `my-software` on December 24, 2026.

We listed 45 local branches with `git branch -vv --sort=committerdate`. We reviewed and deleted the oldest,
`file-concatenator-rust` (`fae518e67`, November 29, 2024), which was just over two years old. The oldest remaining
branch was `claude-code` (`0fce7cc0e`, March 5, 2025), about 22 months old.

I reviewed the diff in IntelliJ and wanted to keep the original `claude-code/README.md` for its prose. The branch
had one commit beyond `main`, so we pushed it as-is.

We used these commands to preserve the diff and retire the branch.

1. Open a draft pull request.
   - We pushed `claude-code` to `origin` and included the archive note in
     [Archive the Claude Code Docker experiment](https://github.com/dgroomes/my-software/pull/14).
   - ```shell
     git push
     gh pr create --draft --base main --head claude-code
     ```
2. Close the draft and verify the archive.
   - We closed the draft without merging, checked the head commit in the PR metadata, and matched the README's
     Git blob ID against our local copy.
   - ```shell
     gh pr close 14 --repo dgroomes/my-software
     gh api repos/dgroomes/my-software/pulls/14/files
     ```
3. Delete the GitHub branch.
   - We used a lease so the deletion would succeed only if the branch still pointed to the reviewed commit.
   - ```shell
     git push \
       --force-with-lease=refs/heads/claude-code:0fce7cc0e5047ab628210d899082edf4fb2aee2c \
       origin :refs/heads/claude-code
     ```
4. Delete the local branch.
   - We checked the PR diff again before deleting the branch.
   - ```shell
     git branch -D -- claude-code
     ```


## Worked Example: Clean Up an Already Archived Experiment

Sometimes I've already saved an experiment in a closed pull request and the branch on GitHub is gone. Before
cleaning up my local copy, I want to know if the PR still has the exact commit I have locally.

1. Check the upstream.
   - GitHub no longer listed `cursor/fuzzy-finder-rust-ratatui-2535`. The stale `origin` tracking ref and my
     local branch both pointed to `a90e8ceab`. There were no extra local commits.
   - ```shell
     git ls-remote --exit-code --heads origin refs/heads/cursor/fuzzy-finder-rust-ratatui-2535
     git rev-list --left-right --count origin/cursor/fuzzy-finder-rust-ratatui-2535...cursor/fuzzy-finder-rust-ratatui-2535
     ```
2. Verify the archive.
   - We searched by the old branch name and found
     [Rewrite my-fuzzy-finder in Rust with ratatui](https://github.com/dgroomes/my-software/pull/6), a closed,
     unmerged draft with all five commits and all 13 changed files.
   - My local tip and the head of that closed, unmerged PR were the same commit, `a90e8ceab`. GitHub still
     served it through `refs/pull/6/head`. There were no local-only commits to preserve, so I could safely
     delete the local branch without losing any committed work.
   - ```shell
     gh pr list --repo dgroomes/my-software --state all --head cursor/fuzzy-finder-rust-ratatui-2535 \
       --json number,state,headRefOid,url
     git ls-remote --refs origin refs/pull/6/head
     ```
3. Review the full branch diff.
   - All five commits were still ahead of `main`. We checked that IntelliJ's **Changes Between** showed the
     same 13 files as Git.
   - ```shell
     git diff --name-status main...cursor/fuzzy-finder-rust-ratatui-2535
     ```
4. Delete the local branch and its stale tracking ref.
   - I reviewed the archived diff and approved removing both local refs. We checked that both still pointed to
     the archived commit.
   - We deleted the local branch first. `git branch -d` accepted it because it matched the cached upstream.
     Git warned that the branch hadn't been merged into the checked-out branch, `main`.
   - We removed just that cached upstream with `git update-ref -d`. The last argument required the ref to
     still point to the commit we reviewed.
   - ```shell
     git branch -d -- cursor/fuzzy-finder-rust-ratatui-2535
     git update-ref -d refs/remotes/origin/cursor/fuzzy-finder-rust-ratatui-2535 \
       a90e8ceab44a6132e449a309a1c8377373d7d1c4
     ```
5. Verify the cleanup.
   - The local ref listing came back empty. GitHub still served the same commit through the pull request ref.
   - ```shell
     git for-each-ref --format='%(refname)' \
       refs/heads/cursor/fuzzy-finder-rust-ratatui-2535 \
       refs/remotes/origin/cursor/fuzzy-finder-rust-ratatui-2535
     git ls-remote --refs origin refs/pull/6/head
     ```


## Worked Example: Verify Content Already on Main

The integration branch can contain a branch's changes under different commit IDs, as after a squash merge or
when the changes are reapplied. Check what landed. If there's nothing else to preserve, delete the original branch
once approved. Preserve any remaining changes or separate commit history you want to keep before deleting it.

1. Trace the SA-IS plan's history.
   - The ancestry check returned `1`. We followed the new plan's file history on `main` and found
     [Refocus plan around SA-IS](https://github.com/dgroomes/my-software/commit/bb26a4693c5468a2b272ca59c7d6fbc78d8ffec9).
     It shared a parent with the first branch commit.
   - ```shell
     branch=cursor/deduplicator-use-case-home-a991
     git merge-base --is-ancestor "$branch" main
     git diff --name-status "main...$branch"
     git log --oneline main -- backstage/sa-is-plan.md
     ```
2. Compare all three paths from the branch diff.
   - The diff against `bb26a4693` was empty. Both snapshots had removed the old plan and the two remaining
     files were identical. Later edits on `main` only changed Markdown list markers in those files.
   - ```shell
     git diff --exit-code bb26a4693 "$branch" -- \
       backstage/deduplicator-plan.md backstage/sa-is-plan.md java/deduplicator/README.md
     ```
3. Review the branch facts and recommendation.

   > - **Local branch** `cursor/deduplicator-use-case-home-a991`
   > - **Local tip** `6c2111880`, April 11, 2026
   > - **Changes since the merge base with `main` (`cfa2bd14a`)** 8 commits, 3 paths changed
   > - **Upstream** `for-cursor/cursor/deduplicator-use-case-home-a991` (live at `d0bd72d1e`)
   > - **Remote URL** `https://github.com/dgroomes/my-software-for-cursor.git` (redirects to a private repository)
   > - **Ahead/behind** 1 ahead, 0 behind
   > - **Pull request** [Refocus the roadmap around SA-IS](https://github.com/OWNER/REPO/pull/NUMBER)
   >   (open draft at the upstream tip, one commit behind the local branch)
   > - **On main** `bb26a4693` matches the local tip on all three paths. The eight commits are outside `main`.
   >
   > The final content is already on `main`. I recommend closing the draft with a link to `bb26a4693`, verifying
   > the archive, then deleting both branches. The draft won't preserve `6c2111880` as a separate commit.
   > Should we go ahead or keep that commit?

We left both branches and the draft PR untouched.


## Worked Example Gone Wrong

When we reviewed the April Graph Wizard branch, the agent opened the full comparison in IntelliJ and told me the
diff was ready. It left Git Log visible, so I saw just three files from the two selected commits. The full branch
diff had 27 files across five commits.

I asked where `graph-wizard.ts` was. The agent opened that file on its own, which still left me without the full
list of changes. I could have approved deleting the branch after reviewing only a fraction of it.

We ran `git diff --name-status main...cursor/graph-wizard-user-experience-c23d` to get the full file list. At the
time we hid Git Log and checked that **Changes Between** showed the same 27 files. Now I want both views open.
Show all the branch commits in Git Log and open the full file comparison in **Changes Between**. Tell me both
counts before asking what to do with the branch.
