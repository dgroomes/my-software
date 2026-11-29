# llm-agent

<!-- This is a voice-protected document. I am the sole author. No agent edits allowed. -->

My personal rules and *rules loading mechanism* for LLM agent harnesses like Claude Code, Codex, GitHub Copilot, etc.


## Overview

Over time, the "meta" for writing agent rules (often called "instructions") has changed. For models like GPT-4o, the instruction following wasn't great. You had to rely on tricks like screaming rules in uppercase ("NEVER edit function xyz") and being very limited about the total set of rules.

Now, models are incredibly effective at instruction following so you can add more than ever. But they're also so much better at understanding intent and doing the idiomatic thing, so you don't have as broad of a need for detailed rules. I'm still trying to figure out what works best.  This `llm-agent/` directory is designed to capture my own global rules and my thinking about rules. 

But beyond the rules themselves, I've struggled with how to literally load my rules text into each of the agent harnesses I use. The `llm-agent/` directory also captures the mechanical details of my *rules loading mechanism*.


## Structure

See my [*mac-os* installation guide and accompanying Nushell scripts](../mac-os/README.md) for the commands I use to install my rules and prompts (I have NOT thought too critically about the prompts and skills).

- [`AGENTS.md`](AGENTS.md) is my own custom rules file. I install it to `~/.config/llm-agent/AGENTS.md`
- [`prompts/`](prompts/) has my own custom prompts. I install them to `~/.config/llm-agent/prompts/`
- [`skills/`](skills/) has my own custom skills (and I've kind of abandoned this)


## Rules Loading Mechanism

In a perfect world, we'd have one way to say "Hey agent, here are my global rules". Sadly, each harness has a different convention for loading these rules:

- Codex reads `~/.codex/AGENTS.md`. [Codex docs](https://learn.chatgpt.com/docs/agent-configuration/agents-md#create-global-guidance)
- Claude Code reads `~/.claude/CLAUDE.md`. [Claude Code docs](https://code.claude.com/docs/en/memory#choose-where-to-put-claude-md-files)
- GitHub Copilot (I use it via VS Code) reads `~/.copilot/copilot-instructions.md`. [VS Code docs](https://code.visualstudio.com/docs/agents/reference/custom-instructions-reference#user-instructions)

To break this problem down, I think about the "rules loading mechanism" as a layer between the agent and global user rules:   

<!-- The diagrams are managed with my-max-graph (https://github.com/dgroomes/my-max-graph). Edit the matching XML for each SVG. Render the XML into SVG with 'mmg render ...' -->
<img src="rules-loading-overview.svg" alt="">

In fact, this layer is where we can add our own *software shim* ([1][wiki-software-shim], [2][microsoft-demystifying-shims]). A shim operates at the interface between two components to make them compatible with each other.

My shim is a combination of a custom [Rules MCP server](../javascript/mcp-rules) and a "START HERE" rule to try to convince the agent to use the Rules MCP server at the beginning of a session. I have to maintain each harness's global rules file (e.g. `~/.codex/AGENTS.md`, `~/.claude/CLAUDE.md`) to include the "START HERE" snippet, which asks the model to call the `load_rules` tool from my [Rules MCP server](../javascript/mcp-rules). Then, the server locates my rules at my own conventional locations (e.g. `~/.config/llm-agent/AGENTS.md`).

Overall, this is some unfortunate gymnastics, but it's what I've got for now. Here is the detailed flow:

<img src="rules-loading-sequence.svg" alt="">


[wiki-software-shim]: https://en.wikipedia.org/wiki/Shim_(computing)
[microsoft-demystifying-shims]: https://techcommunity.microsoft.com/blog/askperf/demystifying-shims---or---using-the-app-compat-toolkit-to-make-your-old-stuff-wo/374947
