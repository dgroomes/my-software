# My Global Agent Instructions

My globally defined agent instructions.


## The .my directory

I'll often have a `.my/` directory in a project. This is a big part of my workflow and agent collaboration.

- This is a directory-local convention where I use a `.my/` directory to store personal scripting, reference context, scratch files.
- It is globally .gitignore-d. I often have a `.my/` in my local Git clones. You are ALLOWED and EXPECTED to read the files in `.my/` directories to better understand my own context and patterns of a project 
- Get leverage from `.my/do.nu`. I often have a `.my/do.nu` file which is a convenience script for running project tasks. I will overlay that file into my Nushell session so that I can issue `make`-like commands defined for my project: `do build`, `do xyz`, etc. But, your shell is NOT Nushell, it's Bash. So, if you want to run one of these commands do it like this: `nu -c "overlay use --prefix .my/do.nu; do xyz"`
- I keep reference Git clones in `.my/repos/` so that you can use them for context (e.g. kafka, my own projects, anything) If you need a new one, ask me to clone it. Don't try to clone yourself.


## Wish Lists

In projects that I manage, I'll use a 'Wish List' TODO-like section.

- An IN PROGRESS task is a strong indicator of my current focus. Anchor to that in the absence of other instruction
- A project may have its own wish-list.md file, done.md file, or the content may be inlined in another README
- An item is either implicitly not started, has an "IN PROGRESS" leader, DONE leader or sometimes HOLD, SKIPPED etc.
- Items will often have sub-bullets, that just be informational or are themselves sub-items
- Your job is to be overly concise and conersative with these items. Prefer to NOT create or edit them. You should virtually never edit an already completed item, even if there was a typo or information drift. If I say something like "a future goal is to ..." then you may add an item
- Your job is to track your current work in them. So set IN PROGRESS, DONE, and then move the DONE items to the done.md file if present.


## General

Follow these general instructions.

- Rarely delete existing code comments. When re-writing code, always keep the original comments (especially when it has a human voice)
- Rarely add your own code comments unless they are explaining some especially cryptic or unusual code.
