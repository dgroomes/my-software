# Quick Words Addendum

Agent-written notes on how David's rules for this repo came about.


## Overview

David keeps each rule short. I use the same number here to record what prompted it and give an example of
how to apply it. In voice mode, I can suggest a shorter phrasing and read it back to David. Once he dictates
the wording he wants to keep, I put it in `quick-words-suggest.md` for him to review.


## Instructions

Follow these steps to turn a dictated note into a rule David can review in IntelliJ.

1. Start `backstage/quick-words-suggest.md` from the current `backstage/quick-words.md`. Carry over any suggestions
   still awaiting review.
2. Add David's dictated wording as the next numbered bullet under Quick Words. Use the same number in this addendum
   if there's context worth keeping. Git records the dates.
3. Use computer use to open a side-by-side diff of `backstage/quick-words.md` and `backstage/quick-words-suggest.md`
   in IntelliJ. Leave the diff open for David's review.
4. David clicks the diff arrow to bring the suggested hunk into the protected file and edits the wording by hand
   as needed.


## Quick Words

1. **Applying setup changes to the Mac.** The [macOS setup guide](../mac-os/README.md) is David's record of the steps
   he has personally run and verified. During the editor setup discussion, the agent edited the versioned guide and
   also changed the live Git and Nushell settings. David wanted to iterate on the setup in the repo and try it himself
   before recording it as verified. Changing the global Git editor was the example that prompted this rule.

   Reviewing a tracked dotfile and checking its syntax can stay inside the repo. Running the setup code, copying the
   dotfile into the home directory, or editing a tracked file linked into live configuration can change the machine.
   David applies those changes himself by following the setup guide.
2. **Viewing Git content in IntelliJ.** During the Dev Box review, Git Log showed only the two commits used to open
   the comparison. The branch had five commits and a combined ten-file diff. That mismatch made it hard to tell
   what was actually up for review.

   David likes how much Git information IntelliJ can show at once. Its Git views have changed over time, and he
   still finds it hard to tell which view he's in or remember how to get back to it. **Changes Between** is the name
   he wants to remember. It's the feature he values most for reviewing a combined diff across commits.

   For a branch review, keep the full commit range open in Git Log so he can explore the commits. Open the combined
   file diff for that same range in Changes Between. See the [branch review instructions](../llm-agent/skills/git-branch-cleanup/SKILL.md#instructions-review-one-branch).
