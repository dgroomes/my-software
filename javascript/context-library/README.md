# file-set-mcp

---
**NOT YET IMPLEMENTED**

This subproject was mostly drafted with AI and I generally like it. I think I'm going to switch gears to the
foundational work of creating a library/CLI for this, which later can be wrapped by an MCP server.

I want to lock-in the use-case of "pare down with exclude rules" and then "lock-on to specific files/paths". That's a
useful duality and if I get it right then the implementation can be simpler than an overly generic include/exclude tool.
Gotta be careful of overcomplicating it when at the end of the day I'm trying to express a countable number of files to 
get into my context window. Trying to tame the complexity not enable new complexity.

---

An MCP server over curated "file sets" of useful information (code, docs, etc). 


## Overview

My vision with this project is fluid but I basically need a vehicle to get local files into my AI context workflows
quickly and easily. I frequently copy and concatenate swathes of code and documentation from local Git clones I have.
That's the specific use case I'll focus on.

A **file set** defines a **root path**, **include patterns**, and **exclude patterns**. It's expressed in JSON.

I'll usually start iterating on a file set with a "take everything and continuously exclude uninteresting things"
strategy. Take Apache Kafka, for example. I'll define a file set that points to my local clone of Kafka. Kafka is huge,
so I don't know exactly what I want at first, but I know I need to pare it down because it's way too huge for an LLM
context window (millions of tokens). So, I'll start excluding files like `gradlew`, test files, etc. The file set
definition might look like this:

```json5
{
   "root": "~/repos/opensource/kafka",
   "exclude": [
      "gradlew",
      "*test*", 
   ]
}
```

When no `include` patterns exist, there is an implicit "include everything" rule. Eventually, I'll have clarified my
view of the Kafka codebase down to the subprojects and files that I know I care about. Maybe it's the `core` and
`connect` subprojects. I still care about the exclude patterns, but now I'll add some include patterns:

```json5
{
   "root": "~/repos/opensource/kafka",
   "include": [
      "core",
      "connect"
   ],
   "exclude": [
      "gradlew",
      "*test*", 
   ]
}
```


## Instructions

Follow these instructions to build, test, and run the MCP Context Library server:

1. Activate the Nushell `do` module
   * ```shell
     do activate
     ```
2. Generate the `package.json` file (if needed)
   * ```shell
     do package-json
     ```
3. Install dependencies
   * ```shell
     do install
     ```
4. Run tests
   * ```shell
     do test
     ```
5. Build the server
   * ```shell
     do build
     ```
6. Run the server in interactive mode for testing
   * ```shell
     do run
     ```
7. Set up the server in VS Code
   * Add the following to your VS Code settings.json file:
     ```json
     {
       "mcp": {
         "servers": {
           "context-library": {
             "command": "/path/to/context-library.sh"
           }
         }
       }
     }
     ```


## Using the Server

The server provides the following tools:

### list_entries

Lists all available library entries, optionally filtering by a pattern.

Parameters:
- `pattern` (optional): A glob pattern to filter entries (e.g., "*.md" or "java/**")
- `exclude_patterns` (optional): An array of glob patterns to exclude (e.g., ["**/node_modules/**", "**/*.log"])

Example:
```
$ list_entries
```

Output:
```json
{
  "entries": [
    {
      "path": "go/README.md",
      "description": "Documentation for Go utilities"
    },
    {
      "path": "javascript/json-validator/README.md",
      "description": "JSON validator documentation"
    },
    ...
  ]
}
```

### fetch_entry

Fetches the content of a specific library entry.

Parameters:
- `path`: The path of the entry to fetch

Example:
```
$ fetch_entry { "path": "go/README.md" }
```

Output:
```
# go

Go code that supports my personal workflows.

...
```

## Library Entries

Library entries are stored in a JSON file with the following structure:

```json
{
  "base_path": "~/repos/personal/my-software",
  "entries": [
    {
      "path": "go/README.md",
      "description": "Documentation for Go utilities"
    },
    {
      "path": "javascript/json-validator/README.md",
      "description": "JSON validator documentation"
    }
  ]
}
```

You can edit this file manually to add, remove, or modify entries.

## Wish List

General clean-ups, TODOs and things I wish to implement for this project:

* [ ] Add support for multiple base paths
* [ ] Implement automatic discovery of interesting files
* [ ] Add a tool to add new entries directly from Claude
* [ ] Support version control awareness (e.g., fetch different versions of files)
* [ ] Add support for rich content rendering (e.g., Markdown, code with syntax highlighting)
