## Done

Items from the *Wish List* that are now considered done, skipped or obsoleted.

I'm keeping these things version controlled for posterity. I'd like to be able to see the range of content I've worked on, and also have some searchability.

Before I decided to version control this content, I had actually just deleted it in this commit <https://github.com/dgroomes/my-software/commit/545de5778421eabe24b787ef10441408b86c4eed>. But now I'd like to keep it.

- [x] DONE Build a workflow for reviewing and cleaning up my Git branches. I micromanage the heck out of my diffs. That's always
  worked great, and it's even more important in the age of AI. I haven't given my Git branches the same attention, and
  AI-driven experiments are making them pile up faster than ever.
  I want an agent skill that explains the cleanup cases for local branches, branches on GitHub, and remote-tracking refs,
  plus small Nushell helpers that show branch age and status. I want to go through the list myself and decide what to keep,
  pick back up, or delete.
    - DONE Worked through [archiving an experiment](../llm-agent/skills/git-housekeeping/SKILL.md#worked-example-archive-an-experiment)
      with Claude Code.
    - DONE Identified an [already archived experiment](../llm-agent/skills/git-housekeeping/SKILL.md#worked-example-clean-up-an-already-archived-experiment)
      during branch cleanup.
    - DONE Built up the [Git Housekeeping skill](../llm-agent/skills/git-housekeeping/SKILL.md) by trying it on
      `my-software` on my Mac and on GitHub.
    - DONE Asked for branch cleanup in a fresh `my-software` agent session. It discovered and followed the skill
      without being told which skill to use.
- [x] DONE Spring cleaning. There's quite a bit of stuff I've been holding onto because I thought I might use it or complete but haven't. I need to lean this codebase out. I can delete it and it'll still be in vcs. So let's do it.
    - DONE Delete whole sub-projects and track them in a "consider revising" with list item
    - DONE Remove finished wish list items. This one hurts a little... but they take up context windows and my own space too. Gotta drop it. It's still minable in vcs.
- [x] DONE (I need to do this to even know how to propagate my "allow agents to edit wish list" changes) Clean up agent rules. Things have changed in the harness, so I need to consolidate. Plus re-consider how to use my Rules MCP server.
- [x] DONE Allow the agent to edit wish list, in global rules
