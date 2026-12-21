# quick-words

<!-- This is a voice-protected document. I am the sole author. No agent edits allowed. -->

This is an unordered collection of agent instructions and related notes that I've expressed in my own words.


## Overview

The idea is that I can add content to this file without thinking too hard. Later, if I really care, I can "migrate and
upgrade" one of these quickly-, and low effortly-, captured notes into a more exact home: one of my subprojects, a
decision record, my global agent rules, etc.

**NOTE**: This is an experiment. Not sure if this will stick.


## Process

There's a tension between organic quality (content that goes through the editing process involving me) and speed (content
that is "ok enough" and is mostly a straight unedited token output from the LLM). For "quick words", I want to be quick.
I can speak stream-of-consciousness style (i.e. meanderingly but getting to a lot of points) and then get into a refining
loop with the agent. Ultimately, I can dictate a final "concise quick word" to the agent and it writes it to a `quick-words-suggest.md`
file (my `-suggest.md` convention for voice protected documents) and then that gives me the quick UX of clicking a button
in the IntelliJ diff viewer between the two docs. This preserves voice protection but gets max leverage from the agent (especially at ultrafast mode).

<!-- The agent can edit quick-words.xml and get a fresh SVG render  with 'mmg render ...'. See https://github.com/dgroomes/my-max-graph. Agent: don't read this eagerly on every session. It's just a visualization of the process -->
![quick-words](quick-words.svg)

There's more. I want to capture some of the organic (but meandering) original thinking. The agent will put a summarized/cleaned
version of that in `quick-words-addendum.md` and use the same numbered bullet from the entry in `quick-words.md`. This
should not be read eagerly, but instead can be referenced when I want to challenge and clean up an old entry.


## Quick Words

1. When iterating on config changes (e.g. `config.nu`), the agent must not actually run the code or replace my system config. The whole point is that I apply the config following my intentional sequencing and details in `mac-os/README.md`.
