# claude-code

Exploring [Claude Code](https://docs.anthropic.com/en/docs/agents-and-tools/claude-code/overview) for my own development workflows.


## Overview

LLMs are an important part in my development workflow. Somtimes I work without using them, sometimes I'll use them to
generate trivial line/word completions, and sometimes I'll use them to generate large functions or even entire small
projects. I use them to search the internet. I use them to distill concepts and learning for my own education.

In the worst case, they waste my time and take me off track. But in the average case it's a great boon to my
productivity. I'm [more ambitious](https://simonwillison.net/2023/Mar/27/ai-enhanced-development/) with the depth and
breadth of tech I use, and I can get the same work done more quickly.

I'm optimistic that Claude Code can help me in this workflow. My first draft of an idea for using it includes these
thoughts:

* AI makes mistakes
* Prompt injection is real
* Claude Code needs access to my project code
* Claude Code does not need access to other files on my computer
* Claude Code needs a Node environment
* I can run a Docker container with Node and Claude Code
* I can bind mount Claude Code to my project directory
* I can use IntelliJ to co-develop my project with Claude Code because we're "just reading/writing files on the file system"
* I don't need Claude Code to run arbitrary code. I can run build/test commands myself and save the results to a file for
  Claude Code to use in its context.
* By contrast, Claude Code must be allowed some autonomy: reading files, running `rg` commands, writing files. The `rg`
  and Bash stuff is scary... is there a "confirm" step for these?


## Wish List

General clean-ups, TODOs and things I wish to implement for this project:

* [x] DONE Peruse the official DevContainer. Update: I don't want to use this. Conflates too many things.
* [x] DONE Write my own Dockerfile
* [x] DONE Read docs completely
  * I love this quote: "Use file-based workflows: Write content to a file and ask Claude to read it". Files and text are
    king in this era.
* [ ] Is there a "prompt file" like Cursor has?
* [ ] Nu scripts for compressed workflow (start/stop?)
* [x] DONE (darn, it doesn't give you any control over this) How to build up specific context directed for Claude Code? Is there an `@` convention? I can't rely on it making a
  guess everytime. 
* [ ] IN PROGRESS Copy over my Docker + Squid proxy setup from <https://github.com/dgroomes/docker-playground/tree/main/networking>
* 
